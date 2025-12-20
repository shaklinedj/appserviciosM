# AppServiciosM - Project Overview

## 🎯 Executive Summary

AppServiciosM is a complete Flutter-based marketplace monorepo designed for women helping women. The platform connects professional service providers with clients through a secure, scalable, and real-time infrastructure built on Firebase.

### Key Metrics
- **Total Files**: 43 (code, config, and documentation)
- **Lines of Code**: ~3,500+ lines
- **Architecture**: Monorepo with shared packages
- **Platforms**: Mobile (iOS/Android) + Web (Admin Panel)
- **Backend**: Firebase (Firestore, Auth, Storage, Functions, Hosting)

## 📊 Architecture Overview

```
┌─────────────────────────────────────────────────────────────────┐
│                        Client Applications                       │
├────────────────────────────┬────────────────────────────────────┤
│   Mobile App (Flutter)     │    Web Admin (Flutter)             │
│   - iOS & Android          │    - Dashboard                     │
│   - Real-time Map          │    - User Management               │
│   - Booking System         │    - Payment Tracking              │
│   - Chat                   │    - Analytics                     │
│   - Payments               │                                    │
└────────────────────────────┴────────────────────────────────────┘
                              │
                              │ Firebase SDK
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                      Firebase Services                           │
├────────────────┬──────────────┬──────────────┬──────────────────┤
│ Authentication │   Firestore  │   Storage    │   Hosting        │
│ - Email/Pass   │ - Real-time  │ - Images     │ - Web Deploy     │
│ - Multi-role   │ - Security   │ - Files      │                  │
└────────────────┴──────────────┴──────────────┴──────────────────┘
                              │
                              │ Triggers & HTTP
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                     Cloud Functions (Node.js)                    │
├────────────────────────────────────────────────────────────────┤
│ - Payment Processing (Stripe Connect)                           │
│ - Booking Management                                            │
│ - Notification System                                           │
│ - Chat Management                                               │
│ - Metrics Aggregation                                           │
│ - Review Management                                             │
└─────────────────────────────────────────────────────────────────┘
                              │
                              │ Stripe API
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                         Stripe Connect                           │
│                     (Payment Processing)                         │
│                     85% → Professional                           │
│                     15% → Platform                               │
└─────────────────────────────────────────────────────────────────┘
```

## 📦 Project Structure

```
appserviciosM/
│
├── 📱 MOBILE APP
│   └── packages/mobile/
│       ├── lib/
│       │   ├── main.dart                    # App entry point
│       │   ├── firebase_options.dart        # Firebase config
│       │   └── src/
│       │       ├── core/
│       │       │   ├── routing/            # Navigation
│       │       │   └── theme/              # UI theme
│       │       └── features/
│       │           ├── auth/               # Login/Register
│       │           ├── home/               # Map & Navigation
│       │           ├── bookings/           # Booking management
│       │           ├── chat/               # Real-time chat
│       │           └── profile/            # User profile
│       └── pubspec.yaml
│
├── 💻 WEB ADMIN
│   └── packages/web/
│       ├── lib/
│       │   ├── main.dart
│       │   └── src/
│       │       ├── core/
│       │       └── features/
│       │           ├── dashboard/          # Overview & KPIs
│       │           ├── users/              # User management
│       │           ├── payments/           # Payment tracking
│       │           └── metrics/            # Analytics
│       ├── web/
│       │   └── index.html
│       └── pubspec.yaml
│
├── 📚 SHARED PACKAGES
│   └── packages/shared/core/
│       └── lib/
│           ├── src/
│           │   ├── models/                 # Data models
│           │   │   ├── user_model.dart
│           │   │   ├── service_model.dart
│           │   │   ├── booking_model.dart
│           │   │   ├── payment_model.dart
│           │   │   ├── chat_model.dart
│           │   │   ├── message_model.dart
│           │   │   └── review_model.dart
│           │   ├── enums/                  # Enumerations
│           │   │   ├── user_role.dart
│           │   │   ├── booking_status.dart
│           │   │   └── payment_status.dart
│           │   └── constants/              # App constants
│           └── appserviciosm_core.dart
│
├── ☁️ CLOUD FUNCTIONS
│   └── functions/
│       ├── src/
│       │   └── index.ts                    # All functions
│       ├── package.json
│       └── tsconfig.json
│
├── 🔥 FIREBASE CONFIG
│   ├── .firebaserc                         # Project config
│   ├── firebase.json                       # Service config
│   ├── firestore.rules                     # Security rules
│   ├── firestore.indexes.json              # DB indexes
│   └── storage.rules                       # Storage rules
│
├── 📖 DOCUMENTATION
│   ├── README.md                           # Main documentation
│   ├── SETUP.md                            # Setup guide
│   ├── API.md                              # API reference
│   ├── ARCHITECTURE.md                     # ADRs
│   ├── CONTRIBUTING.md                     # Contribution guide
│   └── DEPLOYMENT.md                       # Deployment guide
│
└── ⚙️ CONFIGURATION
    ├── .gitignore                          # Git ignore rules
    └── melos.yaml                          # Monorepo config
```

## 🔄 User Flows

### 1. Professional Registration & Setup
```
1. Register → 2. Email Verification → 3. Admin Approval → 
4. Stripe Connect Setup → 5. Create Services → 6. Go Live
```

### 2. Client Booking Flow
```
1. Browse Map → 2. Select Service → 3. Choose Date/Time → 
4. Confirm Booking → 5. Professional Confirms → 6. Process Payment → 
7. Service Delivery → 8. Complete & Review
```

### 3. Admin Management Flow
```
1. Review Pending Professionals → 2. Approve/Reject → 
3. Monitor Services → 4. Track Payments → 5. View Analytics
```

## 💳 Payment Flow

```
Client Payment ($100)
        │
        ├─→ Stripe Processing
        │
        ├─→ Platform Fee: $15 (15%)
        │   └─→ Firebase/Stripe account
        │
        └─→ Professional Amount: $85 (85%)
            └─→ Professional's Stripe Connect account
```

## 🗄️ Data Models

### Core Collections

1. **users** (7 fields + role-specific)
   - Authentication and profile data
   - Role: admin | professional | client
   
2. **services** (14 fields)
   - Professional offerings
   - Location-based with status approval
   
3. **bookings** (18 fields)
   - Service reservations
   - Status workflow: pending → confirmed → paid → inProgress → completed
   
4. **payments** (11 fields)
   - Transaction records
   - Automatic 85/15 split tracking
   
5. **chats** (7 fields)
   - Conversation metadata
   - Participant management
   
6. **messages** (7 fields, subcollection)
   - Chat messages
   - Real-time delivery
   
7. **reviews** (9 fields)
   - Service feedback
   - Rating aggregation

## 🔒 Security Model

### Role-Based Access Control (RBAC)

```typescript
Admin:
  ✅ Read all data
  ✅ Update user roles/status
  ✅ Approve/reject services
  ✅ Approve/reject reviews
  ✅ View all payments
  ✅ Access metrics

Professional:
  ✅ Create/update own services
  ✅ Read own bookings
  ✅ Update booking status
  ✅ Access booking chats
  ✅ View own payments
  ❌ Access other professionals' data

Client:
  ✅ Create bookings
  ✅ Read own bookings
  ✅ Cancel pending bookings
  ✅ Access booking chats
  ✅ Create reviews for completed services
  ✅ View own payments
  ❌ Access other clients' data
```

## ⚡ Cloud Functions

| Function | Type | Trigger | Purpose |
|----------|------|---------|---------|
| `createConnectAccount` | Callable | HTTP | Create Stripe Connect account |
| `processBookingPayment` | Callable | HTTP | Process payment with split |
| `onBookingStatusChange` | Trigger | Firestore Update | Send notifications |
| `onBookingConfirmed` | Trigger | Firestore Create | Create chat |
| `onMessageCreated` | Trigger | Firestore Create | Update chat metadata |
| `aggregateMetrics` | Scheduled | Pub/Sub | Daily metrics |
| `onReviewCreated` | Trigger | Firestore Create | Update ratings |

## 📱 Mobile App Features

### Core Screens
- ✅ Login/Register (with role selection)
- ✅ Home with Google Maps
- ✅ Service Listings
- ✅ Booking Management
- ✅ Real-time Chat
- ✅ User Profile
- ✅ Payment Integration

### Technical Stack
- Flutter 3.10+
- firebase_core, firebase_auth, cloud_firestore
- google_maps_flutter
- flutter_bloc (state management)
- go_router (navigation)
- flutter_stripe (payments)

## 💻 Web Admin Features

### Dashboard
- ✅ KPI Cards (users, bookings, revenue)
- ✅ User Management Table
- ✅ Payment Tracking
- ✅ Platform Metrics & Charts

### Technical Stack
- Flutter Web
- Navigation Rail
- Data Tables
- Chart Library (fl_chart)
- Responsive Design

## 🚀 Deployment Targets

### Mobile
- **Android**: Google Play Store (.aab)
- **iOS**: App Store (.ipa)

### Web
- **Firebase Hosting**: Admin panel
- **Custom Domain**: Optional

### Backend
- **Cloud Functions**: us-central1 (default)
- **Firestore**: Multi-region
- **Storage**: Multi-region

## 📊 Performance Considerations

### Database
- Indexed queries for common patterns
- Pagination on all lists (limit: 20)
- Denormalized data for read optimization

### Functions
- Memory: 256MB-1GB based on task
- Timeout: 60s-540s based on operation
- Cold start optimization with HTTP keep-alive

### Mobile
- Offline persistence enabled
- Image caching with cached_network_image
- Lazy loading for lists

## 🎯 Success Metrics

### Business KPIs
- Daily Active Users (DAU)
- Booking Conversion Rate
- Payment Success Rate
- Average Transaction Value
- Professional Approval Time

### Technical KPIs
- API Response Time (<200ms)
- App Load Time (<2s)
- Crash-free Rate (>99.5%)
- Function Success Rate (>99%)

## 🛠️ Development Commands

```bash
# Setup
melos bootstrap

# Development
melos analyze          # Lint all packages
melos format          # Format all packages
melos test            # Run all tests
melos clean           # Clean all packages

# Mobile
cd packages/mobile
flutter run           # Run on device
flutter test          # Run tests

# Web
cd packages/web
flutter run -d chrome # Run in browser
flutter build web     # Build for production

# Functions
cd functions
npm run serve         # Local emulator
npm run deploy        # Deploy to Firebase
```

## 📈 Roadmap

### Phase 1 (Complete) ✅
- Core architecture
- Basic CRUD operations
- Payment system
- Chat functionality

### Phase 2 (Planned)
- [ ] Push notifications
- [ ] Advanced search & filters
- [ ] Service categories expansion
- [ ] Review moderation

### Phase 3 (Future)
- [ ] Video consultations
- [ ] Subscription plans
- [ ] Advanced analytics
- [ ] Multi-language support

## 📞 Support & Resources

- **Documentation**: All .md files in root
- **Issues**: GitHub Issues
- **Discussions**: GitHub Discussions
- **Email**: support@appserviciosm.com

## 📄 License

MIT License - See LICENSE file for details

## 👥 Team

- **Architecture**: Designed for scalability
- **Security**: Role-based with Firebase rules
- **Payments**: Stripe Connect integration
- **Real-time**: Firestore-powered updates

---

**Built with ❤️ for women helping women**
