### Prompt Inspector 

A Flutter mobile app that scans uploaded images for potential **prompt injection attacks** by extracting text (OCR) and analyzing patterns.  
The app highlights suspicious inputs with risk scores (Low, Medium, High) to demonstrate defensive security practices in AI systems.



 Features
- Upload multiple images from gallery
- OCR text extraction (via `OcrService`)
- Heuristic prompt injection detection with scoring
- Color-coded risk visualization (Green, Orange, Red)
- Detailed results view (verdict, score, reasons, extracted text)



Tech Stack
- **Framework:** Flutter (Dart)
- **OCR:** Custom service (`OcrService`) with image preprocessing
- **Detection:** Rule-based injection detector (`InjectionDetector`)
- **UI:** Material 3, responsive layout, Flutter widgets



 Getting Started

Prerequisites
- Flutter SDK installed → [Install guide](https://docs.flutter.dev/get-started/install)
- Android Studio / Xcode / VS Code setup for Flutter
- Device or emulator available

### Installation
Clone the repository and fetch dependencies:
```bash
git clone https://github.com/khalefkhan/prompt_inspector.git
cd prompt_inspector
flutter pub get
