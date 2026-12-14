# 📚 Study Planner

A full-stack Flutter-based academic planning application with a Node.js, Express, TypeScript backend and a MySQL database hosted on Aiven.

Study Planner helps students organize their academic activities, manage study tasks and exams, maintain their profiles, and improve their productivity through AI-powered study assistance and personalized study planning.

---

## 🎯 Project Overview

Study Planner provides students with a centralized platform to manage their academic responsibilities and organize their daily study activities.

The application was initially developed using mock data for demonstration and UI development. It was later integrated with a real backend API and a persistent MySQL database.

The latest version includes an AI Assistant and an automated seven-day Smart Study Plan, making it more than a traditional task management application.

## 🛠️ Technologies Used

### Frontend
- Flutter
- Dart
- Material Design

### Backend
- Node.js
- Express.js
- TypeScript
- REST API

### Database
- MySQL
- Aiven Cloud Database
- mysql2

### Authentication and Security
- JSON Web Tokens (JWT)
- bcryptjs
- Protected API routes
- Environment variables

### AI Integration
- Google Gemini API
- AI-powered conversational assistant
- Personalized study plan generation

### Email and Local Storage
- Brevo transactional email service
- SharedPreferences
- HTTP package

### Version Control
- Git
- GitHub

---

## ✨ Features

### 1. User Authentication

- User registration.
- Secure login using email and password.
- JWT-based authentication.
- Protected API routes.
- Password recovery through email verification.
- Six-digit password reset code.
- Reset code expiration after 10 minutes.
- Secure password updating.

### 2. User Profile

- Fetching user profile information.
- Updating user information.
- Uploading and updating profile images.

### 3. Task Management

- Fetching tasks from the database.
- Adding new tasks.
- Updating task completion status.
- Deleting tasks through the API.
- Persistent task storage.
- Task progress tracking.

### 4. Exam Management

- Fetching exams from the database.
- Adding new exams.
- Deleting exams through the API.
- Organizing upcoming exams.
- Persistent exam storage.

### 5. Study Schedule Management

- Fetching study schedule items from the database.
- Adding study sessions with a day, time, subject, and location.
- Deleting schedule items through the API.
- Displaying schedule items organized by day.
- Persistent schedule storage.

Tasks, exams, and schedule items are associated with the authenticated user.

### 6. AI Assistant

- AI-powered academic assistant using Google Gemini.
- Interactive conversations with the assistant.
- Support for Arabic and English responses.
- Assistance with study-related questions.
- Conversational interface with message history.

### 7. Smart Study Plan

- Automatically generates a personalized seven-day study plan.
- Allows students to select their available daily study time.
- Generates organized daily study sessions.
- Provides suggested subjects and activities.
- Includes explanations and study tips.
- Supports Arabic and English.
- Allows students to save generated study sessions to their personal schedule.

### 8. Modern User Interface

- Premium dark-themed interface.
- Consistent visual design across application screens.
- Customized navigation bar.
- Organized cards and interactive components.
- Responsive Flutter Web layout.

---

## 🔄 Mock Data to Database Integration

### Initial Version – Mock Data

During the initial development stage, mock data was used to:

- Display sample study tasks and exams.
- Test the user interface.
- Demonstrate task progress and completion.
- Develop the application before backend integration.

The original mock task and exam examples are retained in the source code for demonstration and reference.

### Updated Version – Backend Integration

The application was updated to communicate with a Node.js backend and a MySQL database.

Task, exam, and study schedule management use the backend API instead of relying on the original mock data.

Authentication and profile operations are also connected to the backend.

---

## 🗄️ Data Storage

| Feature | Storage |
|---|---|
| User accounts and authentication | Backend API and MySQL |
