# Tasbih Counter - Privacy Policy

**Last Updated:** December 31, 2026

**Public page:** https://mcanererdem.github.io/zikirmatik/privacy

## Overview

Tasbih Counter ("we", "our", or "us") is committed to protecting your privacy. This Privacy Policy explains how we collect, use, and protect your information when you use our mobile application.

Tasbih Counter does **not** show ads and does **not** use advertising SDKs. The app does **not** request location permission.

## Information We Collect

### 1. Local Data (On Your Device)
- **Counter values and history:** Saved locally on your device using SharedPreferences
- **User preferences:** Language, theme, vibration, sound, notification settings
- **Custom dhikr entries:** Your personal dhikr data (stored locally)

This data is primarily stored on your device and is removed if you uninstall the app or clear app data.

### 2. Cloud Data (Supabase)
To provide optional features like leaderboard and profile sync, we use Supabase as a backend. Through Supabase we may store:
- **Anonymous user ID:** A random, device-based identifier (no email, password, or phone number)
- **Profile data (optional):** Username, display name, avatar URL
- **Statistics:** Total dhikr counts and aggregate statistics for leaderboards
- **Achievements:** Information about unlocked trophies
- **On-device statistical estimates:** Optional aggregate indicators (for example, most productive hour) calculated from local counters

Cloud features are optional. Local counting works without an internet connection.

We do **not** collect or store sensitive personal identifiers (such as name with contact details, email, phone number, or address).

### 3. Data we do not collect
- Advertising identifiers or ad-interaction data
- Precise or approximate location
- Contacts, SMS, or call logs

## How We Use Information

We use collected information to:
1. Provide and improve core app features (counter, goals, notifications, statistics)
2. Sync optional profile and leaderboard data via Supabase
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
Used for optional cloud sync and leaderboard:
- Stores anonymous IDs, basic profile fields, and aggregate dhikr statistics.
- Access is controlled by Row Level Security policies.

Supabase privacy: https://supabase.com/privacy

The app uses the INTERNET permission so these optional cloud features can reach Supabase.

## Your Choices and Rights

You can:
- **Disable cloud features:** Stay offline, or avoid leaderboard/profile sync.
- **Delete local data:** Uninstall the app or clear app data from your device settings.
- **Request deletion of cloud data:** Contact us with the anonymous ID shown in the app if you want cloud records removed, where that ID can be matched.

Because we use anonymous identifiers and do not maintain email/password accounts, traditional "account deletion" requests are limited to local data and any cloud records tied to the anonymous ID.

## Children's Privacy

Tasbih Counter is designed for general audiences and does not target children specifically. We do not knowingly collect personal information from children under 13. If you believe we have collected such information, please contact us so we can delete it.

## Changes to This Policy

We may update this Privacy Policy from time to time. Changes will be posted on the public privacy page and in the repository with an updated date. Your continued use of Tasbih Counter after changes are posted means you accept the updated policy.

## Contact Us

For privacy concerns or questions, please contact:

**Email:** tasbih.counter.zikirmatik@gmail.com  
**GitHub:** https://github.com/mcanererdem/zikirmatik

Terms of Use: https://mcanererdem.github.io/zikirmatik/terms
