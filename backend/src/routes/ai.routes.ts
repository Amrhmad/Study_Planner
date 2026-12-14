
import { Router, Request, Response } from 'express';
import { GoogleGenAI } from '@google/genai';
import { RowDataPacket } from 'mysql2';
import db from '../config/database.js';
import authMiddleware from '../middleware/auth.middleware.js';

const router = Router();

// Protect all AI routes
router.use(authMiddleware);

// Check Gemini API key
const apiKey = process.env.GEMINI_API_KEY;

const ai = apiKey
  ? new GoogleGenAI({ apiKey })
  : null;

interface ChatHistoryItem {
  role: 'user' | 'model';
  text: string;
}

// POST /api/ai/chat
router.post(
  '/chat',
  async (req: Request, res: Response): Promise<void> => {
    try {
      const { message, history = [] } = req.body;

      // Validate message
      if (
        typeof message !== 'string' ||
        !message.trim() ||
        message.length > 4000
      ) {
        res.status(400).json({
          message: 'Please enter a valid message.'
        });
        return;
      }

      // Check API key
      if (!ai) {
        res.status(503).json({
          message: 'AI assistant is not configured.'
        });
        return;
      }

      // Get student's tasks
      const [tasks] = await db.execute<RowDataPacket[]>(
        `SELECT title, subject, priority, due_date, done
         FROM tasks
         WHERE user_id = ?
         ORDER BY due_date ASC`,
        [req.userId]
      );

      // Get student's exams
      const [exams] = await db.execute<RowDataPacket[]>(
        `SELECT subject, exam_date
         FROM exams
         WHERE user_id = ?
         ORDER BY exam_date ASC`,
        [req.userId]
      );

      // Prepare student information
      const studentContext = `
STUDENT TASKS:
${JSON.stringify(tasks, null, 2)}

STUDENT EXAMS:
${JSON.stringify(exams, null, 2)}
`;

      // Validate conversation history
      const safeHistory: ChatHistoryItem[] = Array.isArray(history)
        ? history
            .filter(
              (item: any) =>
                item &&
                (item.role === 'user' || item.role === 'model') &&
                typeof item.text === 'string'
            )
            .slice(-10)
            .map((item: any) => ({
              role: item.role,
              text: item.text.slice(0, 2000)
            }))
        : [];

      // Prepare conversation
      const contents = [
        ...safeHistory.map((item) => ({
          role: item.role,
          parts: [{ text: item.text }]
        })),
        {
          role: 'user' as const,
          parts: [{ text: message.trim() }]
        }
      ];

      // Ask Gemini
      const response = await ai.models.generateContent({
        model: 'gemini-3.8-flash',
        contents,
        config: {
          systemInstruction: `
You are Study Planner AI, a helpful and friendly study assistant.

LANGUAGE RULES (VERY IMPORTANT):
- Always identify the language of the student's LATEST message.
- Reply in exactly the same language as the latest message.
- If the latest message is Arabic, reply in Arabic.
- If the latest message is English, reply in English.
- If the latest message uses another language, reply in that language when possible.
- Do not let the language of previous messages override the latest message.
- Do not switch languages unless the student switches languages.
- If the student mixes Arabic and English, use the dominant language of the latest message.
- Keep technical terms in English when that makes the explanation clearer.

YOUR RESPONSIBILITIES:
Help students to:
- Organize their study time.
- Prepare for upcoming exams.
- Prioritize unfinished tasks.
- Create realistic study plans.
- Understand difficult study topics.
- Stay motivated and productive.

PERSONALIZATION:
Use the student's actual tasks and exams below
when giving personalized advice.

IMPORTANT RULES:
- Never claim that you added, edited, or deleted a task or exam.
- You can suggest actions, but the student must perform them in the app.
- Be clear, friendly, practical, and concise.
- Use simple language that students can easily understand.
- Format answers with headings or bullet points when useful.

${studentContext}
`
        }
      });

      // Return AI response
      res.status(200).json({
        reply:
          response.text ||
          'I could not generate a response. Please try again.'
      });

    } catch (error) {
      console.error('AI chat error:', error);

      res.status(500).json({
        message: 'AI assistant is temporarily unavailable.'
      });
    }
  }
);

export default router;
