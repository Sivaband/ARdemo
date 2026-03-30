// widgets/ar_status_banner.dart
// Animated status banner shown at the top of the AR view

import 'package:flutter/material.dart';

class ARStatusBanner extends StatelessWidget {
  final String message;
  final bool isReady;

  const ARStatusBanner({
    super.key,
    required this.message,
    required this.isReady,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: Container(
        key: ValueKey(message),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.65),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isReady
                ? const Color(0xFF00BCD4).withOpacity(0.5)
                : Colors.orange.withOpacity(0.5),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Status dot
            Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.only(right: 10),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isReady ? const Color(0xFF00BCD4) : Colors.orange,
              ),
            ),
            // Message text
            Flexible(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.3,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
