# ??? Canteen Feedback & Waste
### Project No. 85 · Campus Life
> *The kitchen finally hears the dining hall, and the bins prove it.*

---

## ?? Demo Video
[?? Watch Demo Video](https://github.com/immaculate27806/canteen-feedback-waste)

## ?? Download APK
[?? Download Latest APK](https://github.com/immaculate27806/canteen-feedback-waste/releases)

---

## ?? About
A Flutter mobile application that helps school and university canteens understand what students think about meals and measure how much food is wasted.

**Three user roles:**
- ?? **Student** — View menu, rate meals, leave feedback
- ????? **Kitchen Staff** — Post meals, view dashboard, log waste, view reports
- ?? **Administrator** — Full access to all screens

---

## ?? Screenshots

| Login | Daily Menu | Kitchen Dashboard |
|-------|-----------|-------------------|
| ![Login](screenshots/login.png) | ![Menu](screenshots/menu.png) | ![Dashboard](screenshots/dashboard.png) |

| Food Waste Log | Weekly Report |
|---------------|---------------|
| ![Waste](screenshots/waste.png) | ![Report](screenshots/report.png) |

---

## ? Features

### Screen 1: Daily Menu
- Kitchen staff post meals available each day
- Students view today's menu with meal name and description
- Students can tap a meal to rate it

### Screen 2: Meal Rating & Feedback
- Students give a meal a rating out of 5 stars
- Students write optional comments (e.g. "The beans were too salty")
- One rating per student per meal (updates on re-submit)

### Screen 3: Kitchen Dashboard
- Kitchen staff view average star ratings per meal
- Shows total number of ratings per meal
- AI-powered keyword grouping of student comments
- Highlights top 5 most frequent complaint keywords

### Screen 4: Food Waste Log
- Staff record kilograms of food thrown away each day
- Associates waste with specific dishes
- Shows all waste logs sorted by date

### Screen 5: Weekly Report
- Shows top 3 popular meals (highest rated)
- Shows bottom 3 poor-rated meals (lowest rated, min 5 ratings)
- Shows total kilograms wasted per dish for the week

---

## ?? AI Summarization (Client-Side)
The app groups student comments by recurring keywords without any external API:
- Splits comments into tokens
- Removes stop words and short tokens
- Counts word frequencies
- Surfaces top 5 keywords per meal

**Example:** Comments like *"beans too salty"*, *"very salty beans"*, *"reduce salt in beans"* ? keyword **"beans" (3), "salty" (2), "salt" (2)**

---

## ??? Tech Stack
- **Flutter** — Mobile UI framework
- **Firebase Auth** — Email/password authentication
- **Cloud Firestore** — Real-time cloud database
- **Dart** — Programming language

---

## ?? Getting Started

### Prerequisites
- Flutter SDK
- Firebase account

### Setup
```bash
git clone https://github.com/immaculate27806/canteen-feedback-waste.git
cd canteen-feedback-waste
flutter pub get
flutter run
```

### Test Accounts
| Role | Email | Password |
|------|-------|----------|
| Student | student@canteen.com | password123 |
| Kitchen Staff | staff@canteen.com | password123 |
| Administrator | admin@canteen.com | password123 |

---

## ????? Developer
**Immaculate Mutarutwa** — Project No. 85, Campus Life
