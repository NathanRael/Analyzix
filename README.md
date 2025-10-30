# Analyzix - AI-Powered Resume Analyzer

**Analyzix** is a mobile application built to help job seekers optimize their resumes for specific job
opportunities. By using AI, it analyzes a user's resume against a job description and provides
actionable feedback to improve its effectiveness and pass through Applicant Tracking Systems (ATS).
The app is developed with Flutter and Firebase, ensuring a smooth, cross-platform experience.

## ✨ Features

- [x] **Secure User Authentication**: Simple and secure login and sign-up using Firebase
  Authentication.
- [x] **Resume Submission**: Upload a resume as a PDF or paste raw text for analysis.
- [x] **Cloudinary File Storage**: Securely stores all uploaded resume files using Cloudinary for
  robust and scalable management.
- [x] **AI-Powered Analysis**: Provides a detailed breakdown of your resume, including:
    - An overall match score.
    - Keyword analysis (matched vs. missing).
    - Section-by-section feedback.
- [x] **Actionable Suggestions**: Get concrete tips to improve your resume's content and formatting.
- [x] **ATS Compatibility Score**: See how well your resume is optimized for automated screening
  systems.
- [x] **Analysis History**: All reports are saved, allowing you to track improvements over time.
- [x] **Analysis Token Limits**: Limit daily analyses per user to prevent spam.

## 🛠️ Technology Stack

`*   **Frontend**: Flutter

* **State Management**: Riverpod
* **Backend & Database**: Firebase (Authentication, Firestore)
* **File Storage**: Cloudinary
* **Language**: Dart`

## 🚀 Installation Guide

Follow these steps to get a local copy of Analyzix up and running.

### Prerequisites

* You have the Flutter SDK installed.
* You have a Firebase project ready with Authentication and Firestore enabled.
* You have a Cloudinary account for file storage.

### Steps

1. **Clone the Repository**
   ```sh
   git clone https://github.com/NathanRael/Analyzix.git
   cd HireIQ
   ```

2. **Install Dependencies**
   ```sh
   flutter pub get
   ```

3. **Create Environment File**
    * In the root directory of the project, create a new file named `.env`.
    * Add your Cloudinary credentials to this file. This keeps your sensitive keys out of version
      control.

   **.env**
   ```env
   GROQ_API_KEY=
   ```

4. **Configure Firebase**
    * Follow the
      official [FlutterFire CLI documentation](https://firebase.google.com/docs/flutter/setup) to
      connect your Flutter app to your Firebase project.

5. **Run the App**
   ```sh
   flutter run
   ```