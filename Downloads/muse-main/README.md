# Muse

Muse is a creative community platform built with Flutter.

## About

Muse brings together students, creators, and young people to:
- Share creative content and ideas.
- Discover other creators.
- Connect and collaborate on projects.
- Explore learning and creative opportunities.
- Build a personal creator profile.

## Technologies

- Flutter
- Dart
- Firebase Authentication
- Cloud Firestore
- Firebase Cloud Messaging and Cloud Functions
- Firebase Storage
- Riverpod
- GoRouter

## Features

- User registration and login
- User profiles
- Explore and following
- YouTube Shorts by category
- Stories
- Follow and story notifications
- Messaging
- Settings

## Getting Started

1. Install Flutter.
2. Clone this repository.
3. Install dependencies:

   ```bash
   flutter pub get
   ```

## Push notifications

Follow and story push notifications are sent by the Firebase Cloud Functions in
`functions/`. Firestore access is controlled by `firestore.rules`. Deploy both
with Node.js 20 and the Firebase CLI:

```bash
firebase deploy --only firestore:rules,functions --project <firebase-project-id>
```

Merge any project-specific Firestore rules into `firestore.rules` before
deploying; deployment replaces the project's current rules.

For iOS, enable the Push Notifications capability for the Runner target and
upload an APNs authentication key in the Firebase project settings. Users must
also allow notifications on their device.

## YouTube Shorts

The Shorts tab searches YouTube Data API v3 by category and plays matching
videos with YouTube's embedded player. Enable YouTube Data API v3 in Google
Cloud, create an API key restricted to that API and the app platforms, then run:

```bash
flutter run --dart-define=YOUTUBE_API_KEY=<your-api-key>
```

Do not commit the key. Search results are filtered to videos up to three minutes
that include a `Shorts` marker; YouTube does not provide a dedicated Shorts-only
search filter.