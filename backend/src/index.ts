
import express from 'express';
import cors from 'cors';
import dotenv from 'dotenv';

import authRoutes from './routes/auth.routes.js';
import taskRoutes from './routes/tasks.routes.js';
import examRoutes from './routes/exams.routes.js';
import scheduleRoutes from './routes/schedule.routes.js';

dotenv.config();

const app = express();

app.use(cors());
app.use(express.json({ limit: '8mb' }));

app.use('/api/auth', authRoutes);
app.use('/api/tasks', taskRoutes);
app.use('/api/exams', examRoutes);
app.use('/api/schedule', scheduleRoutes);

app.get('/', (_req, res) => {
  res.send('Study Planner API is running');
});

const PORT = Number(process.env.PORT) || 3000;

app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});
