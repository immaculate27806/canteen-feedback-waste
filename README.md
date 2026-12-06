# Canteen Feedback & Waste

![Poster](screenshots/poster.png)

**Project No. 85 - Campus Life**

> The kitchen finally hears the dining hall, and the bins prove it.

---

[![Download APK](https://img.shields.io/badge/Download-APK%20v1.0.0-brightgreen?style=for-the-badge)](https://github.com/immaculate27806/canteen-feedback-waste/releases)
![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)

---

## About

A Flutter mobile application that helps school and university canteens understand what students think about meals and measure how much food is wasted.

**Three user roles:**
- **Student** - View menu, rate meals, leave feedback
- **Kitchen Staff** - Post meals, view dashboard, log waste, view reports
- **Administrator** - Full access to all screens

---

## App Screen Previews

| Login | Daily Menu | Kitchen Dashboard |
|-------|-----------|-------------------|
| ![Login](screenshots/login.png) | ![Menu](screenshots/menu.png) | ![Dashboard](screenshots/dashboard.png) |

| Food Waste Log | Weekly Report |
|---------------|---------------|
| ![Waste](screenshots/waste.png) | ![Report](screenshots/report.png) |

---

## Features

### Screen 1: Daily Menu
- Kitchen staff post meals available each day
- Students view today's menu with meal name and description
- Students tap a meal to go to the rating screen

### Screen 2: Meal Rating & Feedback
- Students give a meal a rating out of 5 stars
- Students write optional comments (e.g. "The beans were too salty")
- One rating per student per meal - updates automatically on re-submit

### Screen 3: Kitchen Dashboard
- Kitchen staff view average star ratings per meal
- Shows total number of ratings per meal
- AI-powered keyword grouping of student comments
- Highlights top 5 most frequent complaint keywords (no external API needed)

### Screen 4: Food Waste Log
- Staff record kilograms of food thrown away each day
- Associates waste with specific dishes
- Shows all waste logs sorted by most recent date

### Screen 5: Weekly Report
- Shows top 3 popular meals (highest rated this week)
- Shows bottom 3 poor-rated meals (lowest rated, minimum 5 ratings)
- Shows total kilograms wasted per dish for the past 7 days

---

## AI Summarization (Client-Side)

The app groups student comments by recurring keywords without any external API:
- Splits comments into individual word tokens
- Removes stop words and short tokens (less than 4 characters)
- Counts word frequencies across all comments for a meal
- Surfaces top 5 keywords per meal with occurrence counts

**Example:** Comments like "beans too salty", "very salty beans today", "please reduce salt in beans"
become keywords: **beans (3), salty (2), salt (2)**

---

## How It Is Built

- **Framework:** Flutter (Dart)
- **Backend:** Firebase (Cloud Firestore + Firebase Auth)
- **State Management:** setState (built-in Flutter)

### Folder Structure

```
lib/
├── main.dart
├── firebase_options.dart
├── screens/
│   ├── login_screen.dart
│   ├── daily_menu_screen.dart
│   ├── rating_screen.dart
│   ├── dashboard_screen.dart
│   ├── waste_log_screen.dart
│   ├── weekly_report_screen.dart
│   └── staff_home_screen.dart
├── services/
│   ├── auth_service.dart
│   └── firestore_service.dart
├── models/
│   ├── menu_item.dart
│   ├── rating.dart
│   └── waste_log.dart
└── utils/
    └── keyword_grouper.dart
```

---

## Run It Yourself

1. Clone the repository:
```bash
git clone https://github.com/immaculate27806/canteen-feedback-waste.git
cd canteen-feedback-waste
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

4. Build APK:
```bash
flutter build apk --release
```

### Test Accounts

| Role | Email | Password |
|------|-------|----------|
| Student | student@canteen.com | password123 |
| Kitchen Staff | staff@canteen.com | password123 |
| Administrator | admin@canteen.com | password123 |

---

## Author

**MUTARUTWA Immaculate**
Student ID: 27806
Project No. 85 - Campus Life
