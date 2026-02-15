# TrustWork Pakistan - Development Plan

## Current App Status

### ✅ Implemented Features
1. **Authentication**
   - Phone OTP verification via Firebase Auth
   - Role selection (Employer/Worker)
   - Splash screen with app branding

2. **Worker Features**
   - Worker profile setup with:
     - CNIC verification (front/back images)
     - Personal details (DOB, gender)
     - Location (city, area, address with lat/long)
     - Skills selection
     - Work experience
     - Bio and audio introduction
   - Worker detail screen (for employers to view)
   - Basic worker home screen (placeholder)

3. **Employer Features**
   - Employer home screen with:
     - Worker search by city and skill
     - Filter by worker categories (House Maid, Driver, Cook, Electrician, Plumber, etc.)
     - Worker cards with verification badges

4. **Technical Infrastructure**
   - Firebase integration (Auth, Firestore, Storage)
   - GetX state management
   - Custom theming (light/dark)
   - Localization support (English, Urdu)

---

## 🚀 Next Changes Required (Priority Order)

### Phase 1: Core Job Features (High Priority)

#### 1.1 Job Postings System
- **Create Job Model** (`lib/models/job_model.dart`)
  - `id`, `employerId`, `title`, `description`
  - `requiredSkills` (List<String>)
  - `location` (city, area, fullAddress)
  - `salaryRange` (min, max)
  - `jobType` (full-time, part-time, contract)
  - `status` (open, closed, in-progress)
  - `createdAt`, `updatedAt`
  - `applicantsCount`

- **Create Job Service** (`lib/core/services/job_service.dart`)
  - `createJob()` - Post a new job
  - `getJobs()` - Fetch available jobs
  - `getJobsByEmployer()` - Jobs posted by employer
  - `updateJob()` - Edit job details
  - `deleteJob()` - Remove job posting

- **Create Post Job Screen** (`lib/features/employer/views/post_job_screen.dart`)
  - Form with all job details
  - Skill selection dropdown
  - Location picker
  - Salary range slider

#### 1.2 Job Listings for Workers
- **Update Worker Home Screen** (`lib/features/worker/views/worker_home_screen.dart`)
  - Replace placeholder with actual job list
  - Show matching jobs based on worker skills
  - Job cards with apply button

- **Create Job Detail Screen** (`lib/features/worker/views/job_detail_screen.dart`)
  - Full job description
  - Employer info
  - Apply button

#### 1.3 Job Applications
- **Create Application Model** (`lib/models/application_model.dart`)
  - `id`, `jobId`, `workerId`, `employerId`
  - `status` (pending, accepted, rejected)
  - `coverLetter`
  - `appliedAt`

- **Add Application Features**
  - Apply to job functionality
  - View applications (employer side)
  - Accept/reject applications

---

### Phase 2: Messaging & Communication (High Priority)

#### 2.1 In-App Chat
- **Create Chat Model** (`lib/models/chat_model.dart`)
  - `id`, `participants` (list of user IDs)
  - `lastMessage`, `lastMessageTime`
  - `unreadCount`

- **Create Message Model** (`lib/models/message_model.dart`)
  - `id`, `chatId`, `senderId`, `content`
  - `type` (text, image)
  - `timestamp`

- **Create Chat Service** (`lib/core/services/chat_service.dart`)
  - `createChat()`, `getChats()`, `sendMessage()`

- **Create Chat Screens**
  - Chat list screen (`lib/features/chat/views/chat_list_screen.dart`)
  - Chat detail screen (`lib/features/chat/views/chat_detail_screen.dart`)

---

### Phase 3: Profile & Settings (Medium Priority)

#### 3.1 Employer Profile
- **Create Employer Profile Screen** (`lib/features/employer/views/employer_profile_screen.dart`)
  - View/edit profile
  - Company name (optional)
  - Location
  - Profile image

#### 3.2 Worker Profile Management
- **Update Worker Profile Screen** (`lib/features/worker/views/worker_profile_screen.dart`)
  - View/edit complete profile
  - Toggle availability status
  - Upload new photos/documents

#### 3.3 Settings Screen
- **Create Settings Screen** (`lib/features/settings/views/settings_screen.dart`)
  - Language toggle (English/Urdu)
  - Notification preferences
  - Privacy settings
  - Help & Support
  - About app
  - Logout

---

### Phase 4: Enhanced Features (Medium Priority)

#### 4.1 Ratings & Reviews
- **Create Review Model** (`lib/models/review_model.dart`)
  - `id`, `reviewerId`, `revieweeId`, `jobId`
  - `rating` (1-5), `comment`
  - `createdAt`

- **Features**
  - Rate after job completion
  - Display average rating on profiles

#### 4.2 Notifications
- **Create Notification Model** (`lib/models/notification_model.dart`)
  - `id`, `userId`, `title`, `body`
  - `type`, `data` (related IDs)
  - `isRead`, `createdAt`

- **Firebase Cloud Messaging Integration**
  - Push notifications for:
    - New job matches
    - Application status changes
    - New messages

#### 4.3 Search & Filters Enhancement
- Advanced search filters
- Save search preferences
- Recent searches

---

### Phase 5: Additional Features (Low Priority)

#### 5.1 Admin Panel (Web-based)
- Manage users
- Approve/reject worker verifications
- View analytics

#### 5.2 Video Calling (Optional)
- Integration with WebRTC or third-party service

#### 5.3 Payment Integration (Future)
- In-app payments for premium features

---

## 📁 Suggested File Structure

```
lib/
├── features/
│   ├── chat/
│   │   ├── models/
│   │   ├── services/
│   │   └── views/
│   ├── jobs/
│   │   ├── models/
│   │   ├── services/
│   │   └── views/
│   │       ├── post_job_screen.dart
│   │       ├── job_detail_screen.dart
│   │       └── job_list_screen.dart
│   ├── applications/
│   │   ├── models/
│   │   └── views/
│   ├── settings/
│   │   └── views/
│   │       └── settings_screen.dart
│   └── reviews/
│       ├── models/
│       └── views/
├── models/
│   ├── job_model.dart
│   ├── application_model.dart
│   ├── chat_model.dart
│   ├── message_model.dart
│   ├── notification_model.dart
│   └── review_model.dart
└── core/
    └── services/
        ├── job_service.dart
        ├── chat_service.dart
        └── notification_service.dart
```

---

## 🔧 Technical Tasks

### Firebase Firestore Security Rules
- Set up proper read/write rules
- User data protection
- Job posting access control

### State Management
- Add GetX controllers for:
  - JobController
  - ChatController
  - NotificationController

### Testing
- Unit tests for services
- Widget tests for screens

### Performance
- Implement pagination for lists
- Image caching
- Lazy loading

---

## 📋 Implementation Order

1. **Job Model & Service** → Create data layer first
2. **Post Job Screen** → Employer posts jobs
3. **Worker Job List** → Workers see available jobs
4. **Job Applications** → Apply and manage applications
5. **Messaging** → In-app chat
6. **Profile Screens** → Complete user profiles
7. **Settings** → App configuration
8. **Notifications** → Push notifications
9. **Reviews** → Rating system
10. **Polish** → UI/UX improvements

---

## 📝 Notes

- All new screens should follow the existing theme in `app_theme.dart`
- Use existing color constants from `app_constants.dart`
- Maintain consistent navigation patterns with GetX
- Support both English and Urdu localization
- Ensure responsive design for all screen sizes
