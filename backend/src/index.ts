
import express from 'express';
import cors from 'cors';
import 'dotenv/config';

import authRoutes from './routes/auth.routes.js';
import taskRoutes from './routes/tasks.routes.js';
import examRoutes from './routes/exams.routes.js';
import scheduleRoutes from './routes/schedule.routes.js';
import aiRoutes from './routes/ai.routes.js';
import studyPlanRoutes from './routes/study-plan.routes.js';

const app = express();

app.use(cors());
app.use(express.json({ limit: '8mb' }));

// Existing API routes
app.use('/api/auth', authRoutes);
app.use('/api/tasks', taskRoutes);
app.use('/api/exams', examRoutes);
app.use('/api/schedule', scheduleRoutes);
app.use('/api/ai', aiRoutes);

// Automatic Study Plan route
app.use('/api/study-plan', studyPlanRoutes);

app.get('/', (_req, res) => {
  res.send('Study Planner API is running');
});

const PORT = Number(process.env.PORT) || 3000;

app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});
