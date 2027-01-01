# Tasbih Counter - Privacy Policy

**Last Updated:** January 1, 2027

**Public page:** https://mcanererdem.github.io/zikirmatik/privacy

## Overview

Tasbih Counter ("we", "our", or "us") is committed to protecting your privacy. This Privacy Policy explains how we collect, use, and protect your information when you use our mobile application.

Tasbih Counter does **not** show ads and does **not** use advertising SDKs. The app does **not** request location permission.

## Information We Collect

### 1. Local Data (On Your Device)
- **Counter values and history:** Saved locally on your device using SharedPreferences
- **User preferences:** Language, theme, vibration, sound, notification settings
- **Custom dhikr entries:** Your personal dhikr data (stored locally)
- **Anonymous ID:** Created on this phone and stored on the phone. This ID is not a hardware device ID. It is created even when sharing stays off.
- **Optional local profile:** Nickname, generated display name, and a profile photo saved in the app folder

This data is primarily stored on your device and is removed if you uninstall the app or clear app data. Creating the anonymous ID on the phone does not send it to us.

### 2. Cloud Data (Supabase)
Cloud profile and leaderboard data are sent to Supabase only after you turn sharing on in Settings and confirm. Sharing is off until then. After you turn sharing on, we may store:
- **Anonymous user ID:** The ID created on the phone, used as the cloud profile key (no email, password, or phone number)
- **Profile data:** A generated username and display name
- **Statistics:** Dhikr counts used for leaderboards, and the last dhikr time
- **Achievements:** Information about unlocked trophies
- **Profile photo:** Only if you choose a photo from the gallery while sharing is on. The photo is uploaded and a public URL is stored.

If you never turn sharing on, the app does not send this cloud profile or leaderboard data. Local counting works without an internet connection.

We do **not** collect or store sensitive personal identifiers (such as name with contact details, email, phone number, or address).

### 3. Data we do not collect
- Advertising identifiers or ad-interaction data
- Precise or approximate location
- Contacts, SMS, or call logs

## How We Use Information

We use collected information to:
1. Provide and improve core app features (counter, goals, notifications, statistics)
2. Sync profile and leaderboard data via Supabase only after sharing is turned on
3. Maintain app stability, security, and compliance

We do **not** sell your personal data.

## Data Storage & Security

- **Local storage:** Data stored on your device is protected by your device's security mechanisms (screen lock, OS encryption, etc.).
- **Cloud storage (Supabase):** Data transmitted to Supabase is sent over HTTPS and stored in a managed PostgreSQL database with Row Level Security (RLS) enabled.
- **Backups:** We do not maintain personal backups separate from Supabase's managed infrastructure. If you uninstall the app or clear app data, local data is removed.

## Export/Import Feature

- You can export your dhikr data as a JSON file to your device.
- You can import a previously exported file to restore data.
- These files are stored and managed by you on your own device or cloud drive.
- We do not receive a copy of these files.
- Export files do not include legal branding/rights tags by default; they contain only data needed for restore and user portability.

## Third-Party Services

### Supabase
Used after sharing is turned on, for cloud profile and leaderboard:
- Stores the anonymous ID created on the phone, generated profile names, dhikr counts, trophies, and an uploaded gallery photo when you choose one.
- Access is controlled by Row Level Security policies.

Supabase privacy: https://supabase.com/privacy

The app uses the INTERNET permission so these cloud features can reach Supabase after sharing is turned on, and so the public leaderboard can be viewed.

## Your Choices and Rights

You can:
- **Leave sharing off:** Cloud profile and leaderboard data are not sent until you turn sharing on.
- **Delete local data:** Uninstall the app or clear app data from your device settings.
- **Delete the cloud profile in the app:** Open Profile and use Delete Account.
- **Request deletion by email:** Write to tasbih.counter.zikirmatik@gmail.com if you want cloud records tied to the anonymous ID removed.

Turning sharing off is not full deletion. After sharing is turned off, the cloud profile row, trophies, and an uploaded photo can remain until the cloud profile is deleted in the app or by email.

Because we use anonymous identifiers and do not maintain email/password accounts, deletion covers local data and any cloud records tied to the anonymous ID.

The profile photo is chosen from the gallery. The app does not take a camera photo for the profile picture.

## Children's Privacy

Tasbih Counter is suitable for users of all ages, including children. The app does not show ads, does not request location, and does not require registration with an email or phone number. We do not knowingly collect personal information from children under 13. If you believe we have collected such information, please contact us so we can delete it.

## Changes to This Policy

We may update this Privacy Policy from time to time. Changes will be posted on the public privacy page and in the repository with an updated date. Your continued use of Tasbih Counter after changes are posted means you accept the updated policy.

## Contact Us

For privacy concerns or questions, please contact:

**Email:** tasbih.counter.zikirmatik@gmail.com  
**GitHub:** https://github.com/mcanererdem/zikirmatik

Terms of Use: https://mcanererdem.github.io/zikirmatik/terms
