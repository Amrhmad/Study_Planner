
import { Router, Request, Response } from 'express';
import { ResultSetHeader, RowDataPacket } from 'mysql2';
import db from '../config/database.js';
import authMiddleware from '../middleware/auth.middleware.js';

const router = Router();

interface Task extends RowDataPacket {
  id: number;
  user_id: number;
  title: string;
  subject: string;
  priority: 'Low' | 'Medium' | 'High';
  due_date: string | null;
  done: number;
  created_at: Date;
}

interface TaskBody {
  title: string;
  subject: string;
  priority?: 'Low' | 'Medium' | 'High';
  due_date?: string | null;
  done?: number;
}

// Apply authentication to all task routes
router.use(authMiddleware);

// GET ALL TASKS
router.get(
  '/',
  async (req: Request, res: Response): Promise<void> => {
    try {
      const [tasks] = await db.execute<Task[]>(
        `SELECT * FROM tasks
         WHERE user_id = ?
         ORDER BY created_at DESC`,
        [req.userId]
      );

      res.status(200).json({
        tasks
      });

    } catch (error) {
      console.error('Get tasks error:', error);

      res.status(500).json({
        message: 'Failed to fetch tasks.'
      });
    }
  }
);

// ADD NEW TASK
router.post(
  '/',
  async (
    req: Request<{}, {}, TaskBody>,
    res: Response
  ): Promise<void> => {
    try {
      const {
        title,
        subject,
        priority,
        due_date
      } = req.body;

      if (!title || !subject) {
        res.status(400).json({
          message: 'Title and subject are required.'
        });
        return;
      }

      const validPriorities = ['Low', 'Medium', 'High'];

      const selectedPriority = priority ?? 'Medium';

      if (!validPriorities.includes(selectedPriority)) {
        res.status(400).json({
          message: 'Invalid priority.'
        });
        return;
      }

      const [result] = await db.execute<ResultSetHeader>(
        `INSERT INTO tasks
         (user_id, title, subject, priority, due_date)
         VALUES (?, ?, ?, ?, ?)`,
        [
          req.userId,
          title,
          subject,
          selectedPriority,
          due_date || null
        ]
      );

      res.status(201).json({
        message: 'Task created successfully.',
        taskId: result.insertId
      });

    } catch (error) {
      console.error('Add task error:', error);

      res.status(500).json({
        message: 'Failed to create task.'
      });
    }
  }
);

// UPDATE TASK
router.put(
  '/:id',
  async (
    req: Request<{ id: string }, {}, TaskBody>,
    res: Response
  ): Promise<void> => {
    try {
      const { id } = req.params;

      const {
        title,
        subject,
        priority,
        due_date,
        done
      } = req.body;

      if (!Number.isInteger(Number(id)) || Number(id) <= 0) {
        res.status(400).json({
          message: 'Invalid task ID.'
        });
        return;
      }

      if (!title || !subject) {
        res.status(400).json({
          message: 'Title and subject are required.'
        });
        return;
      }

      const validPriorities = ['Low', 'Medium', 'High'];

      const selectedPriority = priority ?? 'Medium';

      if (!validPriorities.includes(selectedPriority)) {
        res.status(400).json({
          message: 'Invalid priority.'
        });
        return;
      }

      if (done !== undefined && ![0, 1].includes(done)) {
        res.status(400).json({
          message: 'Done must be 0 or 1.'
        });
        return;
      }

      const [result] = await db.execute<ResultSetHeader>(
        `UPDATE tasks
         SET title = ?,
             subject = ?,
             priority = ?,
             due_date = ?,
             done = ?
         WHERE id = ? AND user_id = ?`,
        [
          title,
          subject,
          selectedPriority,
          due_date || null,
          done ?? 0,
          Number(id),
          req.userId
        ]
      );

      if (result.affectedRows === 0) {
        res.status(404).json({
          message: 'Task not found.'
        });
        return;
      }

      res.status(200).json({
        message: 'Task updated successfully.'
      });

    } catch (error) {
      console.error('Update task error:', error);

      res.status(500).json({
        message: 'Failed to update task.'
      });
    }
  }
);

// DELETE TASK
router.delete(
  '/:id',
  async (
    req: Request<{ id: string }>,
    res: Response
  ): Promise<void> => {
    try {
      const { id } = req.params;

      if (!Number.isInteger(Number(id)) || Number(id) <= 0) {
        res.status(400).json({
          message: 'Invalid task ID.'
        });
        return;
      }

      const [result] = await db.execute<ResultSetHeader>(
        `DELETE FROM tasks
         WHERE id = ? AND user_id = ?`,
        [Number(id), req.userId]
      );

      if (result.affectedRows === 0) {
        res.status(404).json({
          message: 'Task not found.'
        });
        return;
      }

      res.status(200).json({
        message: 'Task deleted successfully.',
        affectedRows: result.affectedRows
      });

    } catch (error) {
      console.error('Delete task error:', error);

      res.status(500).json({
        message: 'Failed to delete task.'
      });
    }
  }
);

export default router;
