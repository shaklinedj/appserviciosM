# Deployment Guide

This guide covers deploying AppServiciosM to production environments.

## 📋 Pre-Deployment Checklist

### 1. Environment Setup
- [ ] Production Firebase project created
- [ ] Stripe account in production mode
- [ ] Domain name registered (optional for web)
- [ ] SSL certificates configured
- [ ] App store accounts created (iOS/Android)

### 2. Security Review
- [ ] Firestore security rules tested
- [ ] Storage rules tested
- [ ] API keys rotated
- [ ] Environment variables set
- [ ] CORS configuration reviewed

### 3. Testing
- [ ] All unit tests passing
- [ ] Integration tests passing
- [ ] Manual testing completed
- [ ] Performance testing done
- [ ] Security audit completed

### 4. Documentation
- [ ] API documentation updated
- [ ] User documentation complete
- [ ] Admin documentation complete
- [ ] Change log updated

## 🚀 Firebase Deployment

### 1. Switch to Production Project

```bash
# List available projects
firebase projects:list

# Switch to production
firebase use production

# Verify current project
firebase projects:list
```

### 2. Configure Environment Variables

```bash
# Set Stripe production keys
firebase functions:config:set \
  stripe.secret_key="sk_live_..." \
  stripe.publishable_key="pk_live_..." \
  stripe.webhook_secret="whsec_..."

# Set other environment variables
firebase functions:config:set \
  app.domain="https://appserviciosm.com" \
  app.support_email="support@appserviciosm.com"
```

### 3. Deploy Firestore Rules and Indexes

```bash
# Deploy security rules
firebase deploy --only firestore:rules

# Deploy indexes
firebase deploy --only firestore:indexes

# Verify in Firebase Console
```

### 4. Deploy Storage Rules

```bash
firebase deploy --only storage
```

### 5. Deploy Cloud Functions

```bash
cd functions

# Install production dependencies
npm ci

# Build TypeScript
npm run build

# Deploy functions
firebase deploy --only functions

# Or deploy specific functions
firebase deploy --only functions:processBookingPayment,functions:createConnectAccount

cd ..
```

**Function Deployment Options:**

```bash
# Deploy all functions
firebase deploy --only functions

# Deploy with increased memory
firebase deploy --only functions --set-env-vars FUNCTION_MEMORY=512MB

# Deploy with timeout
firebase deploy --only functions --set-env-vars FUNCTION_TIMEOUT=300s
```

### 6. Deploy Web Hosting

```bash
cd packages/web

# Build for production
flutter build web --release --web-renderer html

# Deploy to Firebase Hosting
cd ../..
firebase deploy --only hosting

# Or deploy with preview channel
firebase hosting:channel:deploy preview
```

### 7. Set up Custom Domain (Optional)

```bash
# Add custom domain in Firebase Console
# Then verify domain ownership
firebase hosting:sites:list

# Update DNS records as instructed
```

## 📱 Mobile App Deployment

### Android Deployment

#### 1. Prepare Release Build

```bash
cd packages/mobile

# Update version in pubspec.yaml
# version: 1.0.0+1
```

**Configure Signing (android/key.properties):**
```properties
storePassword=<password>
keyPassword=<password>
keyAlias=<alias>
storeFile=<path-to-keystore>
```

**Update android/app/build.gradle:**
```gradle
android {
    ...
    signingConfigs {
        release {
            keyAlias keystoreProperties['keyAlias']
            keyPassword keystoreProperties['keyPassword']
            storeFile file(keystoreProperties['storeFile'])
            storePassword keystoreProperties['storePassword']
        }
    }
    buildTypes {
        release {
            signingConfig signingConfigs.release
        }
    }
}
```

#### 2. Build Release APK/Bundle

```bash
# Build App Bundle (recommended for Play Store)
flutter build appbundle --release

# Or build APK
flutter build apk --release --split-per-abi
```

Output locations:
- App Bundle: `build/app/outputs/bundle/release/app-release.aab`
- APK: `build/app/outputs/flutter-apk/app-release.apk`

#### 3. Upload to Google Play Console

1. Go to [Google Play Console](https://play.google.com/console)
2. Create new application
3. Upload app bundle
4. Fill in store listing details
5. Set content rating
6. Set pricing and distribution
7. Submit for review

### iOS Deployment

#### 1. Prepare Release Build

**Update Runner.xcodeproj:**
- Bundle Identifier: `com.appserviciosm.mobile`
- Version: `1.0.0`
- Build: `1`

**Update Info.plist with permissions:**
```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>We need your location to show nearby services</string>
<key>NSCameraUsageDescription</key>
<string>Take photos for your profile or messages</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>Select photos from your library</string>
```

#### 2. Build Archive

```bash
# Open in Xcode
cd packages/mobile
open ios/Runner.xcworkspace

# Or build from command line
flutter build ios --release

# Create archive in Xcode
# Product > Archive
```

#### 3. Upload to App Store Connect

1. Open Xcode Organizer
2. Select archive
3. Click "Distribute App"
4. Follow wizard to upload

#### 4. Submit for Review

1. Go to [App Store Connect](https://appstoreconnect.apple.com)
2. Fill in app information
3. Add screenshots
4. Set pricing and availability
5. Submit for review

## 🔄 CI/CD Setup

### GitHub Actions

Create `.github/workflows/deploy.yml`:

```yaml
name: Deploy

on:
  push:
    branches: [main]

jobs:
  deploy-functions:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: actions/setup-node@v3
        with:
          node-version: 18
      
      - name: Install dependencies
        working-directory: functions
        run: npm ci
      
      - name: Build
        working-directory: functions
        run: npm run build
      
      - name: Deploy to Firebase
        uses: w9jds/firebase-action@master
        with:
          args: deploy --only functions
        env:
          FIREBASE_TOKEN: ${{ secrets.FIREBASE_TOKEN }}
  
  deploy-hosting:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.10.0'
      
      - name: Install dependencies
        working-directory: packages/web
        run: flutter pub get
      
      - name: Build web
        working-directory: packages/web
        run: flutter build web --release
      
      - name: Deploy to Firebase Hosting
        uses: w9jds/firebase-action@master
        with:
          args: deploy --only hosting
        env:
          FIREBASE_TOKEN: ${{ secrets.FIREBASE_TOKEN }}
```

### Set up GitHub Secrets

```bash
# Get Firebase token
firebase login:ci

# Add to GitHub Secrets:
# FIREBASE_TOKEN=<token>
```

## 📊 Monitoring and Analytics

### 1. Enable Firebase Analytics

```dart
// In main.dart
await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(true);
```

### 2. Set up Crashlytics

```dart
// In main.dart
FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;

runZonedGuarded(() async {
  runApp(MyApp());
}, (error, stack) {
  FirebaseCrashlytics.instance.recordError(error, stack);
});
```

### 3. Configure Cloud Functions Monitoring

```typescript
// In functions/src/index.ts
import * as functions from 'firebase-functions';

// Log important events
functions.logger.info('Payment processed', {
  bookingId: bookingId,
  amount: amount,
});
```

### 4. Set up Alerts

In Firebase Console:
- Go to Alerts
- Create alerts for:
  - Function errors > 5 per minute
  - High Firestore read costs
  - Authentication failures

## 🔐 Production Security

### 1. Review Security Rules

```bash
# Test rules locally
firebase emulators:start --only firestore,storage

# Run security rules tests
npm test
```

### 2. Enable App Check

```dart
// In main.dart
await FirebaseAppCheck.instance.activate(
  webRecaptchaSiteKey: 'recaptcha-v3-site-key',
  androidProvider: AndroidProvider.playIntegrity,
  appleProvider: AppleProvider.deviceCheck,
);
```

### 3. Configure CORS for Functions

```typescript
// In functions/src/index.ts
import * as cors from 'cors';

const corsHandler = cors({
  origin: ['https://appserviciosm.com'],
  credentials: true,
});

export const myFunction = functions.https.onRequest((req, res) => {
  corsHandler(req, res, () => {
    // Function logic
  });
});
```

### 4. Set up Rate Limiting

```typescript
import {RateLimiter} from 'firebase-admin';

const limiter = new RateLimiter({
  tokensPerInterval: 10,
  interval: 'minute',
});

export const rateLimitedFunction = functions.https.onCall(async (data, context) => {
  const clientId = context.auth?.uid || context.rawRequest.ip;
  const allowed = await limiter.tryRemoveTokens(clientId, 1);
  
  if (!allowed) {
    throw new functions.https.HttpsError('resource-exhausted', 'Rate limit exceeded');
  }
  
  // Function logic
});
```

## 🎯 Performance Optimization

### 1. Enable Firestore Persistence

```dart
// Enable offline persistence
await FirebaseFirestore.instance.enablePersistence(
  const PersistenceSettings(synchronizeTabs: true),
);
```

### 2. Optimize Images

```bash
# Install image optimization tools
npm install -g imagemin-cli

# Optimize images
cd packages/mobile/assets/images
imagemin *.png --out-dir=optimized
```

### 3. Enable Web Caching

Update `firebase.json`:
```json
{
  "hosting": {
    "headers": [
      {
        "source": "**/*.@(jpg|jpeg|gif|png|webp)",
        "headers": [
          {
            "key": "Cache-Control",
            "value": "max-age=31536000"
          }
        ]
      }
    ]
  }
}
```

## 📈 Scaling Considerations

### Firestore Scaling
- Monitor read/write operations
- Set up budget alerts
- Use pagination for large lists
- Implement caching strategy

### Cloud Functions Scaling
- Set appropriate memory limits
- Configure timeout values
- Use Pub/Sub for long-running tasks
- Monitor cold starts

### Storage Scaling
- Use Cloud CDN
- Implement image resizing
- Set up lifecycle policies

## 🆘 Rollback Procedures

### Rollback Functions

```bash
# List recent deployments
firebase functions:log

# Rollback to previous version
firebase rollback functions

# Or redeploy previous version
git checkout <previous-commit>
firebase deploy --only functions
```

### Rollback Hosting

```bash
# List hosting releases
firebase hosting:releases:list

# Rollback to specific release
firebase hosting:rollback
```

### Rollback Firestore Rules

```bash
# Keep backup of rules
cp firestore.rules firestore.rules.backup

# Restore previous version
git checkout <previous-commit> -- firestore.rules
firebase deploy --only firestore:rules
```

## 📝 Post-Deployment

### 1. Verify Deployment

- [ ] Test all critical flows
- [ ] Check error logs
- [ ] Verify analytics tracking
- [ ] Test push notifications
- [ ] Verify payment processing

### 2. Monitor Metrics

- [ ] Active users
- [ ] Error rates
- [ ] API response times
- [ ] Payment success rate
- [ ] Database performance

### 3. Update Documentation

- [ ] Update version numbers
- [ ] Document new features
- [ ] Update API docs
- [ ] Notify team

## 🎉 Launch Checklist

Final checks before public launch:

- [ ] All environments tested
- [ ] Security audit passed
- [ ] Performance optimized
- [ ] Monitoring configured
- [ ] Support channels ready
- [ ] Marketing materials ready
- [ ] Press release prepared
- [ ] Social media posts scheduled
- [ ] Team trained on support

## 📞 Support

For deployment issues:
- Email: devops@appserviciosm.com
- Slack: #deployments
- On-call: See PagerDuty
