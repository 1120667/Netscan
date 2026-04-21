# 📶 NetScan - Network Diagnostics & Speed Test

NetScan is a premium, high-performance Flutter application designed to provide accurate network diagnostics with a stunning, modern user interface. Monitor your internet speed, latency, and Wi-Fi health with precision.

![NetScan Banner](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Status](https://img.shields.io/badge/Status-Development-orange?style=for-the-badge)

## ✨ Features

- **🚀 Real-time Speed Test**: Accurate download and upload measurements using advanced testing engines.
- **⏱️ Latency & Jitter**: Monitor your connection stability with precise ping and jitter calculations.
- **📡 Wi-Fi Insights**: View SSID, signal strength, and connection details in real-time.
- **📊 Interactive Gauges**: Beautiful visual feedback using high-performance Syncfusion gauges.
- **📜 Result History**: Keep track of your past tests with local persistence.
- **💎 Premium Design**: Clean, glassmorphic UI elements and smooth animations built for a superior user experience.

## 🛠️ Tech Stack

- **Framework**: [Flutter](https://flutter.dev)
- **State Management**: [Provider](https://pub.dev/packages/provider)
- **UI Components**:
  - [Syncfusion Flutter Gauges](https://pub.dev/packages/syncfusion_flutter_gauges)
  - [Google Fonts (Outfit)](https://pub.dev/packages/google_fonts)
- **Connectivity Services**:
  - `connectivity_plus`
  - `network_info_plus`
  - `flutter_speed_test_plus`
- **Persistence**: `shared_preferences`

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (v3.11.4 or higher)
- Android Studio / VS Code
- A physical device or emulator (Physical device recommended for accurate Wi-Fi signal testing)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/speed_test_mvp.git
   cd speed_test_mvp
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the application**
   ```bash
   flutter run
   ```

## 📂 Project Structure

```text
lib/
├── screens/       # Main app pages (Home, History, etc.)
├── widgets/       # Reusable UI components (Gauges, Banners)
├── services/      # Business logic (Speed test, Ping, Wi-Fi scanning)
├── providers/     # State management logic
└── theme/         # Global app styling and colors
```

## 🤝 Contributing

Contributions are welcome! If you'd like to improve NetScan, feel free to fork the repository and submit a pull request.

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

---
*Built with ❤️ using Flutter*
