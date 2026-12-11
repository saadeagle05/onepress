# Turning on "Continue with Google"

The code is done. Google sign-in needs these settings in Firebase before it
works. Until then, the button shows "Google sign-in isn't available right
now" and email sign-in keeps working.

## 1. Turn Google on (all platforms; this alone makes the web app work)

1. Open https://console.firebase.google.com/project/onepress-1e688/authentication/providers
   (signed in as the OnePress Google account).
2. Click **Add new provider** → **Google** → switch **Enable** on.
3. Pick a **support email**, then **Save**.

Web: works straight away on `localhost`. For a real web address, add it under
**Authentication → Settings → Authorised domains**.

## 2. Android (when building the Android app)

Android needs the fingerprint of the key the app is signed with.

1. Build the Android app once (this creates the debug key), then in the
   project folder run:
   ```sh
   cd android && ./gradlew signingReport
   ```
   Copy the **SHA1** line of the `debug` variant.
2. Firebase console → ⚙ **Project settings** → your Android app
   (`com.onepress.onepress`) → **Add fingerprint** → paste → Save.
   Do the same later for the release / Play Store signing key.
3. Refresh the config file:
   ```sh
   flutterfire configure --project=onepress-1e688
   ```

## 3. iOS (when building the iPhone app)

1. After step 1, refresh the config files:
   ```sh
   flutterfire configure --project=onepress-1e688
   ```
   `ios/Runner/GoogleService-Info.plist` now has `CLIENT_ID` and
   `REVERSED_CLIENT_ID`, and `lib/firebase_options.dart` has `iosClientId`
   (the app reads it from there).
2. Add the `REVERSED_CLIENT_ID` value as a URL scheme in
   `ios/Runner/Info.plist`:
   ```xml
   <key>CFBundleURLTypes</key>
   <array>
     <dict>
       <key>CFBundleTypeRole</key>
       <string>Editor</string>
       <key>CFBundleURLSchemes</key>
       <array>
         <string>com.googleusercontent.apps.PASTE-THE-REST-HERE</string>
       </array>
     </dict>
   </array>
   ```

App Store note: Apple requires apps with Google sign-in to also offer
**Sign in with Apple**. Add it before submitting to the App Store.

## What happens on sign-in

- The OnePress account uses the Google name and email.
- On first sign-in, `users/{uid}` is created with `displayName`, `email` and
  `createdAt` (lib/data/account_sync.dart), and anything saved as a guest
  moves into the account.
- If someone made an email/password account and later uses Google with the
  same Gmail address, they get the same account (Firebase's default "one
  account per email" setting). If they never confirmed that email, Firebase
  trusts Google instead and the old password stops working.
