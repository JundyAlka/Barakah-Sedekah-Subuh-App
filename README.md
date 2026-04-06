# 🕌 Barakah Fajar - Daily Sedekah Subuh Tracker

[![Flutter](https://img.shields.io/badge/Flutter-v3.0+-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Firebase](https://img.shields.io/badge/Firebase-Auth%20%7C%20Firestore%20%7C%20Storage-FFCA28?logo=firebase&logoColor=black)](https://firebase.google.com)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](https://opensource.org/licenses/MIT)

> **"Sedekah yang paling utama adalah sedekah pada waktu Subuh."** 
> *Barakah Fajar membantu Anda membangun kebiasaan mulia ini setiap hari dengan antarmuka premium dan fitur kolaboratif.*

---

## ✨ Features

### 🌖 Dynamic Experience
- **Premium UI/UX**: Designed with a focus on aesthetics—glassmorphism, vibrant gradients, and smooth micro-animations.
- **Theme Awareness**: Intelligent Light and Dark modes that adapt to your environment, switching from refreshing "Sunrise" whites to deep, focused "Dawn" greens.

### 🕌 Core Tracking
- **Easy Logging**: Record your daily Subuh charity with just a few taps.
- **Mission System**: Set personal goals (e.g., "7 Days Consistency") and earn rewards.
- **Visual Analytics**: Track your progress with elegant charts and consistency heatmaps.

### 👥 Collaborative Circles
- **Charity Groups**: Join or create 'Circles' with family and friends.
- **Leaderboards**: Friendly motivation through collective giving statistics.
- **Private & Secure**: Shared goals without exposing sensitive personal data.

### 🔔 Smart Reminders
- **Precise Timing**: Never miss the Subuh window with intelligent, battery-efficient notifications.
- **Daily Inspiration**: Receive spiritually uplifting quotes to start your day.

---

## 🏗️ Architecture

```mermaid
graph TD
    A[UI / Presentation] --> B[Riverpod Controllers]
    B --> C[Domain Entities]
    B --> D[Data Repositories]
    D --> E[(Firebase Auth)]
    D --> F[(Cloud Firestore)]
    D --> G[(Firebase Storage)]
    H[Services] --> I[Local Notifications]
    H --> J[Shared Preferences]
```

---

## 🛠️ Getting Started

### 1. Prerequisites
- Flutter SDK (v3.0 or higher)
- Firebase Account

### 2. Configuration
The project uses `flutter_dotenv` to keep API keys secure. 
1. Copy `.env.example` to `.env`:
   ```bash
   cp .env.example .env
   ```
2. Fill in your Firebase configuration keys in the `.env` file. **Never commit your `.env` file to version control.**

### 3. Installation
```bash
# Clone the repository
git clone https://github.com/JundyAlka/Barakah-Sedekah-Subuh-App.git

# Install dependencies
flutter pub get

# Run the app
flutter run
```

---

## 📸 Screenshots

| Dashboard | Mission | History | Profiles |
| :---: | :---: | :---: | :---: |
| ![Dashboard](https://via.placeholder.com/200x400?text=Dashboard) | ![Mission](https://via.placeholder.com/200x400?text=Mission) | ![History](https://via.placeholder.com/200x400?text=History) | ![Profile](https://via.placeholder.com/200x400?text=Profile) |

---

## 🔒 Security
This application implements:
- **Firebase App Check**: Multi-layered protection against unauthorized access.
- **Local Env Management**: Critical API keys are stored in excluded env files.
- **Flutter Secure Storage**: Encrypted storage for sensitive session tokens.

---

## 🤝 Contributing
Contributions are welcome! If you have suggestions for improvement, please open an issue or submit a pull request.

---

## 📜 License
This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

Developed with ❤️ by [JundyAlka](https://github.com/JundyAlka)
