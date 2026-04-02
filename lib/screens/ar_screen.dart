// screens/ar_screen.dart
// Main AR screen: integrates ar_flutter_plugin for plane detection and 3D object placement

import 'package:flutter/material.dart';
import 'package:ar_flutter_plugin_2/ar_flutter_plugin.dart';
import 'package:ar_flutter_plugin_2/datatypes/config_planedetection.dart';
import 'package:ar_flutter_plugin_2/datatypes/node_types.dart';
import 'package:ar_flutter_plugin_2/datatypes/hittest_result_types.dart';
import 'package:ar_flutter_plugin_2/managers/ar_anchor_manager.dart';
import 'package:ar_flutter_plugin_2/managers/ar_location_manager.dart';
import 'package:ar_flutter_plugin_2/managers/ar_object_manager.dart';
import 'package:ar_flutter_plugin_2/managers/ar_session_manager.dart';
import 'package:ar_flutter_plugin_2/models/ar_anchor.dart';
import 'package:ar_flutter_plugin_2/models/ar_hittest_result.dart';
import 'package:ar_flutter_plugin_2/models/ar_node.dart';
import 'package:vector_math/vector_math_64.dart' as vector;
import '../utils/ar_helpers.dart';
import '../widgets/ar_control_panel.dart';
import '../widgets/ar_status_banner.dart';

class ARScreen extends StatefulWidget {
  const ARScreen({super.key});

  @override
  State<ARScreen> createState() => _ARScreenState();
}

class _ARScreenState extends State<ARScreen> {
  // ─── AR Managers (provided by ar_flutter_plugin) ───────────────────────────
  ARSessionManager? _arSessionManager;
  ARObjectManager? _arObjectManager;
  ARAnchorManager? _arAnchorManager;

  // ─── State ──────────────────────────────────────────────────────────────────
  /// All anchors placed in the scene (one per tapped point)
  final List<ARAnchor> _anchors = [];

  /// All 3D nodes visible in the scene
  final List<ARNode> _nodes = [];

  /// Current status message displayed to the user
  String _statusMessage = 'Point camera at a flat surface...';

  /// Whether a horizontal plane has been detected
  bool _planeDetected = false;

  /// Whether AR session is fully ready
  bool _isARReady = false;

  /// Currently selected model type (for future extension)
  String _selectedModel = 'Duck';

  // ─── AR Plugin Callbacks ────────────────────────────────────────────────────

  /// Called when the AR view is created and managers are ready
  void _onARViewCreated(
    ARSessionManager arSessionManager,
    ARObjectManager arObjectManager,
    ARAnchorManager arAnchorManager,
    ARLocationManager arLocationManager,
  ) {
    _arSessionManager = arSessionManager;
    _arObjectManager = arObjectManager;
    _arAnchorManager = arAnchorManager;

    // Configure session: enable horizontal plane detection
    _arSessionManager!.onInitialize(
      showFeaturePoints: false,       // Hide raw feature point cloud
      showPlanes: true,               // Show detected plane meshes
      customPlaneTexturePath: null,   // Use default plane visualization
      showWorldOrigin: false,         // Hide world origin axes
      handlePans: true,               // Allow panning (moving objects)
      handleRotation: true,           // Allow rotating objects
    );

    // Listen for tap-to-place events
    _arObjectManager!.onInitialize();

    // Plane detection callback
    _arSessionManager!.onPlaneOrPointTap = _onPlaneTapped;

    setState(() {
      _isARReady = true;
      _statusMessage = 'Scanning surface... Move camera slowly.';
    });
  }

  Future<void> _onPlaneTapped(List<ARHitTestResult> hitTestResults) async {
  print("Tapped: ${hitTestResults.length}");

  setState(() => _statusMessage = 'Placing object...');

  try {
    // ✅ If NO plane detected → fallback
    if (hitTestResults.isEmpty) {
      _showSnackBar("No surface detected. Placing in front...");

      final newNode = ARNode(
       type: NodeType.localGLTF2,
       uri: "assets/models/indian_jewellery.glb",
        scale: vector.Vector3(0.5, 0.5, 0.5),
        position: vector.Vector3(0.0, -0.3, -0.8), // 👈 in front of camera
      );

      await _arObjectManager!.addNode(newNode);

      setState(() {
        _nodes.add(newNode);
        _statusMessage = "Object placed (no plane)";
      });

      return;
    }

    // ✅ Normal plane placement
    final planeHit = hitTestResults.first;

    final newAnchor = ARPlaneAnchor(
      transformation: planeHit.worldTransform,
    );

    final anchorAdded = await _arAnchorManager!.addAnchor(newAnchor);

    if (anchorAdded != true) {
      _showSnackBar("Anchor failed");
      return;
    }

    final newNode = ARNode(
      type: NodeType.webGLB,
      uri: ARHelpers.getModelUri(_selectedModel),
      scale: vector.Vector3(
        ARHelpers.getModelScale(_selectedModel),
        ARHelpers.getModelScale(_selectedModel),
        ARHelpers.getModelScale(_selectedModel),
      ),
    );

    final nodeAdded =
        await _arObjectManager!.addNode(newNode, planeAnchor: newAnchor);

    if (nodeAdded == true) {
      _anchors.add(newAnchor);
      _nodes.add(newNode);

      setState(() {
        _statusMessage = "Object placed on surface";
      });
    } else {
      _showSnackBar("Model load failed");
    }
  } catch (e) {
    _showSnackBar("Error: $e");
  }
}
  // ─── User Actions ────────────────────────────────────────────────────────────

  /// Remove the most recently placed object (undo)
  Future<void> _removeLastObject() async {
    if (_nodes.isEmpty) return;

    final lastNode = _nodes.removeLast();
    final lastAnchor = _anchors.removeLast();

    await _arObjectManager!.removeNode(lastNode);
    await _arAnchorManager!.removeAnchor(lastAnchor);

    setState(() {
      _statusMessage = _nodes.isEmpty
          ? 'All objects removed. Tap to place a new one.'
          : '${_nodes.length} object${_nodes.length > 1 ? 's' : ''} remaining.';
    });
  }

  /// Remove ALL placed objects and anchors
  Future<void> _resetScene() async {
    if (_nodes.isEmpty) {
      _showSnackBar('No objects to remove.');
      return;
    }

    // Remove in reverse order for safety
    for (int i = _nodes.length - 1; i >= 0; i--) {
      await _arObjectManager!.removeNode(_nodes[i]);
      await _arAnchorManager!.removeAnchor(_anchors[i]);
    }

    _nodes.clear();
    _anchors.clear();

    setState(() {
      _statusMessage = 'Scene cleared. Tap on a surface to place objects.';
    });

    _showSnackBar('All objects removed.');
  }

  /// Toggle plane visualization on/off
  void _togglePlaneVisualization() {
    _arSessionManager?.onInitialize(
      showFeaturePoints: true,
      showPlanes: !_planeDetected, // Toggle
      showWorldOrigin: false,
      handlePans: true,
      handleRotation: true,
    );
  }

  // ─── Helpers ─────────────────────────────────────────────────────────────────

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.black87,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    _arSessionManager?.dispose();
    super.dispose();
  }

  // ─── Build ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('AR Demo'),
        backgroundColor: Colors.black.withOpacity(0.5),
        actions: [
          // Info button
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'How to use',
            onPressed: _showHelpDialog,
          ),
        ],
      ),
      body: Stack(
        children: [
          // ── AR View (full screen camera + AR rendering) ──
          ARView(
            onARViewCreated: _onARViewCreated,
            planeDetectionConfig: PlaneDetectionConfig.horizontalAndVertical,
          ),

          // ── Top status banner ──
          Positioned(
            top: kToolbarHeight + MediaQuery.of(context).padding.top + 8,
            left: 16,
            right: 16,
            child: ARStatusBanner(
              message: _statusMessage,
              isReady: _isARReady,
            ),
          ),

          // ── Crosshair overlay (center of screen hint) ──
          const Center(
            child: _CrosshairWidget(),
          ),

          // ── Bottom control panel ──
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: ARControlPanel(
              objectCount: _nodes.length,
              selectedModel: _selectedModel,
              onRemoveLast: _nodes.isEmpty ? null : _removeLastObject,
              onResetAll: _nodes.isEmpty ? null : _resetScene,
              onModelChanged: (model) {
                setState(() => _selectedModel = model);
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Row(
          children: [
            Icon(Icons.view_in_ar_rounded, color: Color(0xFF00BCD4)),
            SizedBox(width: 8),
            Text('How to Use', style: TextStyle(color: Colors.white)),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _HelpItem(
              icon: Icons.screen_rotation,
              text: 'Move camera slowly over a flat surface (floor/table)',
            ),
            _HelpItem(
              icon: Icons.touch_app,
              text: 'Tap on a detected plane to place a 3D object',
            ),
            _HelpItem(
              icon: Icons.pan_tool,
              text: 'Drag to move objects; two-finger rotate to spin them',
            ),
            _HelpItem(
              icon: Icons.undo,
              text: 'Tap Undo to remove the last object',
            ),
            _HelpItem(
              icon: Icons.delete_sweep,
              text: 'Tap Reset to clear all objects from the scene',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Got it!',
              style: TextStyle(color: Color(0xFF00BCD4)),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Small reusable widgets ──────────────────────────────────────────────────

/// Crosshair shown at the screen center to guide tap placement
class _CrosshairWidget extends StatelessWidget {
  const _CrosshairWidget();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 32,
      height: 32,
      child: CustomPaint(
        painter: _CrosshairPainter(),
      ),
    );
  }
}

class _CrosshairPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.7)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final cx = size.width / 2;
    final cy = size.height / 2;

    // Horizontal line
    canvas.drawLine(Offset(0, cy), Offset(size.width, cy), paint);
    // Vertical line
    canvas.drawLine(Offset(cx, 0), Offset(cx, size.height), paint);
    // Center dot
    canvas.drawCircle(
      Offset(cx, cy),
      3,
      Paint()..color = Colors.white.withOpacity(0.9),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HelpItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const _HelpItem({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: const Color(0xFF00BCD4)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: Colors.white.withOpacity(0.85),
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
