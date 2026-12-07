
import { Router, Request, Response } from 'express';
import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';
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

function createToken(userId: number): string {
  const secret = process.env.JWT_SECRET;

  if (!secret) {
    throw new Error('JWT_SECRET is not configured.');
  }

  return jwt.sign({ userId }, secret, { expiresIn: '7d' });
}

// REGISTER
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

// LOGIN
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

// GET CURRENT USER PROFILE
router.get(
  '/me',
  authMiddleware,
  async (req: Request, res: Response): Promise<void> => {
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

// UPDATE CURRENT USER PROFILE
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
