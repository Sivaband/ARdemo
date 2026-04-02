# 💎 Necklace AR – Flutter Face Detection App

A real-time AR necklace try-on app using **Google ML Kit Face Detection** and Flutter's **camera** plugin.

---

## Features

- 📷 Live camera preview (front & back camera supported)
- 🤖 Real-time face detection via Google ML Kit
- 👁️ Face landmark tracking (eyes, nose, mouth, ears)
- 📍 Neck position estimated from face bounding box
- 💍 Necklace overlay scaled proportionally to face size
- 🔄 Necklace moves in real-time as face moves
- 🎨 Beautiful vector necklace fallback (no asset needed)
- 🔀 Camera flip button

---

## Project Structure

```
lib/
├── main.dart                        # App entry point
├── screens/
│   └── camera_screen.dart           # Main UI: camera + overlay
├── painters/
│   └── face_overlay_painter.dart    # CustomPainter: necklace + landmarks
├── services/
│   └── face_detection_service.dart  # ML Kit face detector wrapper
└── utils/
    └── coordinate_translator.dart   # Image → screen coordinate mapping
```

---

## Setup Instructions

### 1. Flutter SDK
Requires Flutter **3.10+** and Dart **3.0+**.

### 2. Install dependencies
```bash
flutter pub get
```

### 3. Add necklace PNG asset (optional)
Place your necklace image at:
```
assets/images/necklace.png
```
- Use a **PNG with transparent background**
- Recommended size: 800×400 px (landscape)
- The app works without it — a vector gold necklace is drawn as fallback

### 4. Android setup
- `minSdkVersion`: **21** (set in `android/app/build.gradle`)
- Camera & ML Kit permissions are declared in `AndroidManifest.xml`

In `android/app/build.gradle`:
```gradle
android {
    defaultConfig {
        minSdkVersion 21
        targetSdkVersion 34
    }
}
```

### 5. iOS setup
- iOS **12.0+** minimum
- Camera permission string set in `Info.plist`

In `ios/Podfile`:
```ruby
platform :ios, '12.0'
```

### 6. Run
```bash
flutter run
```

---

## How Face → Neck Mapping Works

```
Face bounding box (from ML Kit)
        ┌─────────────────────┐  ← top
        │                     │
        │    face region      │  faceHeight
        │                     │
        └─────────────────────┘  ← bottom (faceRect.bottom)
                  │
                  ▼  + 5% faceHeight (small gap)
        ┌─────────────────────────────┐  ← necklace top
        │   necklace overlay (1.35×)  │  height = 0.55 × necklaceWidth
        └─────────────────────────────┘  ← necklace bottom
```

**Scaling**: `necklaceWidth = faceWidth × 1.35`  
This ensures the necklace always appears proportional, whether the user is close to or far from the camera.

---

## Packages Used

| Package | Purpose |
|---|---|
| `camera` | Live camera stream & preview |
| `google_mlkit_face_detection` | Face bounding box + landmarks |
| `permission_handler` | Runtime camera permissions |

---

## Customization Tips

- **Different necklace designs**: Modify `_drawVectorNecklace()` in `face_overlay_painter.dart`
- **PNG necklace**: Load via `rootBundle` and pass as `necklaceImage` to the painter
- **Adjust neck offset**: Change the `0.05` multiplier in `_drawNecklace()`
- **Necklace scale**: Change `1.35` (width multiplier) and `0.55` (height ratio)
- **Performance**: Switch `FaceDetectorMode.fast` → `FaceDetectorMode.accurate` for better tracking
