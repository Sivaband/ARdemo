# AR Demo — Flutter Augmented Reality App

A fully functional Flutter AR application using **ar_flutter_plugin** that lets users detect real-world surfaces and place interactive 3D objects on them.

---

## Features

| Feature | Description |
|---|---|
| 📷 **Camera AR View** | Full-screen live camera feed with AR rendering |
| 🔍 **Plane Detection** | Detects horizontal & vertical flat surfaces |
| 👆 **Tap to Place** | Tap detected planes to place 3D GLB models |
| 🎯 **5 Model Choices** | Duck, Box, Avocado, Helmet, Lantern |
| ↩️ **Undo** | Remove the last placed object |
| 🗑️ **Reset Scene** | Clear all objects at once |
| 🔒 **Permission Handling** | Graceful camera permission request on splash |
| 📱 **Clean UI** | AppBar, status banner, model picker, action buttons |

---

## Project Structure

```
ar_demo/
├── lib/
│   ├── main.dart                   # App entry point, theme, routing
│   ├── screens/
│   │   ├── splash_screen.dart      # Permission request + loading
│   │   └── ar_screen.dart          # Core AR view + tap-to-place logic
│   ├── widgets/
│   │   ├── ar_status_banner.dart   # Animated top status message
│   │   └── ar_control_panel.dart   # Bottom model picker + action buttons
│   └── utils/
│       └── ar_helpers.dart         # Model URIs, scales, utility methods
├── assets/
│   └── models/                     # (Optional) local .glb model files
├── android/
│   ├── app/
│   │   ├── build.gradle            # ARCore dependency, minSdk 24
│   │   └── src/main/
│   │       └── AndroidManifest.xml # Camera + internet permissions, ARCore meta-data
│   ├── build.gradle
│   ├── gradle.properties
│   └── settings.gradle
├── ios/
│   ├── Runner/
│   │   └── Info.plist              # NSCameraUsageDescription, ARKit requirement
│   └── Podfile                     # iOS 13+ for ARKit
├── pubspec.yaml
└── analysis_options.yaml
```

---

## Requirements

### Flutter
- Flutter **3.10+** (stable)
- Dart **3.0+**

### Android
| Requirement | Value |
|---|---|
| Minimum SDK | **24** (Android 7.0) — required by ARCore |
| Target SDK | 34 |
| ARCore | Auto-installed from Play Store on first run |

### iOS
| Requirement | Value |
|---|---|
| Minimum iOS | **13.0** — required by ARKit |
| Device | ARKit-capable device (iPhone 6s or later) |
| Simulator | ❌ Does **not** work — requires physical device |

---

## Getting Started

### 1. Clone & Install

```bash
git clone <repo-url>
cd ar_demo
flutter pub get
```

### 2. iOS Setup (Mac only)

```bash
cd ios
pod install
cd ..
```

### 3. Run on Device

> ⚠️ **AR does not work on simulators/emulators.** Connect a physical device.

```bash
# Android
flutter run

# iOS (requires Xcode + Apple Developer account)
flutter run
```

---

## How It Works

### AR Session Initialization
1. `ARView` widget starts the AR session via `ar_flutter_plugin`
2. `PlaneDetectionConfig.horizontalAndVertical` activates plane scanning
3. Detected planes are shown as semi-transparent meshes

### Tap to Place Flow
```
User Tap
  └─► ARHitTest against detected planes
        └─► ARPlaneAnchor created at world position
              └─► ARNode (GLB model) attached to anchor
                    └─► Object appears in real world
```

### Model Loading
Models load from GitHub raw content URLs (GLB format, KhronosGroup samples). To use local models:
1. Add `.glb` to `assets/models/`
2. Reference in `pubspec.yaml` assets
3. Use `NodeType.localGLTF2` in `ARNode`

---

## Extending the App

### Add a new 3D model
In `lib/utils/ar_helpers.dart`, add to `_modelUris`:
```dart
'MyModel': 'https://your-url/model.glb',
```
And to `modelScales`:
```dart
'MyModel': 0.15,
```

### Change object color / material
GLB models include their own materials. To tint, modify the node's transform or use a custom shader.

### Add animation
The `ar_flutter_plugin` supports basic node transform updates. For animated GLB files (with embedded animations), load a GLB that contains animation tracks — the plugin will play them automatically.

---

## Troubleshooting

| Issue | Solution |
|---|---|
| "ARCore not installed" | Open Play Store → search ARCore → install |
| Black camera screen | Check camera permission in device Settings |
| Planes not detected | Move camera slowly over a well-lit flat surface |
| Model not loading | Check internet connection; models load from URLs |
| Build fails on Android | Ensure `minSdkVersion` is `24` in `app/build.gradle` |
| iOS build fails | Run `pod install` in the `ios/` directory |

---

## Dependencies

| Package | Version | Purpose |
|---|---|---|
| `ar_flutter_plugin` | ^0.7.3 | ARCore / ARKit integration |
| `permission_handler` | ^11.3.0 | Camera permission request |
| `vector_math` | ^2.1.4 | 3D vector/matrix math |

---

## License

MIT License — see LICENSE for details.
3D models © KhronosGroup under Creative Commons license.
