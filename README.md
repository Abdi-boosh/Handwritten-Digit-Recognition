# Handwritten Digit Recognition (HDR)

A full-stack **Handwritten Digit Recognition** system built with a **Flutter** mobile frontend, **Firebase** backend services (Authentication, Cloud Firestore, and App Check), and a **Python / Flask** inference server powered by a **TensorFlow / Keras CNN + Bidirectional LSTM** hybrid model trained on the MNIST dataset.

---

## Table of Contents

- [Architecture Overview](#architecture-overview)
- [Features](#features)
- [Model Architecture](#model-architecture)
- [Project Structure](#project-structure)
- [API Reference](#api-reference)
- [Getting Started](#getting-started)
  - [1. Backend Setup (`digit_backend`)](#1-backend-setup-digit_backend)
  - [2. Flutter App Setup](#2-flutter-app-setup)
- [Configuration Notes](#configuration-notes)
- [Tech Stack](#tech-stack)

---

## Architecture Overview

1. **Flutter Client (`lib/`)**: Users authenticate with Firebase Auth, pick a handwritten digit image from their gallery, enter the ground-truth ("Actual Label"), and send the image to the Flask API for classification. Prediction results and confidence scores are stored in Cloud Firestore and displayed in the Prediction History tab.
2. **Inference Backend (`digit_backend/app.py`)**: A Flask REST API loads the trained `advanced_hybrid_model.keras` model, preprocesses uploaded images to `28×28` normalized grayscale tensors, and returns the predicted digit (`0–9`) along with its confidence score.
3. **Model Training (`digit_backend/Advanced_Hybrid_Mode.py`)**: Trains a hybrid Convolutional Neural Network + Bidirectional LSTM classifier on MNIST and exports `advanced_hybrid_model.keras`.

---

## Features

- **User Authentication**: Email and password sign-up and login via `firebase_auth`, plus Firebase App Check (`AndroidProvider.playIntegrity`).
- **Digit Recognition**:
  - Pick handwritten digit images from the device gallery (`image_picker`).
  - Enter the actual digit label for comparison.
  - Submit image to the Flask `/predict` endpoint and display the predicted digit and confidence percentage.
- **Prediction History (Cloud Firestore)**:
  - Automatically logs `actualLabel`, `predictedLabel`, `accuracy`, and `timestamp` to the Firestore `history` collection.
  - Displays predictions sorted newest-first, color-coded green when `actualLabel == predictedLabel` and red otherwise.
  - Supports deleting individual records or clearing all history via batch delete.
- **Theme Switching**: Light and dark mode toggle managed via GetX (`ThemeController`).
- **Account Screen**: Displays account info dialogs (FAQs, Feedback, Terms of Use, Privacy Policy) and logout navigation.

---

## Model Architecture

Defined in `digit_backend/Advanced_Hybrid_Mode.py` and trained on the MNIST dataset (`60,000` training images split 90/10 into train/validation, `10,000` test images):

| Layer / Block | Configuration |
| :--- | :--- |
| **Input** | `(28, 28, 1)` normalized grayscale (`float32` in `[0, 1]`) |
| **Conv Block 1** | `Conv2D(32, (3,3), padding='same')` → `BatchNormalization` → `ReLU` → `MaxPooling2D(2,2)` → `Dropout(0.25)` |
| **Conv Block 2** | `Conv2D(64, (3,3), padding='same')` → `BatchNormalization` → `ReLU` → `MaxPooling2D(2,2)` → `Dropout(0.25)` |
| **Sequence Reshape** | `Reshape((7, 7 * 64))` → shape `(7, 448)` |
| **Recurrent Layer** | `Bidirectional(LSTM(128, return_sequences=False))` |
| **Dense Head** | `Dense(128, activation='relu')` → `LayerNormalization` → `Dropout(0.3)` |
| **Output** | `Dense(10, activation='softmax')` |

- **Optimizer**: `adam`
- **Loss**: `categorical_crossentropy`
- **Training**: `10` epochs, `batch_size=64`
- **Saved Artifact**: `digit_backend/advanced_hybrid_model.keras` *(Note: `digit_backend/autoencoder_model.keras` is also stored in `digit_backend/`, though `app.py` loads `advanced_hybrid_model.keras`.)*

---

## Project Structure

```text
Original_handwritten_digit_recognition/
├── digit_backend/
│   ├── Advanced_Hybrid_Mode.py     # CNN + BiLSTM MNIST training script
│   ├── advanced_hybrid_model.keras # Pre-trained Keras model loaded by app.py
│   ├── autoencoder_model.keras     # Additional saved Keras model artifact
│   └── app.py                      # Flask server exposing POST /predict
├── lib/
│   ├── main.dart                   # App entry point, Firebase & App Check init, GetX DI
│   ├── firebase_options.dart       # FlutterFire generated Firebase configuration
│   ├── controller/
│   │   ├── auth_controller.dart    # GetX FirebaseAuth controller
│   │   ├── history_controller.dart # GetX Cloud Firestore CRUD for 'history' collection
│   │   └── theme_controller.dart   # GetX light/dark theme controller
│   ├── model/
│   │   └── prediction_model.dart   # PredictionHistoryItem model
│   ├── views/
│   │   ├── splash_screen.dart      # 2-second splash screen -> LoginScreen
│   │   ├── Home_screen.dart        # MainApp bottom navigation (Home, History, Account)
│   │   ├── upload_digit_screen.dart# Image upload, label input, /predict request & result
│   │   ├── history_screen.dart     # Firestore prediction history list & deletion dialogs
│   │   ├── account_screen.dart     # Account settings, info dialogs, and logout
│   │   └── auth/
│   │       ├── login_screen.dart   # Firebase email/password login UI
│   │       └── signup_screen.dart  # Firebase email/password registration UI
│   └── assets/
│       └── user.avif
├── android/                        # Android native config (minSdk 27, google-services.json)
├── ios/                            # iOS native config
├── web/                            # Web target config
├── macos/                          # macOS native config
├── linux/                          # Linux native config
├── windows/                        # Windows native config
├── firebase.json                   # FlutterFire project configuration ('handwritten-app')
└── pubspec.yaml                    # Flutter dependencies (SDK ^3.8.0)
```

---

## API Reference

### `POST /predict`

Classifies a handwritten digit image.

- **URL**: `http://<server-host>:5000/predict`
- **Content-Type**: `multipart/form-data`
- **Form Field**: `file` — image file (converted to grayscale `'L'`, resized to `28×28`, normalized to `[0.0, 1.0]`).

**Success Response (`200 OK`)**:
```json
{
  "prediction": 7,
  "accuracy": 0.9874
}
```

**Error Responses**:
- `400 Bad Request`: `{"error": "No file provided"}` when `file` is missing from the request.
- `500 Internal Server Error`: `{"error": "<exception message>"}` if image loading or inference fails.

---

## Getting Started

### Prerequisites

- **Flutter SDK** (Dart SDK `^3.8.0`)
- **Python 3.10+** (existing `digit_backend/venv` metadata targets Python `3.10.9`)
- **Firebase Project** configured for your target platform (already linked to `handwritten-app` via `firebase_options.dart` and `android/app/google-services.json`)

### 1. Backend Setup (`digit_backend`)

1. Navigate to the backend directory:
   ```bash
   cd digit_backend
   ```

2. Create and activate a virtual environment (or use your Python 3.10 environment):
   ```bash
   python -m venv venv
   # macOS / Linux:
   source venv/bin/activate
   # Windows:
   venv\Scripts\activate
   ```

3. Install required Python packages:
   ```bash
   pip install flask flask-cors numpy pillow tensorflow scikit-learn
   ```

4. *(Optional)* Retrain the hybrid model:
   ```bash
   python Advanced_Hybrid_Mode.py
   ```
   This downloads MNIST, trains for 10 epochs, and outputs `advanced_hybrid_model.keras`.

5. Start the Flask inference server:
   ```bash
   python app.py
   ```
   The server listens on `0.0.0.0:5000` (`debug=True`).

### 2. Flutter App Setup

1. From the repository root, fetch Dart/Flutter dependencies:
   ```bash
   flutter pub get
   ```

2. Update the backend endpoint URL in `lib/views/upload_digit_screen.dart` (line 50) to match your Flask server address:
   ```dart
   final uri = Uri.parse('http://<YOUR_LOCAL_IP>:5000/predict');
   ```
   - Use `http://10.0.2.2:5000/predict` when testing on an Android Emulator.
   - Use your machine's LAN IP (e.g., `http://192.168.x.x:5000/predict`) when testing on a physical device on the same network.

3. Run the Flutter application:
   ```bash
   flutter run
   ```

---

## Configuration Notes

- **Backend URL**: `lib/views/upload_digit_screen.dart` currently points to `http://192.168.199.176:5000/predict`. Update this before running on a different network or emulator.
- **Firebase App Check**: `lib/main.dart` activates `FirebaseAppCheck` with `AndroidProvider.playIntegrity`. When running debug builds on Android emulators or devices without Play Integrity registration, ensure debug tokens or appropriate App Check settings are configured in the Firebase Console if Firestore/Auth requests are rejected.
- **Android SDK**: `android/app/build.gradle.kts` sets `minSdk = 27` and Java/Kotlin compatibility to `11`.
- **UI Placeholders**: Social sign-in icons on `LoginScreen`/`SignupScreen`, `Preferences`/`Security`/`Delete Account` actions on `AccountScreen`, and the hardcoded profile email on `AccountScreen` are currently static UI elements.

---

## Tech Stack

- **Mobile Framework**: Flutter (`^3.8.0`), Material Design, GetX (`get`)
- **Cloud Services**: Firebase Core, Firebase Auth, Cloud Firestore, Firebase App Check
- **Backend API**: Python, Flask, Flask-CORS
- **Machine Learning**: TensorFlow / Keras, NumPy, Pillow, scikit-learn (MNIST dataset)
# Handwritten-Digit-Recognition
