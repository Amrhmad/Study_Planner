
import { Router } from 'express';
import pool from '../config/database.js';
import authMiddleware from '../middleware/auth.middleware.js';

const router = Router();

// جلب المواعيد الدراسية للمستخدم الحالي
router.get('/', authMiddleware, async (req, res) => {
  try {
    const [rows] = await pool.execute(
      "SELECT * FROM schedule WHERE user_id = ? ORDER BY FIELD(day, 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'), time",
      [req.userId]
    );

    res.json({ schedule: rows });
  } catch (error) {
    console.error('Get schedule error:', error);
    res.status(500).json({
      message: 'Failed to fetch schedule',
    });
  }
});

// إضافة موعد دراسي
router.post('/', authMiddleware, async (req, res) => {
  try {
    const { day, time, subject, location } = req.body;

    if (!day || !time || !subject || !location) {
      return res.status(400).json({
        message: 'Day, time, subject and location are required',
      });
    }

    const [result] = await pool.execute(
      'INSERT INTO schedule (user_id, day, time, subject, location) VALUES (?, ?, ?, ?, ?)',
      [
        req.userId,
        day,
        time,
        subject.trim(),
        location.trim(),
      ]
    );

    res.status(201).json({
      message: 'Schedule item added successfully',
      id: (result as any).insertId,
    });
  } catch (error) {
    console.error('Add schedule error:', error);
    res.status(500).json({
      message: 'Failed to add schedule item',
    });
  }
});

// حذف موعد دراسي خاص بالمستخدم الحالي
router.delete('/:id', authMiddleware, async (req, res) => {
  try {
    const id = Number(req.params.id);

    if (!Number.isInteger(id) || id <= 0) {
      return res.status(400).json({
        message: 'Invalid schedule ID',
      });
    }

    const [result] = await pool.execute(
      'DELETE FROM schedule WHERE id = ? AND user_id = ?',
      [id, req.userId]
    );

    if ((result as any).affectedRows === 0) {
      return res.status(404).json({
        message: 'Schedule item not found',
      });
    }

    res.json({
      message: 'Schedule item deleted successfully',
    });
  } catch (error) {
    console.error('Delete schedule error:', error);
    res.status(500).json({
      message: 'Failed to delete schedule item',
    });
  }
});

export default router;
