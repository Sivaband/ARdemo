import 'dart:math' show Point;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Translates coordinates from the ML Kit image space to the Flutter screen space.
///
/// ML Kit returns face coordinates in the raw camera image frame.
/// These must be scaled and mirrored to match what the user sees in the preview.
class CoordinateTranslator {
  final Size imageSize;
  final Size screenSize;
  final DeviceOrientation rotation;
  final bool isFrontCamera;

  const CoordinateTranslator({
    required this.imageSize,
    required this.screenSize,
    required this.rotation,
    required this.isFrontCamera,
  });

  /// Translates a single [Point] from image space → screen space.
  Offset translatePoint(Point<int> point) {
    final x = point.x.toDouble();
    final y = point.y.toDouble();
    return _translate(x, y);
  }

  /// Translates a [Rect] from image space → screen space.
  Rect translateRect(Rect rect) {
    final topLeft = _translate(rect.left, rect.top);
    final bottomRight = _translate(rect.right, rect.bottom);

    return Rect.fromPoints(topLeft, bottomRight);
  }

  Offset _translate(double x, double y) {
    // The camera feed is displayed using FittedBox(BoxFit.cover).
    // We need to compute the same scaling factor to align overlays.
    double scaleX;
    double scaleY;
    double offsetX = 0;
    double offsetY = 0;

    // Image comes in landscape (width > height for most sensors),
    // but we're in portrait. Swap dimensions when needed.
    final imgW = imageSize.width;
    final imgH = imageSize.height;
    final scrW = screenSize.width;
    final scrH = screenSize.height;

    // BoxFit.cover scale: fill screen, cropping excess
    final scaleToFitWidth = scrW / imgH;   // image is rotated 90°
    final scaleToFitHeight = scrH / imgW;
    final scale = scaleToFitWidth > scaleToFitHeight
        ? scaleToFitWidth
        : scaleToFitHeight;

    scaleX = scale;
    scaleY = scale;

    // Center offset (cover crops the excess)
    final scaledImgW = imgH * scale;
    final scaledImgH = imgW * scale;
    offsetX = (scrW - scaledImgW) / 2;
    offsetY = (scrH - scaledImgH) / 2;

    double translatedX = x * scaleY + offsetX;
    double translatedY = y * scaleX + offsetY;

    // Mirror X for front camera (selfie mode)
    if (isFrontCamera) {
      translatedX = scrW - translatedX;
    }

    return Offset(translatedX, translatedY);
  }
}
