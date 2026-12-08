# Study Planner

A Flutter-based study planner application with a Node.js, Express, TypeScript backend and a MySQL database hosted on Aiven.

## Project Overview

Study Planner helps students organize their academic activities, manage study tasks and exams, maintain their profiles, and plan their studies through a weekly study schedule.

The application was initially developed using mock data for demonstration and UI development. It was later integrated with a real backend API and a persistent MySQL database.

## Technologies Used

- **Frontend:** Flutter and Dart
- **Backend:** Node.js, Express.js, TypeScript
- **Database:** MySQL (Aiven)
- **API Communication:** HTTP and REST API
- **Authentication:** JSON Web Tokens (JWT)
- **Password Security:** bcrypt
- **Password Recovery:** Brevo transactional email service
- **Local Storage:** SharedPreferences

## Features

### User Authentication

- User registration.
- Secure login using email and password.
- JWT-based authentication.
- Protected API routes.
- Password recovery through email verification.
- Six-digit password reset code.
- Reset code expiration after 10 minutes.
- Secure password updating.

### User Profile

- Fetching user profile information.
- Updating user information.
- Uploading and updating profile images.

### Task Management

- Fetching tasks from the database.
- Adding new tasks.
- Updating task completion status.
- Deleting tasks through the API.
- Persistent task storage.

### Exam Management

- Fetching exams from the database.
- Adding new exams.
- Deleting exams through the API.
- Persistent exam storage.

### Study Schedule Management

- Fetching study schedule items from the database.
- Adding classes with a day, time, subject, and location.
- Deleting schedule items through the API.
- Displaying schedule items organized by day.
- Persistent schedule storage.

Tasks, exams, and schedule items are associated with the authenticated user.

## Mock Data to Database Integration

### Initial Version – Mock Data

During the initial development stage, mock data was used to:

- Display sample study tasks and exams.
- Test the user interface.
- Demonstrate task progress and completion.
- Develop the application before backend integration.

The original mock task and exam examples are retained in the source code for demonstration and reference.

### Updated Version – Backend Integration

The application was updated to communicate with a Node.js backend and a MySQL database.

Task, exam, and study schedule management now use the backend API instead of relying on the original mock data.

## Data Storage

| Feature | Storage |
|---|---|
| User accounts and authentication | Backend API and MySQL |
| User profile | Backend API and MySQL |
| Study tasks | MySQL (Aiven) |
| Exams | MySQL (Aiven) |
| Study schedule | MySQL (Aiven) |
| Password reset codes | MySQL |
| Original mock tasks and exams | Retained in source code |

## Project Structure

- `lib/` – Flutter application source code.
- `lib/screens/` – Application screens.
- `lib/services/api_service.dart` – API communication.
- `lib/app_state.dart` – Shared application state and mock data.
- `lib/widgets/` – Reusable UI components.
- `backend/` – Node.js and Express backend.
- `backend/src/routes/` – Authentication, tasks, exams, and schedule API routes.
- `backend/src/config/` – Database configuration.
- `backend/src/middleware/` – Authentication middleware.

## How to Run the Project

### 1. Backend Setup

Open a terminal in the backend directory:

```bash
cd backend
npm install
```

Create a `.env` file inside the `backend/` directory and configure the following environment variables:

```env
DB_HOST=your_aiven_host
DB_PORT=your_aiven_port
DB_USER=your_database_user
DB_PASSWORD=your_database_password
DB_NAME=defaultdb

JWT_SECRET=your_secure_jwt_secret

BREVO_API_KEY=your_brevo_api_key
BREVO_SENDER_EMAIL=your_verified_sender_email
BREVO_SENDER_NAME=Study Planner
```

Place your Aiven CA certificate at the location expected by the database configuration.

Start the backend:

```bash
npx tsx src/index.ts
```

The backend runs at:

```text
http://localhost:3000
```

### 2. Flutter Setup

Open another terminal in the project root:

```bash
flutter pub get
flutter run -d chrome
```

Make sure the backend is running before using features that require the API.

## Security Notes

- Database credentials and API keys must be stored in environment variables.
- Passwords are hashed before being stored in the database.
- Password reset codes are stored as hashes and expire after 10 minutes.
- The `.env` file and database CA certificate must not be committed to GitHub.
- Never publish private credentials or API keys.

## Development Notes

This project demonstrates the transition from a Flutter application using mock data to a full-stack application integrated with a backend API and a persistent MySQL database.

It combines user authentication, profile management, task management, exam management, weekly study scheduling, and email-based password recovery in one application.

The project was developed for academic demonstration and learning purposes.