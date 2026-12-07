
import { Request, Response, NextFunction } from 'express';
import jwt from 'jsonwebtoken';

declare global {
  namespace Express {
    interface Request {
      userId: number;
    }
  }
}

interface TokenPayload {
  userId: number;
}

const authMiddleware = (
  req: Request,
  res: Response,
  next: NextFunction
): void => {
  try {
    const authHeader = req.headers.authorization;

    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      res.status(401).json({
        message: 'Access denied. Token required.'
      });
      return;
    }

    const token = authHeader.split(' ')[1];

    if (!token) {
      res.status(401).json({
        message: 'Invalid token.'
      });
      return;
    }

    const secret = process.env.JWT_SECRET;

    if (!secret) {
      res.status(500).json({
        message: 'JWT_SECRET is not configured.'
      });
      return;
    }

    const decoded = jwt.verify(token, secret);

    if (
      typeof decoded === 'string' ||
      typeof decoded.userId !== 'number'
    ) {
      res.status(401).json({
        message: 'Invalid token payload.'
      });
      return;
    }

    req.userId = decoded.userId;

    next();

  } catch (error) {
    res.status(401).json({
      message: 'Invalid or expired token.'
    });
  }
};

export default authMiddleware;
