# Privacy Policy — Super Simple Accountant

**Effective Date:** December 8, 2026  
**Last Updated:** December 10, 2026  

Super Simple Accountant ("we," "our," or "us") builds tools that make personal expense and income tracking simple. This Privacy Policy explains what information is collected, how it is processed, and the choices you have when using the Super Simple Accountant mobile application ("App") and related services ("Service").

If you have any questions about this Privacy Policy, contact us at **contact@apricuslabs.dev**.

---

## 1. Information We Collect & Process

### a. Financial Entries & App Preferences (Stored Locally First)
When you create an expense or income entry manually or confirm a parsed entry, the following data is stored locally on your device in an on-device database (SQLite) and local preferences:
- Transaction amount, currency preference, type (income or expense), description, category, and date/time.
- App settings such as your selected currency and appearance theme (Light, Dark, or System).

You can use manual expense tracking offline without creating an account or signing in with an email address.

### b. Voice Recordings
When you choose to add an entry using your microphone:
- Microphone audio is recorded on your device only while you actively hold/run a recording session (requires your explicit device Microphone permission).
- Once you stop recording, the temporary audio file is sent over an encrypted HTTPS connection to our Firebase Cloud Functions backend and forwarded to Google's Gemini API solely to transcribe your speech and extract transaction fields (amount, description, category, and date).
- Temporary audio files are deleted from your device immediately after parsing, and we do not permanently store your voice recordings on our servers.

### c. Receipt Photos
When you choose to scan a receipt:
- The image you capture or select from your photo library (requires Camera / Photo Library permission) is compressed and sent over HTTPS to Firebase Cloud Functions and Google's Gemini API solely to extract merchant, date, line items, currency, category, and total amount.
- Receipt images are stored locally on your device. If Cloud Sync / Super Simple Plus is active, receipt images may also be uploaded to Firebase Cloud Storage under your account folder so your records remain backed up.

### d. Account & Cloud Sync Data
To manage usage quotas and support optional multi-device backup:
- The App assigns an anonymous authentication identifier via **Firebase Authentication**.
- If you choose to sign in with **Google Sign-In** or **Sign in with Apple** in Settings, we receive your authentication user ID and basic account identifier provided by Google or Apple so we can sync your entries and receipts to **Cloud Firestore** and **Firebase Cloud Storage**.

### e. Subscription & Purchase Information
Subscriptions (**Super Simple Plus**) are billed through the Apple App Store or Google Play Store. We use **RevenueCat** to validate entitlements and sync subscription status across devices.
- RevenueCat receives your app user ID and purchase receipt/token metadata from Apple or Google.
- We do **not** collect or have access to your credit card numbers or billing payment methods.

### f. Diagnostics, Security & Usage Analytics
To keep the App reliable and prevent abuse:
- **Firebase App Check** (Apple App Attest / DeviceCheck and Google Play Integrity) verifies that backend requests come from genuine instances of the App.
- **Firebase Crashlytics** collects crash logs, stack traces, and basic device/OS metadata when errors occur.
- **Firebase Analytics** and **Mixpanel** collect aggregated, non-sensitive app interaction events (such as screen views, feature taps, feature usage counts like exported/saved entry counts, and selected currency/theme settings), a pseudonymous distinct identifier, and device/platform metadata in production builds to help us improve the App. Financial amounts, entry descriptions, voice audio, and receipt images are never sent to analytics.

---

## 2. How We Use Your Information

We use your information strictly to:
1. Record, categorize, summarize, and export (PDF/CSV) your personal financial entries.
2. Transcribe your voice entries and extract structured details from receipt photos when requested.
3. Provide optional cloud backup and cross-device sync.
4. Manage free usage limits and verify **Super Simple Plus** subscriptions.
5. Diagnose crashes, prevent automated abuse, and improve App reliability.

**We do not sell your personal information, and we do not display third-party behavioral advertising or share your financial entries with advertisers.**

---

## 3. Third-Party Service Providers

We rely on the following trusted infrastructure providers to operate the Service:
- **Google Firebase** (Authentication, Cloud Firestore, Cloud Storage, Cloud Functions, Crashlytics, Analytics, App Check) — hosting, sync, diagnostics, and security.
- **Mixpanel** — privacy-safe product usage analytics (interaction events and device/app metadata without financial entry contents).
- **Google Gemini API** — transient processing of voice recordings and receipt images when you trigger voice or receipt capture.
- **RevenueCat** — subscription and entitlement verification.
- **Apple App Store / Google Play** — payment processing and sign-in authentication.

---

## 4. Data Retention & Deletion

- **Local Data:** Entries stored locally stay on your device until you delete individual entries in the App, clear App data, or uninstall the App.
- **Permissions:** You can revoke Microphone, Camera, or Photo Library access anytime in your device settings.
- **Account & Cloud Data Deletion:** You may delete entries individually in the App or request deletion of your synced Cloud Firestore entries, Cloud Storage receipt images, usage records, analytics profile data (including Mixpanel / Firebase identifiers), and authentication account by emailing **contact@apricuslabs.dev**. We will process verified deletion requests promptly (and within 30 days).

---

## 5. Children's Privacy

Super Simple Accountant is not intended for children under the age of 13 (or the equivalent minimum age in your jurisdiction), and we do not knowingly collect personal information from children. If you believe a child has provided personal data to us, please email **contact@apricuslabs.dev** so we can delete it.

---

## 6. International Transfers & Legal Rights

Because we use cloud infrastructure (Firebase / Google Cloud and Mixpanel in the United States), your information may be processed in regions outside your country of residence with appropriate safeguards. Depending on your location (including the EEA, UK, and California), you may have rights to access, correct, export, or delete your personal data by contacting **contact@apricuslabs.dev**.

---

## 7. Changes to This Policy

We may update this Privacy Policy from time to time. When we do, we will revise the "Last Updated" date at the top of this page. Continued use of the App after changes take effect indicates acceptance of the updated Privacy Policy.

---

## 8. Contact Us

For privacy questions, data export requests, or account deletion requests, email us at:  
**contact@apricuslabs.dev**
