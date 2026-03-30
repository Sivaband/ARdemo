// screens/splash_screen.dart
// Splash screen that handles camera permission before entering AR view

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<double> _scaleAnim;

  String _statusMessage = 'Initializing AR...';
  bool _permissionDenied = false;

  @override
  void initState() {
    super.initState();

    // Setup animations
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _fadeAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeIn),
    );

    _scaleAnim = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.elasticOut),
    );

    _animController.forward();

    // Request permissions after short delay for animation
    Future.delayed(const Duration(milliseconds: 800), _requestPermissions);
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  /// Request camera permission required for AR
  Future<void> _requestPermissions() async {
    setState(() => _statusMessage = 'Requesting camera permission...');

    final cameraStatus = await Permission.camera.request();

    if (cameraStatus.isGranted) {
      setState(() => _statusMessage = 'Permission granted! Loading AR...');
      await Future.delayed(const Duration(milliseconds: 600));
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/ar');
      }
    } else if (cameraStatus.isPermanentlyDenied) {
      setState(() {
        _statusMessage =
            'Camera permission is required for AR.\nPlease enable it in Settings.';
        _permissionDenied = true;
      });
    } else {
      setState(() {
        _statusMessage =
            'Camera permission denied.\nAR requires camera access.';
        _permissionDenied = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // AR Icon with scale animation
                ScaleTransition(
                  scale: _scaleAnim,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: const Color(0xFF00BCD4).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: const Color(0xFF00BCD4),
                        width: 2,
                      ),
                    ),
                    child: const Icon(
                      Icons.view_in_ar_rounded,
                      size: 64,
                      color: Color(0xFF00BCD4),
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // App title
                const Text(
                  'AR DEMO',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 6,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'Augmented Reality Experience',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.5),
                    letterSpacing: 1.5,
                  ),
                ),

                const SizedBox(height: 48),

                // Status message
                Text(
                  _statusMessage,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.7),
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 24),

                // Show retry/settings buttons if permission denied
                if (_permissionDenied) ...[
                  ElevatedButton.icon(
                    onPressed: _requestPermissions,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Try Again'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00BCD4),
                      foregroundColor: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: openAppSettings,
                    child: const Text(
                      'Open Settings',
                      style: TextStyle(color: Color(0xFF00BCD4)),
                    ),
                  ),
                ] else ...[
                  // Loading indicator
                  const SizedBox(
                    width: 32,
                    height: 32,
                    child: CircularProgressIndicator(
                      color: Color(0xFF00BCD4),
                      strokeWidth: 2,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
