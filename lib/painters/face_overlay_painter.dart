import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import '../utils/coordinate_translator.dart';

class FaceOverlayPainter extends CustomPainter {
  final List<Face> faces;
  final Size imageSize;
  final Size screenSize;
  final bool isFrontCamera;
  final CameraController cameraController;
  ui.Image? necklaceImage;

  // Paints for debug landmarks (optional visual feedback)
  final Paint _landmarkPaint = Paint()
    ..color = Colors.cyanAccent.withOpacity(0.85)
    ..strokeWidth = 3
    ..style = PaintingStyle.fill;

  final Paint _boxPaint = Paint()
    ..color = Colors.greenAccent.withOpacity(0.6)
    ..strokeWidth = 2
    ..style = PaintingStyle.stroke;

  final Paint _necklacePaint = Paint()
    ..filterQuality = FilterQuality.high
    ..isAntiAlias = true;

  FaceOverlayPainter({
    required this.faces,
    required this.imageSize,
    required this.screenSize,
    required this.isFrontCamera,
    required this.cameraController,
    this.necklaceImage,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final face in faces) {
      _drawFaceOverlay(canvas, size, face);
    }
  }

  void _drawFaceOverlay(Canvas canvas, Size size, Face face) {
    final translator = CoordinateTranslator(
      imageSize: imageSize,
      screenSize: size,
      rotation: cameraController.value.deviceOrientation,
      isFrontCamera: isFrontCamera,
    );

    // Translate bounding box
    final rect = translator.translateRect(face.boundingBox);

    // Draw bounding box (subtle, for visual feedback)
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(8)),
      _boxPaint,
    );

    // Draw landmarks
    _drawLandmarks(canvas, face, translator);

    // Draw necklace overlay
    _drawNecklace(canvas, size, face, rect, translator);
  }

  void _drawLandmarks(
    Canvas canvas,
    Face face,
    CoordinateTranslator translator,
  ) {
    final landmarkTypes = [
      FaceLandmarkType.leftEye,
      FaceLandmarkType.rightEye,
      FaceLandmarkType.noseBase,
      FaceLandmarkType.bottomMouth,
      FaceLandmarkType.leftEar,
      FaceLandmarkType.rightEar,
    ];

    for (final type in landmarkTypes) {
      final landmark = face.landmarks[type];
      if (landmark != null) {
        final point = translator.translatePoint(landmark.position);
        canvas.drawCircle(point, 4, _landmarkPaint);
      }
    }
  }

  void _drawNecklace(
    Canvas canvas,
    Size canvasSize,
    Face face,
    Rect faceRect,
    CoordinateTranslator translator,
  ) {
    // ─── Neck position estimation ──────────────────────────────────────────
    // The neck starts roughly at the bottom of the face bounding box.
    // We offset downward proportionally to the face height.
    final faceWidth = faceRect.width;
    final faceHeight = faceRect.height;

    // Necklace center X = center of face
    final necklaceCenterX = faceRect.center.dx;

    // Necklace Y = bottom of face + small downward offset (~5% of face height)
    // This estimates where the neckline/collarbone sits.
    final necklaceY = faceRect.bottom + (faceHeight * 0.05);

    // Scale: necklace width ≈ 1.3× face width (collarbones extend beyond jaw)
    final necklaceWidth = faceWidth * 1.35;
    // Necklace height proportional to width (assume 1:2 aspect ratio)
    final necklaceHeight = necklaceWidth * 0.55;

    final necklaceRect = Rect.fromCenter(
      center: Offset(necklaceCenterX, necklaceY + necklaceHeight * 0.5),
      width: necklaceWidth,
      height: necklaceHeight,
    );

    if (necklaceImage != null) {
      // Draw actual necklace PNG if loaded
      canvas.drawImageRect(
        necklaceImage!,
        Rect.fromLTWH(
          0,
          0,
          necklaceImage!.width.toDouble(),
          necklaceImage!.height.toDouble(),
        ),
        necklaceRect,
        _necklacePaint,
      );
    } else {
      // ── Fallback: Draw a stylised vector necklace ──────────────────────
      _drawVectorNecklace(canvas, necklaceRect, faceWidth);
    }
  }

  /// Draws a beautiful vector necklace when no PNG asset is loaded.
  void _drawVectorNecklace(Canvas canvas, Rect rect, double faceWidth) {
    // Chain curve (subtle arc following collarbone)
    final chainPaint = Paint()
      ..color = const Color(0xFFFFD700).withOpacity(0.92) // gold
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final chainGlowPaint = Paint()
      ..color = const Color(0xFFFFFFCC).withOpacity(0.4)
      ..strokeWidth = 7.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    // The chain follows a shallow arc at the top of the rect
    final chainY = rect.top + rect.height * 0.18;
    final path = Path()
      ..moveTo(rect.left, chainY)
      ..quadraticBezierTo(
        rect.center.dx,
        chainY + rect.height * 0.1, // gentle dip
        rect.right,
        chainY,
      );

    // Pendant drop path
    final pendantDropPath = Path()
      ..moveTo(rect.center.dx, chainY + rect.height * 0.1)
      ..lineTo(rect.center.dx, rect.top + rect.height * 0.65);

    // Draw glow then chain
    canvas.drawPath(path, chainGlowPaint);
    canvas.drawPath(path, chainPaint);
    canvas.drawPath(pendantDropPath, chainPaint);

    // Draw small chain links
    _drawChainLinks(canvas, path, chainPaint);

    // Pendant (teardrop gemstone)
    _drawPendant(canvas, rect);
  }

  void _drawChainLinks(Canvas canvas, Path chainPath, Paint chainPaint) {
    final linkPaint = Paint()
      ..color = const Color(0xFFFFD700)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    // Approximate link positions along the path
    final metrics = chainPath.computeMetrics();
    for (final metric in metrics) {
      final length = metric.length;
      const spacing = 10.0;
      var pos = spacing;
      while (pos < length) {
        final tangent = metric.getTangentForOffset(pos);
        if (tangent != null) {
          canvas.save();
          canvas.translate(tangent.position.dx, tangent.position.dy);
          canvas.rotate(tangent.angle + 1.5708); // perpendicular
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset.zero,
              width: 5,
              height: 3,
            ),
            linkPaint,
          );
          canvas.restore();
        }
        pos += spacing;
      }
    }
  }

  void _drawPendant(Canvas canvas, Rect rect) {
    final cx = rect.center.dx;
    final pendantTop = rect.top + rect.height * 0.55;
    final pendantBottom = rect.top + rect.height * 0.95;
    final pendantCenterX = cx;
    final pendantCenterY = (pendantTop + pendantBottom) / 2;
    final pendantRadius = (pendantBottom - pendantTop) / 2;

    // Outer glow
    final glowPaint = Paint()
      ..color = const Color(0xFF00CFFF).withOpacity(0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(
      Offset(pendantCenterX, pendantCenterY),
      pendantRadius + 4,
      glowPaint,
    );

    // Gemstone fill (radial gradient — sapphire blue)
    final gemPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.3, -0.4),
        radius: 0.9,
        colors: [
          const Color(0xFF80E8FF),
          const Color(0xFF0077CC),
          const Color(0xFF003366),
        ],
      ).createShader(Rect.fromCircle(
        center: Offset(pendantCenterX, pendantCenterY),
        radius: pendantRadius,
      ));

    // Teardrop shape
    final teardropPath = Path()
      ..moveTo(pendantCenterX, pendantBottom)
      ..cubicTo(
        pendantCenterX - pendantRadius,
        pendantCenterY + pendantRadius * 0.5,
        pendantCenterX - pendantRadius,
        pendantTop,
        pendantCenterX,
        pendantTop,
      )
      ..cubicTo(
        pendantCenterX + pendantRadius,
        pendantTop,
        pendantCenterX + pendantRadius,
        pendantCenterY + pendantRadius * 0.5,
        pendantCenterX,
        pendantBottom,
      )
      ..close();

    canvas.drawPath(teardropPath, gemPaint);

    // Gem border
    final borderPaint = Paint()
      ..color = const Color(0xFFFFD700)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    canvas.drawPath(teardropPath, borderPaint);

    // Highlight glint
    final glintPaint = Paint()
      ..color = Colors.white.withOpacity(0.7)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
    canvas.drawCircle(
      Offset(pendantCenterX - pendantRadius * 0.25, pendantCenterY - pendantRadius * 0.3),
      pendantRadius * 0.2,
      glintPaint,
    );
  }

  @override
  bool shouldRepaint(FaceOverlayPainter oldDelegate) {
    return oldDelegate.faces != faces ||
        oldDelegate.imageSize != imageSize ||
        oldDelegate.necklaceImage != necklaceImage;
  }
}
