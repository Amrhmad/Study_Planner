
import { Router, Request, Response } from 'express';
import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';
import { randomInt, createHash, timingSafeEqual } from 'crypto';
import { ResultSetHeader, RowDataPacket } from 'mysql2';
import db from '../config/database.js';
import authMiddleware from '../middleware/auth.middleware.js';

const router = Router();

interface User extends RowDataPacket {
  id: number;
  name: string;
  email: string;
  password_hash: string;
  profile_image: string | null;
}

interface ResetRecord extends RowDataPacket {
  id: number;
  user_id: number;
  code_hash: string;
}

interface RegisterBody {
  name: string;
  email: string;
  password: string;
}

interface LoginBody {
  email: string;
  password: string;
}

interface ProfileBody {
  name?: string;
  profileImage?: string | null;
}

interface ForgotPasswordBody {
  email: string;
}

interface ResetPasswordBody {
  email: string;
  code: string;
  newPassword: string;
}

function createToken(userId: number): string {
  const secret = process.env.JWT_SECRET;

  if (!secret) {
    throw new Error('JWT_SECRET is not configured.');
  }

  return jwt.sign({ userId }, secret, { expiresIn: '7d' });
}

function hashCode(code: string): string {
  return createHash('sha256').update(code).digest('hex');
}

// ================= REGISTER =================

router.post(
  '/register',
  async (
    req: Request<{}, {}, RegisterBody>,
    res: Response
  ): Promise<void> => {
    try {
      const name = req.body.name?.trim();
      const email = req.body.email?.trim().toLowerCase();
      const password = req.body.password;

      if (!name || !email || !password) {
        res.status(400).json({ message: 'All fields are required.' });
        return;
      }

      if (password.length < 6) {
        res.status(400).json({
          message: 'Password must be at least 6 characters.'
        });
        return;
      }

      const [existingUsers] = await db.execute<User[]>(
        'SELECT id FROM users WHERE email = ?',
        [email]
      );

      if (existingUsers.length > 0) {
        res.status(409).json({ message: 'Email already exists.' });
        return;
      }

      const passwordHash = await bcrypt.hash(password, 12);

      const [result] = await db.execute<ResultSetHeader>(
        `INSERT INTO users (name, email, password_hash)
         VALUES (?, ?, ?)`,
        [name, email, passwordHash]
      );

      const token = createToken(result.insertId);

      res.status(201).json({
        message: 'Account created successfully.',
        token,
        user: {
          id: result.insertId,
          name,
          email,
          profileImage: null
        }
      });
    } catch (error) {
      console.error('Register error:', error);
      res.status(500).json({ message: 'Registration failed.' });
    }
  }
);

// ================= LOGIN =================

router.post(
  '/login',
  async (
    req: Request<{}, {}, LoginBody>,
    res: Response
  ): Promise<void> => {
    try {
      const email = req.body.email?.trim().toLowerCase();
      const password = req.body.password;

      if (!email || !password) {
        res.status(400).json({
          message: 'Email and password are required.'
        });
        return;
      }

      const [rows] = await db.execute<User[]>(
        'SELECT * FROM users WHERE email = ?',
        [email]
      );

      const user = rows[0];

      if (!user) {
        res.status(401).json({
          message: 'Invalid email or password.'
        });
        return;
      }

      const isPasswordValid = await bcrypt.compare(
        password,
        user.password_hash
      );

      if (!isPasswordValid) {
        res.status(401).json({
          message: 'Invalid email or password.'
        });
        return;
      }

      const token = createToken(user.id);

      res.status(200).json({
        message: 'Login successful.',
        token,
        user: {
          id: user.id,
          name: user.name,
          email: user.email,
          profileImage: user.profile_image
        }
      });
    } catch (error) {
      console.error('Login error:', error);
      res.status(500).json({ message: 'Login failed.' });
    }
  }
);

// ================= FORGOT PASSWORD =================

router.post(
  '/forgot-password',
  async (
    req: Request<{}, {}, ForgotPasswordBody>,
    res: Response
  ): Promise<void> => {
    try {
      const email = req.body.email?.trim().toLowerCase();

      if (!email || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
        res.status(400).json({
          message: 'Please enter a valid email address.'
        });
        return;
      }

      const [users] = await db.execute<User[]>(
        'SELECT id, name, email FROM users WHERE email = ?',
        [email]
      );

      const user = users[0];

      // Do not reveal whether an email is registered.
      if (!user) {
        res.status(200).json({
          message: 'If this email is registered, a reset code will be sent.'
        });
        return;
      }

      const code = randomInt(100000, 1000000).toString();
      const codeHash = hashCode(code);

      // Remove previous reset codes.
      await db.execute(
        'DELETE FROM password_resets WHERE user_id = ?',
        [user.id]
      );

      // Save hashed code. It expires after 10 minutes.
      await db.execute<ResultSetHeader>(
        `INSERT INTO password_resets
         (user_id, code_hash, expires_at)
         VALUES (?, ?, DATE_ADD(NOW(), INTERVAL 10 MINUTE))`,
        [user.id, codeHash]
      );

      const apiKey = process.env.BREVO_API_KEY;

      if (!apiKey) {
        throw new Error('BREVO_API_KEY is not configured.');
      }

      const brevoResponse = await fetch(
        'https://api.brevo.com/v3/smtp/email',
        {
          method: 'POST',
          headers: {
            accept: 'application/json',
            'api-key': apiKey,
            'content-type': 'application/json'
          },
          body: JSON.stringify({
            sender: {
              name: process.env.BREVO_SENDER_NAME || 'Study Planner',
              email: process.env.BREVO_SENDER_EMAIL ||
                'mazensalama1980@gmail.com'
            },
            to: [
              {
                email: user.email,
                name: user.name
              }
            ],
            subject: 'Study Planner - Password Reset Code',
            htmlContent: `
              <div style="font-family: Arial, sans-serif; padding: 20px;">
                <h2>Password Reset</h2>
                <p>Hello ${user.name},</p>
                <p>Use the following code to reset your password:</p>
                <h1 style="letter-spacing: 8px; color: #6C63FF;">
                  ${code}
                </h1>
                <p>This code expires in 10 minutes.</p>
                <p>If you did not request this, please ignore this email.</p>
                <p>Study Planner Team</p>
              </div>
            `
          })
        }
      );

      if (!brevoResponse.ok) {
        const errorDetails = await brevoResponse.text();
        console.error('Brevo error:', errorDetails);

        await db.execute(
          'DELETE FROM password_resets WHERE user_id = ?',
          [user.id]
        );

        res.status(502).json({
          message: 'Could not send the reset email. Please try again.'
        });
        return;
      }

      res.status(200).json({
        message: 'If this email is registered, a reset code will be sent.'
      });
    } catch (error) {
      console.error('Forgot password error:', error);
      res.status(500).json({
        message: 'Could not process password recovery.'
      });
    }
  }
);

// ================= RESET PASSWORD =================

router.post(
  '/reset-password',
  async (
    req: Request<{}, {}, ResetPasswordBody>,
    res: Response
  ): Promise<void> => {
    try {
      const email = req.body.email?.trim().toLowerCase();
      const code = req.body.code?.trim();
      const newPassword = req.body.newPassword;

      if (!email || !code || !newPassword) {
        res.status(400).json({
          message: 'Email, code and new password are required.'
        });
        return;
      }

      if (!/^\d{6}$/.test(code)) {
        res.status(400).json({
          message: 'The reset code must contain 6 digits.'
        });
        return;
      }

      if (newPassword.length < 6) {
        res.status(400).json({
          message: 'Password must be at least 6 characters.'
        });
        return;
      }

      const [users] = await db.execute<User[]>(
        'SELECT id FROM users WHERE email = ?',
        [email]
      );

      const user = users[0];

      if (!user) {
        res.status(400).json({
          message: 'Invalid or expired reset code.'
        });
        return;
      }

      const [records] = await db.execute<ResetRecord[]>(
        `SELECT id, user_id, code_hash
         FROM password_resets
         WHERE user_id = ?
         AND expires_at > NOW()
         ORDER BY created_at DESC, id DESC
         LIMIT 1`,
        [user.id]
      );

      const resetRecord = records[0];

      if (!resetRecord) {
        res.status(400).json({
          message: 'Invalid or expired reset code.'
        });
        return;
      }

      const submittedHash = Buffer.from(hashCode(code), 'hex');
      const storedHash = Buffer.from(resetRecord.code_hash, 'hex');

      const isCodeValid =
        submittedHash.length === storedHash.length &&
        timingSafeEqual(submittedHash, storedHash);

      if (!isCodeValid) {
        res.status(400).json({
          message: 'Invalid or expired reset code.'
        });
        return;
      }

      const passwordHash = await bcrypt.hash(newPassword, 12);

      await db.execute<ResultSetHeader>(
        'UPDATE users SET password_hash = ? WHERE id = ?',
        [passwordHash, user.id]
      );

      // Code can only be used once.
      await db.execute(
        'DELETE FROM password_resets WHERE user_id = ?',
        [user.id]
      );

      res.status(200).json({
        message: 'Password has been reset successfully.'
      });
    } catch (error) {
      console.error('Reset password error:', error);
      res.status(500).json({
        message: 'Could not reset password.'
      });
    }
  }
);

// ================= GET CURRENT USER PROFILE =================

router.get(
  '/me',
  authMiddleware,
  async (
    req: Request,
    res: Response
  ): Promise<void> => {
    try {
      const [rows] = await db.execute<User[]>(
        `SELECT id, name, email, password_hash, profile_image
         FROM users WHERE id = ?`,
        [req.userId]
      );

      const user = rows[0];

      if (!user) {
        res.status(404).json({ message: 'User not found.' });
        return;
      }

      res.status(200).json({
        user: {
          id: user.id,
          name: user.name,
          email: user.email,
          profileImage: user.profile_image
        }
      });
    } catch (error) {
      console.error('Get profile error:', error);
      res.status(500).json({
        message: 'Could not load profile.'
      });
    }
  }
);

// ================= UPDATE CURRENT USER PROFILE =================

router.patch(
  '/profile',
  authMiddleware,
  async (
    req: Request<{}, {}, ProfileBody>,
    res: Response
  ): Promise<void> => {
    try {
      const { name, profileImage } = req.body;

      const updates: string[] = [];
      const values: (string | null | number)[] = [];

      if (name !== undefined) {
        const cleanName = name.trim();

        if (!cleanName) {
          res.status(400).json({ message: 'Name cannot be empty.' });
          return;
        }

        updates.push('name = ?');
        values.push(cleanName);
      }

      if (profileImage !== undefined) {
        if (
          profileImage !== null &&
          (
            typeof profileImage !== 'string' ||
            !profileImage.startsWith('data:image/') ||
            profileImage.length > 7 * 1024 * 1024
          )
        ) {
          res.status(400).json({
            message: 'Invalid image or image is too large.'
          });
          return;
        }

        updates.push('profile_image = ?');
        values.push(profileImage);
      }

      if (updates.length === 0) {
        res.status(400).json({
          message: 'No profile information provided.'
        });
        return;
      }

      values.push(req.userId);

      await db.execute<ResultSetHeader>(
        `UPDATE users SET ${updates.join(', ')} WHERE id = ?`,
        values
      );

      const [rows] = await db.execute<User[]>(
        `SELECT id, name, email, password_hash, profile_image
         FROM users WHERE id = ?`,
        [req.userId]
      );

      const user = rows[0];

      if (!user) {
        res.status(404).json({ message: 'User not found.' });
        return;
      }

      res.status(200).json({
        message: 'Profile updated successfully.',
        user: {
          id: user.id,
          name: user.name,
          email: user.email,
          profileImage: user.profile_image
        }
      });
    } catch (error) {
      console.error('Update profile error:', error);
      res.status(500).json({
        message: 'Could not update profile.'
      });
    }
  }
);

export default router;
