
import { Router, Request, Response } from 'express';
import { GoogleGenAI } from '@google/genai';
import { RowDataPacket } from 'mysql2';
import db from '../config/database.js';
import authMiddleware from '../middleware/auth.middleware.js';

const router = Router();

router.use(authMiddleware);

const apiKey = process.env.GEMINI_API_KEY;
const ai = apiKey ? new GoogleGenAI({ apiKey }) : null;

interface Task extends RowDataPacket {
  id: number;
  title: string;
  subject: string;
  priority: string;
  due_date: string | null;
  done: number;
}

interface Exam extends RowDataPacket {
  subject: string;
  exam_date: string;
}

router.post(
  '/generate',
  async (req: Request, res: Response): Promise<void> => {
    try {
      if (!ai) {
        res.status(503).json({
          message: 'AI assistant is not configured.',
        });
        return;
      }

      const availableMinutes = Number(req.body.availableMinutes ?? 180);

      const language = req.body.language === 'en' ? 'en' : 'ar';

      if (
        !Number.isInteger(availableMinutes) ||
        availableMinutes < 30 ||
        availableMinutes > 720
      ) {
        res.status(400).json({
          message: 'Available study time must be between 30 and 720 minutes.',
        });
        return;
      }

      // Get the student's unfinished tasks
      const [tasks] = await db.execute<Task[]>(
        `SELECT id, title, subject, priority, due_date, done
         FROM tasks
         WHERE user_id = ? AND done = 0
         ORDER BY due_date ASC`,
        [req.userId]
      );

      // Get the student's upcoming exams
      const [exams] = await db.execute<Exam[]>(
        `SELECT subject, exam_date
         FROM exams
         WHERE user_id = ?
           AND exam_date >= CURDATE()
         ORDER BY exam_date ASC`,
        [req.userId]
      );

      if (tasks.length === 0 && exams.length === 0) {
        res.status(400).json({
          message: 'Add some tasks or upcoming exams before generating a study plan.',
        });
        return;
      }

      const today = new Date().toISOString().slice(0, 10);

      const languageInstructions = language === 'en'
        ? `
LANGUAGE:
- Write the entire study plan in English.
- Use English for the title, summary, day names, subjects descriptions, activities, reasons, and tips.
- Use natural and clear English.
`
        : `
LANGUAGE:
- Write the entire study plan in Arabic.
- Use Arabic for the title, summary, day names, subjects descriptions, activities, reasons, and tips.
- Use clear and simple Arabic.
`;

      const prompt = `
You are Study Planner AI, an expert academic planning assistant.

Create a realistic personalized study plan for the next 7 days.

TODAY'S DATE: ${today}
AVAILABLE STUDY MINUTES PER DAY: ${availableMinutes}

STUDENT'S UNFINISHED TASKS:
${JSON.stringify(tasks)}

STUDENT'S UPCOMING EXAMS:
${JSON.stringify(exams)}

${languageInstructions}

IMPORTANT RULES:
- Use the student's actual tasks and exams.
- Prioritize exams that are closer and tasks with earlier due dates.
- Give high-priority tasks extra attention.
- Do not invent tasks, exams, or subjects.
- Do not schedule study sessions beyond the available daily minutes.
- Include breaks between study sessions.
- If there are no tasks or exams for a day, suggest reviewing previous subjects.
- Make the plan realistic and not overwhelming.
- Keep the JSON property names exactly as provided below.
- Return ONLY valid JSON. Do not use Markdown or code fences.

Use exactly this JSON structure:
{
  "title": "Study Plan",
  "summary": "Short summary of the plan",
  "days": [
    {
      "date": "YYYY-MM-DD",
      "dayName": "Day name",
      "sessions": [
        {
          "startTime": "09:00",
          "durationMinutes": 45,
          "subject": "Subject name",
          "taskTitle": "Task or review name",
          "activity": "What the student will study",
          "reason": "Why this session is important"
        }
      ]
    }
  ],
  "tips": [
    "Study tip"
  ]
}

Generate exactly 7 days, starting from today.
`;

      const response = await ai.models.generateContent({
        model: 'gemini-3.8-flash',
        contents: prompt,
        config: {
          responseMimeType: 'application/json',
        },
      });

      const responseText = response.text;

      if (!responseText) {
        throw new Error('AI returned an empty response.');
      }

      const plan = JSON.parse(responseText);

      if (!Array.isArray(plan.days) || plan.days.length !== 7) {
        throw new Error('AI returned an invalid study plan.');
      }

      res.status(200).json({
        message: 'Study plan generated successfully.',
        plan,
      });
    } catch (error) {
      console.error('Generate study plan error:', error);

      res.status(500).json({
        message: 'Failed to generate study plan. Please try again.',
      });
    }
  }
);

export default router;
