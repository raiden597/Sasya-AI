# 🌿 Sasya AI

AI-powered plant and crop disease detection for Indian farmers. Photograph any diseased leaf and get an instant diagnosis — disease name, severity, treatment steps, and Indian pesticide recommendations.

**[⬇️ Download APK](https://github.com/raiden597/Sasya-AI/releases/latest)**

---

## Features

- **AI diagnosis** — works on any plant or crop, powered by Google Gemini via OpenRouter (choose Accurate or Economy model)
- **Offline disease guide** — browse 59 common diseases across 19 major crops with no internet
- **Spray dose calculator** — how much product to mix for your tank size, including tank mixes and alternatives
- **Crop calendar** — sowing and harvest windows plus seasonal disease alerts for kharif, rabi and year-round crops
- **Mandi prices** — latest Agmarknet market prices by crop and state (data.gov.in)
- **7-day farm weather** — forecast and spraying advice for your area (optional, approximate location)
- **8 languages** — English, Hindi, Marathi, Tamil, Telugu, Bengali, Kannada, Punjabi
- **Scan history** — past analyses saved on your device; pin the important ones
- **Share results** — send diagnosis to other farmers or agronomists
- **Read aloud** — tap the speaker icon to hear the diagnosis read out in your language
- **Low-end device support** — optimised for budget Android phones

---

## Getting Started

### 1. Get a free API key
1. Sign up at [openrouter.ai](https://openrouter.ai) (free)
2. Go to **Keys** → create a new key
3. Free tier gives ~50 analyses per day

### 2. Install the app
Download the APK from the [Releases](https://github.com/raiden597/Sasya-AI/releases) page and install it on your Android phone.

> Enable "Install from unknown sources" in your phone settings if prompted.

### 3. Enter your key
On first launch, paste your OpenRouter key. The app verifies it before saving — your key stays on your device only.

---

## Privacy

- No account required
- Images go directly from your phone to the AI model
- Scan history is stored locally on your device only
- No data is sent to any server we control

---

## Build from Source

```bash
git clone https://github.com/raiden597/Sasya-AI.git
cd Sasya-AI
flutter pub get
flutter run
```

Requirements: Flutter 3.0+, Android SDK

```bash
# Release APK
flutter build apk --release
```

Release builds are signed with the keystore described in `android/key.properties` (not committed). Without that file the release build stops with an error. To make a debug-signed release for local testing only, set `ALLOW_DEBUG_SIGNING=true` first:

```bash
ALLOW_DEBUG_SIGNING=true flutter build apk --release
```

```bash
# Tests
flutter test
```

---

## Disclaimer

AI diagnosis is a guide, not a substitute for expert advice. For serious outbreaks, consult your local Krishi Vigyan Kendra or call the Kisan Helpline: **1800-180-1551** (free).

---

Made for Indian farmers 🇮🇳
