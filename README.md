# taskly


Taskly – Smart Task Management App

Taskly is a Flutter-based mobile application designed to help users organize their daily activities, manage tasks, track progress, and build productive habits.

The application provides an organized way to create tasks, schedule activities, manage recurring tasks, set reminders, and review completed work.

Features

- User Authentication – Sign in using a Gmail account.
- Task Management – Create, edit, and manage daily tasks.
- Task Categories – Organize tasks using categories and subcategories.
- Task Scheduling – Set start dates and end dates for tasks.
- Calendar – View tasks by date and manage scheduled activities.
- Reminders – Set reminders before task deadlines.
- Recurring Tasks – Create tasks that repeat regularly.
- Task History – Review previous and completed tasks.
- Task Verification – Verify completed tasks to support accountability.

Technology Stack

Frontend

- Flutter
- Dart
- Material Design 3

Authentication

- Firebase Authentication
- Google Sign-In

Backend

- Node.js
- Fastify

Database

- PostgreSQL (planned)

Project Structure

taskly/
│
├── frontend/
│   ├── android/
│   ├── lib/
│   │   ├── models/
│   │   ├── screens/
│   │   ├── services/
│   │   ├── providers/
│   │   ├── theme/
│   │   └── main.dart
│   │
│   ├── test/
│   ├── pubspec.yaml
│   └── pubspec.lock
│
├── backend/
│   ├── src/
│   ├── package.json
│   └── .env
│
└── README.md

Getting Started

Prerequisites

Make sure you have installed:

- Flutter SDK
- Dart SDK
- Android Studio or VS Code
- Git
- Node.js (for backend development)

1. Clone the Repository

git clone https://github.com/Nebeyat/taskly.git

2. Navigate to the Frontend

cd taskly/frontend

3. Install Dependencies

flutter pub get

4. Run the Application

flutter run

Backend Setup

Navigate to the backend directory:

cd backend

Install dependencies:

npm install

Configure your environment variables in the ".env" file before starting the backend.

Application Goals

Taskly aims to make task management simple, organized, and effective by helping users:

- Plan their daily activities.
- Stay organized and focused.
- Track task completion.
- Build consistent habits.
- Review their productivity over time.

Developer

Fasika Tesfaye

Software Engineering Student | Mobile App Developer

Bahir Dar University, Ethiopia

License

This project is developed for educational and practical software development purposes.