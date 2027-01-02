# Tasbih Counter - Privacy Policy

**Last Updated:** January 2, 2027

**Public page:** https://mcanererdem.github.io/zikirmatik/privacy

This repository copy is the source text for that page. It is not published automatically.

## Overview

Tasbih Counter ("we", "our", or "us") is committed to protecting your privacy. This Privacy Policy explains how we collect, use, and protect your information when you use our mobile application.

Tasbih Counter does **not** show ads and does **not** use advertising SDKs. The app does **not** request location permission.

## Information We Collect

### 1. Local Data (On Your Device)
- **Counter values and history:** Saved locally on your device using SharedPreferences
- **User preferences:** Language, theme, vibration, sound, notification settings
- **Custom dhikr entries:** Your personal dhikr data (stored locally)
- **Anonymous ID:** Created on this phone. It is kept in secure storage. A plaintext SharedPreferences copy is written only if secure storage fails. This ID is not a hardware device ID. It is created even when sharing stays off.
- **Optional local profile:** Nickname, generated display name, and a profile photo saved in the app folder. Those profile fields also use secure storage, with the same plaintext fallback only after a secure-storage failure.
- **Home-screen widget store:** Widget counts are kept in the widget plugin’s local store on the phone

This data is stored on your device. Uninstalling the app or clearing app data removes the local copies. Creating the anonymous ID on the phone does not send it to us.

### 2. Cloud Data (Supabase)
Cloud profile and leaderboard data are sent to Supabase only after you turn sharing on in Settings and confirm. Sharing is off until then. After you turn sharing on, we may store:
- **Anonymous user ID:** The ID created on the phone, used as the cloud profile key (no email, password, or phone number)
- **Profile data:** A generated username and display name
- **Statistics:** Dhikr counts used for leaderboards, and the last dhikr time
- **Achievements:** Information about unlocked trophies
- **Profile photo:** Only if you choose a photo from the gallery while sharing is on. The photo is uploaded and a public URL is stored.

If you never turn sharing on, the app does not send this cloud profile or leaderboard data. Opening the public leaderboard still contacts Supabase to download other people’s shared rows. That request does not upload your counts. Local counting works without an internet connection.

If this install never created a cloud profile, turning sharing off does not send the anonymous ID.

We do **not** collect or store sensitive personal identifiers (such as name with contact details, email, phone number, or address).

### 3. Data we do not collect
- Advertising identifiers or ad-interaction data
- Precise or approximate location
- Contacts, SMS, or call logs

## How We Use Information

We use collected information to:
1. Provide and improve core app features (counter, goals, notifications, statistics)
2. Sync profile and leaderboard data via Supabase only after sharing is turned on
3. Load the public leaderboard when you open it
4. Maintain app stability, security, and compliance

We do **not** sell your personal data.

## Data Storage & Security

- **Local storage:** Counts and settings use SharedPreferences. The anonymous ID and optional profile fields use secure storage. If secure storage fails, those identity fields are also kept in a plaintext SharedPreferences fallback on the phone.
- **Cloud storage (Supabase):** Data transmitted to Supabase is sent over HTTPS and stored in a managed PostgreSQL database with Row Level Security (RLS) enabled. The current client writes with the public anonymous key and has no signed-in user, so live write policies are not locked to a verified owner yet.
- **Android backup:** Backup stays available, but the app excludes SharedPreferences, secure-storage files and fallbacks, the widget store, and local files such as the saved profile photo from cloud backup and device-to-device transfer. Restoring a phone backup will not bring those local copies back.
- **Our backups:** We do not maintain personal backups separate from Supabase's managed infrastructure. If you uninstall the app or clear app data, local data is removed from the phone.

## Export/Import Feature

- You can export your dhikr data as a JSON file to your device.
- The export includes the anonymous ID, counts, trophies, settings, export date, app version, and a checksum.
- Export files are not encrypted.
- You can import a previously exported file to restore data.
- These files are stored and managed by you on your own device or cloud drive.
- We do not receive a copy of these files.
- Export files do not include legal branding/rights tags by default; they contain the data needed for restore and user portability.

## Third-Party Services

### Supabase
Used after sharing is turned on, for cloud profile and leaderboard. Opening the public leaderboard also contacts Supabase to read shared rows:
- Stores the anonymous ID created on the phone, generated profile names, dhikr counts, trophies, and an uploaded gallery photo when you choose one.
- Access is controlled by Row Level Security policies. Those policies currently allow the anonymous client to write because the app has no signed-in account.

Supabase privacy: https://supabase.com/privacy

The app uses the INTERNET permission so these cloud features can reach Supabase after sharing is turned on, and so the public leaderboard can be viewed.

## Your Choices and Rights

You can:
- **Leave sharing off:** Cloud profile and leaderboard data are not sent until you turn sharing on. Viewing the public board still downloads other people’s shared rows.
- **Delete local data:** Uninstall the app or clear app data from your device settings.
- **Delete the cloud profile in the app:** Open Profile and use Delete Account. The app asks the cloud to delete the profile row and tries to delete the uploaded photo object. If the cloud delete fails, the app tells you and keeps local data so you can retry. It does not treat the cloud row as gone.
- **Request deletion by email:** Write to tasbih.counter.zikirmatik@gmail.com if you want cloud records tied to the anonymous ID removed.

Turning sharing off is not full deletion. After sharing is turned off, the cloud profile row, trophies, and an uploaded photo can remain until the cloud profile is deleted in the app or by email. If storage rules still refuse the photo delete, the public photo file can remain until it is removed on the server.

Because we use anonymous identifiers and do not maintain email/password accounts, deletion covers local data and any cloud records tied to the anonymous ID.

The profile photo is chosen from the gallery. The app does not take a camera photo for the profile picture. Loaded cloud photos are accepted only from this project’s HTTPS avatars storage.

## Children's Privacy

Tasbih Counter is suitable for users of all ages, including children. The app does not show ads, does not request location, and does not require registration with an email or phone number. We do not knowingly collect personal information from children under 13. If you believe we have collected such information, please contact us so we can delete it.

## Changes to This Policy

We may update this Privacy Policy from time to time. Changes will be posted on the public privacy page and in the repository with an updated date. Your continued use of Tasbih Counter after changes are posted means you accept the updated policy.

## Permissions

The installed Android app can use:
- **INTERNET** and **ACCESS_NETWORK_STATE:** cloud sharing and viewing the public leaderboard
- **VIBRATE:** counting feedback
- **POST_NOTIFICATIONS**, **RECEIVE_BOOT_COMPLETED**, **SCHEDULE_EXACT_ALARM**, and **WAKE_LOCK:** optional reminders
- **WRITE_EXTERNAL_STORAGE** on Android 9 and older only, for saving files the user exports
- **FOREGROUND_SERVICE:** used by a dependency for scheduled reminder work

The app does not request camera, gallery, location, or advertising-ID permission. The profile photo uses the system photo picker.

## Contact Us

For privacy concerns or questions, please contact:

**Email:** tasbih.counter.zikirmatik@gmail.com  
**GitHub:** https://github.com/mcanererdem/zikirmatik

Terms of Use: https://mcanererdem.github.io/zikirmatik/terms
