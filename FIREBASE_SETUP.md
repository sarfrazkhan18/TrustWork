# TrustWork Pakistan - Firebase Migration Guide

## Overview
This document outlines the steps to complete the migration from Supabase to Firebase.

## What Was Changed

### 1. Dependencies Updated (`pubspec.yaml`)
- Removed: `supabase_flutter: ^1.10.24`
- Added: 
  - `firebase_core: ^2.24.2`
  - `firebase_auth: ^4.16.0`
  - `cloud_firestore: ^4.14.0`
  - `firebase_storage: ^11.5.0`
  - `firebase_messaging: ^14.7.10`

### 2. Main.dart Updated
- Replaced Supabase initialization with Firebase initialization

### 3. Auth Service Rewritten
- New [`auth_service.dart`](lib/core/services/auth_service.dart) uses Firebase Auth
- Phone OTP verification using Firebase's `verifyPhoneNumber`
- Firestore integration for user profiles

### 4. New Files Created
- [`firebase_service.dart`](lib/core/services/firebase_service.dart) - Database and Storage helpers
- [`firebase_config.dart`](lib/core/constants/firebase_config.dart) - Configuration template

## Firebase Setup Steps

### Step 1: Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com)
2. Click "Add project"
3. Enter name: `trustwork-pakistan`
4. Disable Google Analytics (optional, saves resources)
5. Click "Create project"

### Step 2: Enable Authentication
1. In Firebase Console, go to **Build > Authentication**
2. Click "Get Started"
3. Go to **Sign-in method** tab
4. Enable **Phone** provider
5. Add your supported phone numbers for testing (optional)

### Step 3: Enable Cloud Firestore
1. Go to **Build > Cloud Firestore**
2. Click "Create database"
3. Choose location (asia-south1 for Pakistan)
4. Start in **Test mode** (allows read/write for 30 days)
5. Later, set up security rules for production

### Step 4: Enable Storage
1. Go to **Build > Storage**
2. Click "Get Started"
3. Start in **Test mode**
4. Choose location (asia-south1)

### Step 5: Add Android App
1. In Firebase Console, go to Project Overview
2. Click Android icon
3. Package name: `com.trustwork.pakistan`
4. Download `google-services.json`
5. Place in: `android/app/google-services.json`

### Step 6: Configure Android Build Files

In `android/build.gradle` (project level), add:
```groovy
buildscript {
    dependencies {
        classpath 'com.google.gms:google-services:4.4.0'
    }
}
```

In `android/app/build.gradle` (app level), add:
```groovy
apply plugin: 'com.google.gms.google-services'
```

### Step 7: Update Main.dart
Replace placeholder values in `lib/main.dart`:
```dart
await Firebase.initializeApp(
  options: FirebaseOptions(
    apiKey: 'YOUR_ACTUAL_API_KEY',
    appId: 'YOUR_ACTUAL_APP_ID',
    messagingSenderId: 'YOUR_ACTUAL_SENDER_ID',
    projectId: 'trustwork-pakistan',
    storageBucket: 'YOUR_ACTUAL_STORAGE_BUCKET',
  ),
);
```

## Firestore Data Structure

### Users Collection
```
users/{userId}
  - id: string
  - phone_number: string
  - role: string ('employer' | 'worker')
  - full_name: string
  - profile_image_url: string
  - language_pref: string
  - is_active: boolean
  - created_at: timestamp
```

### Worker Profiles Collection
```
worker_profiles/{userId}
  - id: string
  - user_id: string
  - cnic_number: string
  - cnic_front_url: string
  - cnic_back_url: string
  - date_of_birth: timestamp
  - gender: string
  - city: string
  - area: string
  - full_address: string
  - latitude: double
  - longitude: double
  - skills: array
  - work_experience_years: number
  - bio: string
  - audio_intro_url: string
  - is_available: boolean
  - daily_rate: number
  - monthly_rate: number
  - work_type_preference: array
  - phone_verified_at: timestamp
  - cnic_verified_at: timestamp
  - cnic_verified_by: string
  - police_check_status: string
  - police_check_date: timestamp
  - trust_score: number
  - profile_views: number
  - jobs_completed: number
  - average_rating: number
  - total_reviews: number
  - created_at: timestamp
```

### Reviews Collection
```
reviews/{reviewId}
  - id: string
  - reviewer_id: string
  - worker_id: string
  - rating: number
  - review_text: string
  - is_employer_review: boolean
  - job_id: string
  - created_at: timestamp
```

## Free Tier Benefits

Firebase's Spark Plan (Free) is very generous:

| Service | Free Tier Limit |
|---------|-----------------|
| Authentication | 10,000 SMS/month |
| Firestore | 1GB storage, 50K reads/day, 20K writes/day |
| Storage | 5GB |
| Cloud Messaging | Unlimited |
| Analytics | Unlimited |

For a startup in Pakistan, this should be more than sufficient for the first 1-2 years.

## Next Development Steps

With Firebase now integrated, the next features to implement:

1. **Complete Worker Home Screen** - Jobs & Applications
2. **Saved Workers Feature** - Employers can save favorite workers
3. **Chat/Messaging** - Real-time chat between employers and workers
4. **Push Notifications** - Job alerts, application updates
5. **Job Posting** - Employers can post job requirements
6. **Application Management** - Workers can apply to jobs
7. **Reviews System** - Rating and reviews after jobs

## Support

For issues with Firebase setup:
- [Firebase Documentation](https://firebase.google.com/docs)
- [Firebase Auth Docs](https://firebase.google.com/docs/auth)
- [Cloud Firestore Docs](https://firebase.google.com/docs/firestore)
