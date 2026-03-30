# assets/models/

This directory is reserved for local GLB 3D model files.

## Current Setup
The app currently loads models from remote URLs (GitHub raw content) — no local files needed for the demo.
Models used:
- Duck.glb        — KhronosGroup glTF sample duck
- Avocado.glb     — KhronosGroup glTF sample avocado
- Box.glb         — KhronosGroup glTF sample box
- DamagedHelmet.glb — KhronosGroup glTF sample damaged helmet
- Lantern.glb     — KhronosGroup glTF sample lantern

## Adding a Local Model
1. Place your `.glb` file in this directory (e.g., `my_model.glb`)
2. Ensure it is listed under `flutter → assets` in `pubspec.yaml`
3. In `ar_helpers.dart`, add an entry pointing to `'assets/models/my_model.glb'`
4. In `ar_screen.dart`, change `NodeType.webGLB` to `NodeType.localGLTF2`

## Free GLB Sources
- https://github.com/KhronosGroup/glTF-Sample-Assets
- https://sketchfab.com (free models under CC license)
- https://poly.pizza (free low-poly models)
