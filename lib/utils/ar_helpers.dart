// utils/ar_helpers.dart
// Helper utilities for AR model URIs and scene management

/// Available 3D model options.
/// These URIs point to publicly hosted GLB files from Google's Poly/model-viewer
/// sample assets — no backend needed.
class ARHelpers {
  ARHelpers._(); // Prevent instantiation

  /// Map of user-friendly model names to their GLB URIs
  static const Map<String, String> _modelUris = {
    'Jewellery': "assets/models/indian_jewellery.glb",
    'laptop': "assets/models/laptop.glb",
    // 'Box': 'https://github.com/KhronosGroup/glTF-Sample-Assets/raw/main/Models/Box/glTF-Binary/Box.glb',
    // 'Avocado': 'https://github.com/KhronosGroup/glTF-Sample-Assets/raw/main/Models/Avocado/glTF-Binary/Avocado.glb',
    // 'Helmet': 'https://github.com/KhronosGroup/glTF-Sample-Assets/raw/main/Models/DamagedHelmet/glTF-Binary/DamagedHelmet.glb',
    // 'Lantern': 'https://github.com/KhronosGroup/glTF-Sample-Assets/raw/main/Models/Lantern/glTF-Binary/Lantern.glb',
  };

  /// Returns the GLB URI for [modelName], falling back to Duck if not found
  static String getModelUri(String modelName) {
    return _modelUris[modelName] ?? _modelUris['Jewellery']!;
  }

  /// Returns all available model names
  static List<String> get availableModels => _modelUris.keys.toList();

  /// Recommended scale for each model so they appear similarly sized in AR
  static Map<String, double> get modelScales => {
    'Jewellery': 5.0,
    'laptop': 5.0,
    'Box': 0.15,
    'Avocado': 0.4,
    'Helmet': 0.12,
    'Lantern': 0.08,
  };

  /// Get appropriate scale for a model
  static double getModelScale(String modelName) {
    return modelScales[modelName] ?? 0.2;
  }
}
