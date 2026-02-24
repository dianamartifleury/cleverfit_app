🥗 CleverFit — AI-Powered Personalized Nutrition App

Flutter + Firebase application that generates, stores and manages personalized weekly meal plans with real-time cloud sync.

🚀 Overview

CleverFit is a cross-platform Flutter application that allows users to:

Create personalized dietary profiles

Generate weekly meal plans

Save menus to the cloud (Firestore)

Mark favorites ⭐

Edit or delete saved menus

Access data in real time via StreamBuilder

Secure data with Firebase Authentication

The app follows a scalable multi-user architecture using Firebase backend services.

📱 Features
🔐 Authentication

Firebase Authentication

Secure user-based data isolation

Firestore rules per-user access control

🧠 Personalized Diet Setup

Multi-step animated form

Dietary preferences

Intolerances

Preferred and excluded foods

📅 Weekly Menu Generation

Structured weekly menu view

Daily macro breakdown

Tab-based navigation

💾 Cloud Menu Storage

Save menus in Firestore

Real-time updates via StreamBuilder

User-specific subcollections

⭐ Advanced Menu Management

Mark menus as Favorite

Delete via swipe (Dismissible)

Sort favorites first

Real-time UI sync

🏗 Architecture

Frontend

Flutter

Stateful + Animated UI

Clean component separation

Backend

Firebase Authentication

Cloud Firestore

Secure rules per user

Subcollection-based data structure

Firestore Structure:

users
 └── {userId}
      └── saved_menus
            └── {menuId}
                ├── title
                ├── description
                ├── icon
                ├── isFavorite
                ├── createdAt
                └── menu (weekly structure)

🔥 Technical Highlights

Real-time Firestore streams

Advanced Firestore security rules

Multi-level collection architecture

Dynamic UI rebuilds

Swipe-to-delete implementation

Clean Firebase UID-based data modeling

Animated multi-step forms

State management without external packages

Production-ready Firestore integration

🛠 Tech Stack

Flutter

Dart

Firebase Auth

Cloud Firestore

Material Design

Google Fonts

📸 Screenshots

(Add screenshots here for recruiters — highly recommended)

assets/screens/home.png
assets/screens/menu.png
assets/screens/saved.png

🔐 Security Rules (Simplified)
match /databases/{database}/documents {
  match /users/{userId}/{document=**} {
    allow read, write: if request.auth != null
      && request.auth.uid == userId;
  }
}

📈 Future Improvements

AI-generated meal planning

PDF export

Share menu functionality

Dark mode

Nutrition analytics dashboard

Admin dashboard

Cloud Functions integration

👩‍💻 Author

Diana
Flutter Developer
Firebase | UI/UX | Scalable Mobile Architecture