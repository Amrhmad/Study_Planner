# Study Planner

A Flutter-based study planner application with a Node.js, Express, TypeScript backend and a MySQL database hosted on Aiven.

## Project Overview

Study Planner helps students organize their academic tasks, track task completion, manage their profile, and plan their studies.

The application was initially developed using mock data for demonstration and UI development. It was later updated to integrate with a real backend API and MySQL database.

## Technologies Used

- **Frontend:** Flutter and Dart
- **Backend:** Node.js, Express.js, TypeScript
- **Database:** MySQL (Aiven)
- **API Communication:** HTTP and REST API
- **Authentication:** JWT
- **Local Storage:** SharedPreferences

## Mock Data to Database Integration

### Initial Version – Mock Data

During the initial development stage, mock data was used to:
- Display sample study tasks.
- Test the user interface.
- Demonstrate task progress and completion.
- Develop the application before backend integration.

The original mock task examples are retained in the source code for demonstration and reference.

### Updated Version – Backend Integration

The application was updated to communicate with a Node.js backend and a MySQL database.

The task management features now use the backend API instead of relying on the original mock task list.

Implemented task operations include:
- Fetching tasks from the database.
- Adding new tasks.
- Updating task completion status.
- Deleting tasks through the API.

Tasks are associated with the authenticated user.

### Data Storage

| Feature | Storage |
|---|---|
| User accounts and authentication | Backend API and MySQL |
| User profile | Backend API and MySQL |
| Study tasks | MySQL database hosted on Aiven |
| Exams | Local application state |
| Study schedule | Local application state |
| Original mock tasks | Retained in source code for demonstration |

## Project Structure

- `lib/` – Flutter application source code.
- `lib/screens/` – Application screens.
- `lib/services/api_service.dart` – API communication.
- `lib/app_state.dart` – Shared application state and mock data.
- `backend/` – Node.js and Express backend.
- `backend/src/routes/` – API routes.
- `backend/src/config/` – Database configuration.

## How to Run the Project

### 1. Backend Setup

Open a terminal:

```bash
cd backend
npm install
```

Configure the backend environment variables in a `.env` file with your MySQL/Aiven database connection details and JWT secret.

Start the backend:

```bash
npx tsx src/index.ts
```

The backend runs on:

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

- Database credentials and JWT secrets must be stored in environment variables.
- The `.env` file and database CA certificate must not be committed to GitHub.
- The project is developed for academic demonstration and learning purposes.

## Development Notes

This project demonstrates the transition from a Flutter application using mock data to an application integrated with a backend API and a persistent MySQL database.