# API Documentation

## Cloud Functions API

### Base URL
```
https://us-central1-appserviciosm.cloudfunctions.net
```

### Authentication
All endpoints require Firebase Authentication. Include the ID token in the Authorization header:
```
Authorization: Bearer <firebase_id_token>
```

---

## Payment Functions

### Create Connect Account
Creates a Stripe Connect account for a professional user.

**Endpoint**: `createConnectAccount`

**Method**: `HTTPS Callable`

**Auth Required**: Yes (Professional role)

**Request Body**:
```typescript
{
  email: string;
  country?: string;  // Default: "US"
  refreshUrl: string;
  returnUrl: string;
}
```

**Response**:
```typescript
{
  accountId: string;
  onboardingUrl: string;
}
```

**Example Usage (Flutter)**:
```dart
final result = await FirebaseFunctions.instance
  .httpsCallable('createConnectAccount')
  .call({
    'email': 'professional@example.com',
    'country': 'US',
    'refreshUrl': 'https://app.com/onboarding/refresh',
    'returnUrl': 'https://app.com/onboarding/complete',
  });

final accountId = result.data['accountId'];
final onboardingUrl = result.data['onboardingUrl'];
```

**Errors**:
- `unauthenticated`: User not authenticated
- `permission-denied`: User is not a professional
- `internal`: Stripe error or server error

---

### Process Booking Payment
Processes payment for a confirmed booking with automatic 85/15 split.

**Endpoint**: `processBookingPayment`

**Method**: `HTTPS Callable`

**Auth Required**: Yes (Client role, must own the booking)

**Request Body**:
```typescript
{
  bookingId: string;
  paymentMethodId: string;  // Stripe payment method ID
}
```

**Response**:
```typescript
{
  success: boolean;
  paymentId: string;
  paymentIntentId: string;
}
```

**Example Usage (Flutter)**:
```dart
final result = await FirebaseFunctions.instance
  .httpsCallable('processBookingPayment')
  .call({
    'bookingId': 'booking123',
    'paymentMethodId': 'pm_abc123',
  });

if (result.data['success']) {
  final paymentId = result.data['paymentId'];
  // Handle success
}
```

**Errors**:
- `unauthenticated`: User not authenticated
- `not-found`: Booking not found
- `permission-denied`: User doesn't own this booking
- `failed-precondition`: Booking status is not 'confirmed' or professional hasn't set up payments
- `internal`: Payment processing failed

---

## Firestore Triggers

### On Booking Status Change
Automatically triggered when a booking status changes.

**Trigger**: `onUpdate` on `bookings/{bookingId}`

**Actions**:
- Creates notification for client
- Creates notification for professional
- If status is 'completed', enables review capability

**No direct API call needed** - automatically triggered by Firestore updates.

---

### On Booking Created
Automatically triggered when a new booking is created.

**Trigger**: `onCreate` on `bookings/{bookingId}`

**Actions**:
- Creates a chat between client and professional
- Updates booking document with chatId

**No direct API call needed** - automatically triggered by Firestore writes.

---

### On Message Created
Automatically triggered when a new message is sent in a chat.

**Trigger**: `onCreate` on `chats/{chatId}/messages/{messageId}`

**Actions**:
- Updates chat metadata (lastMessage, lastMessageAt)
- Increments unread count for other participants
- Sends notification to other participants

**No direct API call needed** - automatically triggered by Firestore writes.

---

### On Review Created
Automatically triggered when a new review is created.

**Trigger**: `onCreate` on `reviews/{reviewId}`

**Actions**:
- Updates professional's average rating
- Updates professional's review count

**No direct API call needed** - automatically triggered by Firestore writes.

---

### Aggregate Metrics
Scheduled function that runs daily at midnight to aggregate platform metrics.

**Trigger**: `Pub/Sub` scheduled (daily at 00:00 UTC)

**Actions**:
- Counts users by role
- Counts bookings by status
- Calculates daily revenue (total, platform, professional)
- Stores metrics in `metrics` collection

**No direct API call needed** - automatically scheduled.

---

## Firestore Collections API

### Users Collection

**Path**: `/users/{userId}`

**Security**: 
- Anyone authenticated can create their own user document
- Users can read their own profile
- Admins can read all profiles
- Users can update their own profile (except role and status)
- Only admins can update role and status

**Document Structure**:
```typescript
{
  id: string;
  email: string;
  name: string;
  role: "admin" | "professional" | "client";
  phoneNumber?: string;
  photoUrl?: string;
  bio?: string;
  address?: string;
  latitude?: number;
  longitude?: number;
  stripeAccountId?: string;      // Professional only
  stripeAccountStatus?: string;  // Professional only
  rating?: number;               // Professional only
  reviewCount?: number;          // Professional only
  serviceCategories?: string[];  // Professional only
  status?: "pending" | "approved" | "rejected";  // Professional only
  createdAt: Timestamp;
  updatedAt: Timestamp;
}
```

**Example Read (Flutter)**:
```dart
final doc = await FirebaseFirestore.instance
  .collection('users')
  .doc(userId)
  .get();

final user = UserModel.fromJson(doc.data()!);
```

**Example Update (Flutter)**:
```dart
await FirebaseFirestore.instance
  .collection('users')
  .doc(userId)
  .update({
    'name': 'New Name',
    'bio': 'New bio',
    'updatedAt': FieldValue.serverTimestamp(),
  });
```

---

### Services Collection

**Path**: `/services/{serviceId}`

**Security**:
- Authenticated users can read approved services
- Admins can read all services
- Professionals can read their own services
- Approved professionals can create services
- Professionals can update their own services (except status)
- Admins can update service status

**Document Structure**:
```typescript
{
  id: string;
  professionalId: string;
  title: string;
  description: string;
  category: string;
  price: number;
  currency: string;
  durationMinutes: number;
  imageUrls: string[];
  address?: string;
  latitude?: number;
  longitude?: number;
  isActive: boolean;
  status: "pending" | "approved" | "rejected";
  createdAt: Timestamp;
  updatedAt: Timestamp;
}
```

**Example Query (Flutter)**:
```dart
final snapshot = await FirebaseFirestore.instance
  .collection('services')
  .where('status', isEqualTo: 'approved')
  .where('isActive', isEqualTo: true)
  .orderBy('createdAt', descending: true)
  .limit(20)
  .get();

final services = snapshot.docs
  .map((doc) => ServiceModel.fromJson(doc.data()))
  .toList();
```

---

### Bookings Collection

**Path**: `/bookings/{bookingId}`

**Security**:
- Clients can read their own bookings
- Professionals can read bookings for their services
- Admins can read all bookings
- Clients can create bookings (status must be 'pending')
- Professionals can update booking status
- Clients can cancel their pending bookings

**Document Structure**:
```typescript
{
  id: string;
  clientId: string;
  professionalId: string;
  serviceId: string;
  status: "pending" | "confirmed" | "paid" | "inProgress" | "completed" | "cancelled" | "refunded";
  scheduledDate: Timestamp;
  durationMinutes: number;
  price: number;
  currency: string;
  notes?: string;
  address?: string;
  latitude?: number;
  longitude?: number;
  chatId?: string;
  paymentId?: string;
  canReview: boolean;
  createdAt: Timestamp;
  updatedAt: Timestamp;
}
```

**Example Create (Flutter)**:
```dart
final bookingRef = FirebaseFirestore.instance
  .collection('bookings')
  .doc();

await bookingRef.set({
  'id': bookingRef.id,
  'clientId': currentUserId,
  'professionalId': service.professionalId,
  'serviceId': service.id,
  'status': 'pending',
  'scheduledDate': scheduledDate,
  'durationMinutes': service.durationMinutes,
  'price': service.price,
  'currency': 'USD',
  'notes': notes,
  'canReview': false,
  'createdAt': FieldValue.serverTimestamp(),
  'updatedAt': FieldValue.serverTimestamp(),
});
```

---

### Chats Collection

**Path**: `/chats/{chatId}`

**Security**:
- Participants can read chat metadata
- Admins can read all chats
- System creates chats (via Cloud Functions)
- No manual updates or deletes allowed

**Document Structure**:
```typescript
{
  id: string;
  bookingId: string;
  participants: string[];
  participantInfo: {
    [userId: string]: {
      role: string;
      unreadCount: number;
    }
  };
  lastMessage?: string;
  lastMessageAt?: Timestamp;
  createdAt: Timestamp;
}
```

---

### Messages Subcollection

**Path**: `/chats/{chatId}/messages/{messageId}`

**Security**:
- Participants can read messages
- Participants can create messages (senderId must match auth.uid)
- No updates or deletes allowed

**Document Structure**:
```typescript
{
  id: string;
  chatId: string;
  senderId: string;
  text: string;
  imageUrl?: string;
  type: "text" | "image" | "system";
  createdAt: Timestamp;
}
```

**Example Send Message (Flutter)**:
```dart
final messageRef = FirebaseFirestore.instance
  .collection('chats')
  .doc(chatId)
  .collection('messages')
  .doc();

await messageRef.set({
  'id': messageRef.id,
  'chatId': chatId,
  'senderId': currentUserId,
  'text': messageText,
  'type': 'text',
  'createdAt': FieldValue.serverTimestamp(),
});
```

**Example Listen to Messages (Flutter)**:
```dart
FirebaseFirestore.instance
  .collection('chats')
  .doc(chatId)
  .collection('messages')
  .orderBy('createdAt', descending: true)
  .limit(50)
  .snapshots()
  .listen((snapshot) {
    final messages = snapshot.docs
      .map((doc) => MessageModel.fromJson(doc.data()))
      .toList();
    // Update UI with messages
  });
```

---

### Payments Collection

**Path**: `/payments/{paymentId}`

**Security**:
- Users can read their own payments (as client or professional)
- Admins can read all payments
- Only Cloud Functions can write to payments

**Document Structure**:
```typescript
{
  id: string;
  bookingId: string;
  clientId: string;
  professionalId: string;
  amount: number;
  platformFee: number;          // 15%
  professionalAmount: number;   // 85%
  currency: string;
  status: "pending" | "processing" | "succeeded" | "failed" | "refunded";
  stripePaymentIntentId?: string;
  failureMessage?: string;
  createdAt: Timestamp;
}
```

---

### Reviews Collection

**Path**: `/reviews/{reviewId}`

**Security**:
- Anyone can read approved reviews
- Admins can read all reviews
- Clients can create reviews for completed bookings (status must be 'pending')
- Users can read their own reviews
- Admins can update review status

**Document Structure**:
```typescript
{
  id: string;
  bookingId: string;
  clientId: string;
  professionalId: string;
  serviceId: string;
  rating: number;  // 1-5
  comment: string;
  status: "pending" | "approved" | "rejected";
  createdAt: Timestamp;
}
```

**Example Create (Flutter)**:
```dart
final reviewRef = FirebaseFirestore.instance
  .collection('reviews')
  .doc();

await reviewRef.set({
  'id': reviewRef.id,
  'bookingId': booking.id,
  'clientId': currentUserId,
  'professionalId': booking.professionalId,
  'serviceId': booking.serviceId,
  'rating': rating,
  'comment': comment,
  'status': 'pending',
  'createdAt': FieldValue.serverTimestamp(),
});
```

---

## Rate Limits

- Firestore: 10,000 reads/writes per second (can be increased)
- Cloud Functions: 1,000 concurrent executions (can be increased)
- Firebase Authentication: 10 requests per second per IP

## Error Codes

| Code | Description |
|------|-------------|
| `permission-denied` | User doesn't have permission |
| `unauthenticated` | User not authenticated |
| `not-found` | Document not found |
| `already-exists` | Document already exists |
| `failed-precondition` | Operation not allowed in current state |
| `internal` | Server error |
| `invalid-argument` | Invalid request data |

## Support

For API support, contact: support@appserviciosm.com
