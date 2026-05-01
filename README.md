# Tele-Care 🏥
**Integrated Telemedicine Platform for Seamless Patient-Doctor Consultation**

Tele-Care is a modern, cross-platform mobile application designed to bridge the gap between patients and healthcare providers. It offers a comprehensive suite of features including real-time video consultations, electronic prescriptions, and secure health record management.

---

## 🌟 Key Features

### 👤 Patient Experience
*   **Smart Search:** Find doctors by specialty, name, or location with advanced filtering.
*   **Seamless Booking:** 3-step booking process with real-time availability checks.
*   **Real-time Chat:** Direct messaging between patients and doctors for quick inquiries and follow-ups.
*   **Video Consultations:** High-quality video calls powered by Jitsi (ffmuc) with lobby bypass for instant connection.
*   **Medical History (EMR):** A comprehensive electronic medical record (EMR) system to track visits, diagnoses, and vitals.
*   **Digital Prescriptions:** Access medical reports and prescriptions directly from the app after every visit.
*   **Health Records:** Secure storage for your medical history and biometric data.
*   **Multi-language Support:** Fully localized in **Arabic** and **English** with RTL support.

### 👨‍⚕️ Doctor Dashboard
*   **Professional Onboarding:** Secure registration with professional verification codes.
*   **Schedule Management:** Flexible control over working hours and daily availability.
*   **Patient Interaction:** Engage with patients through real-time chat and video consultations.
*   **Appointment Management:** Easily accept, reject, or complete patient requests.
*   **Virtual Clinic:** Manage video consultations directly from the dashboard.
*   **E-Prescription System:** Write and send digital prescriptions to patients immediately after consultation.
*   **Analytics:** Track patient activity and weekly performance metrics.

---

## 🚀 Technology Stack

| Category | Technology |
| :--- | :--- |
| **Core Framework** | [Flutter](https://flutter.dev/) (v3.x) |
| **Language** | [Dart](https://dart.dev/) |
| **Backend** | [Firebase](https://firebase.google.com/) (Firestore, Auth, Storage) |
| **State Management** | [Flutter BLoC / Cubit](https://pub.dev/packages/flutter_bloc) |
| **Video Infrastructure** | [Jitsi Meet](https://meet.ffmuc.net/) via WebView |
| **Localization** | [Easy Localization](https://pub.dev/packages/easy_localization) |
| **UI Components** | Iconsax, Google Fonts, Custom Premium Design |

---

## 🏗️ Architecture

The project follows the **Clean Architecture** and **MVVM (Model-View-ViewModel)** patterns to ensure scalability, maintainability, and testability.

*   **Core:** Shared utilities, themes, navigation, and global cubits.
*   **Features:** Modularized by functionality (Auth, Patient, Doctor, Appointment, Chat).
*   **Data:** Repositories, Data Sources, and Models.
*   **Presentation:** Screens, Widgets, and Cubits for UI logic.

---

## 🛠️ Getting Started

### Prerequisites
*   Flutter SDK installed
*   Dart SDK installed
*   Firebase project setup

### Installation
1.  **Clone the repository:**
    ```bash
    git clone https://github.com/manar42/Tele-Care.git
    ```
2.  **Install dependencies:**
    ```bash
    flutter pub get
    ```
3.  **Setup Firebase:**
    *   Add your `google-services.json` (Android) and `GoogleService-Info.plist` (iOS).
    *   Initialize Firebase using FlutterFire CLI.
4.  **Run the app:**
    ```bash
    flutter run
    ```

---

## 🔒 Security

*   **Firestore Rules:** Strict security rules to ensure patients and doctors only access their own data.
*   **Authentication:** Secure email/password authentication via Firebase Auth.
*   **Data Privacy:** All medical records and prescriptions are encrypted and accessible only to authorized users.

---

## 🤝 Team & Credits

This project was developed as a **Graduation Project**.

*   **Lead Developer:** Manar
*   **UI/UX Design:** Manar
*   **Special Thanks:** Google DeepMind (Antigravity AI) for assistance in professionalizing the UI and code logic.

---

## 📜 License

This project is licensed under the MIT License - see the LICENSE file for details.
