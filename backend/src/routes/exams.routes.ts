
import { Router, Request, Response } from 'express';
import pool from '../config/database.js';
import authMiddleware from '../middleware/auth.middleware.js';

const router = Router();

// GET ALL EXAMS
router.get('/', authMiddleware, async (req: Request, res: Response) => {
  try {
    const [rows] = await pool.execute(
      `SELECT id, subject, exam_date
       FROM exams
       WHERE user_id = ?
       ORDER BY exam_date ASC`,
      [req.userId]
    );

    res.json({ exams: rows });
  } catch (error) {
    console.error('Get exams error:', error);
    res.status(500).json({ message: 'Failed to load exams.' });
  }
});

// ADD EXAM
router.post('/', authMiddleware, async (req: Request, res: Response) => {
  try {
    const { subject, exam_date } = req.body;

    if (
      typeof subject !== 'string' ||
      !subject.trim() ||
      typeof exam_date !== 'string' ||
      !/^\d{4}-\d{2}-\d{2}$/.test(exam_date)
    ) {
      res.status(400).json({
        message: 'Subject and a valid exam date are required.'
      });
      return;
    }

    const [result]: any = await pool.execute(
      `INSERT INTO exams (user_id, subject, exam_date)
       VALUES (?, ?, ?)`,
      [req.userId, subject.trim(), exam_date]
    );

    res.status(201).json({
      message: 'Exam added successfully.',
      examId: result.insertId
    });
  } catch (error) {
    console.error('Add exam error:', error);
    res.status(500).json({ message: 'Failed to add exam.' });
  }
});

// DELETE EXAM
router.delete('/:id', authMiddleware, async (req: Request, res: Response) => {
  try {
    const examId = Number(req.params.id);

    if (!Number.isInteger(examId) || examId <= 0) {
      res.status(400).json({ message: 'Invalid exam ID.' });
      return;
    }

    const [result]: any = await pool.execute(
      'DELETE FROM exams WHERE id = ? AND user_id = ?',
      [examId, req.userId]
    );

    if (result.affectedRows === 0) {
      res.status(404).json({ message: 'Exam not found.' });
      return;
    }

    res.json({ message: 'Exam deleted successfully.' });
  } catch (error) {
    console.error('Delete exam error:', error);
    res.status(500).json({ message: 'Failed to delete exam.' });
  }
});

export default router;
