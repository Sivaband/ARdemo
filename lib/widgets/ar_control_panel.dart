// widgets/ar_control_panel.dart
// Bottom control panel for model selection and scene management actions

import 'package:flutter/material.dart';
import '../utils/ar_helpers.dart';

class ARControlPanel extends StatelessWidget {
  final int objectCount;
  final String selectedModel;
  final VoidCallback? onRemoveLast;
  final VoidCallback? onResetAll;
  final ValueChanged<String> onModelChanged;

  const ARControlPanel({
    super.key,
    required this.objectCount,
    required this.selectedModel,
    required this.onRemoveLast,
    required this.onResetAll,
    required this.onModelChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).padding.bottom + 16,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            Colors.black.withOpacity(0.85),
            Colors.black.withOpacity(0.0),
          ],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Model picker ────────────────────────────────────────────
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: ARHelpers.availableModels.length,
              itemBuilder: (context, index) {
                final model = ARHelpers.availableModels[index];
                final isSelected = model == selectedModel;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    child: FilterChip(
                      label: Text(model),
                      selected: isSelected,
                      onSelected: (_) => onModelChanged(model),
                      backgroundColor: Colors.white.withOpacity(0.1),
                      selectedColor: const Color(0xFF00BCD4).withOpacity(0.3),
                      checkmarkColor: const Color(0xFF00BCD4),
                      labelStyle: TextStyle(
                        color: isSelected
                            ? const Color(0xFF00BCD4)
                            : Colors.white.withOpacity(0.8),
                        fontSize: 12,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                      side: BorderSide(
                        color: isSelected
                            ? const Color(0xFF00BCD4)
                            : Colors.white.withOpacity(0.2),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 12),

          // ── Action buttons ──────────────────────────────────────────
          Row(
            children: [
              // Object count badge
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.2),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.view_in_ar_rounded,
                      color: Color(0xFF00BCD4),
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '$objectCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // Undo last button
              _ActionButton(
                icon: Icons.undo_rounded,
                label: 'Undo',
                onPressed: onRemoveLast,
                color: Colors.orange,
              ),

              const SizedBox(width: 10),

              // Reset all button
              _ActionButton(
                icon: Icons.delete_sweep_rounded,
                label: 'Reset',
                onPressed: onResetAll,
                color: Colors.redAccent,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A small labeled icon button for AR controls
class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final Color color;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isEnabled = onPressed != null;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: isEnabled
                ? color.withOpacity(0.2)
                : Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isEnabled
                  ? color.withOpacity(0.6)
                  : Colors.white.withOpacity(0.1),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 18,
                color: isEnabled
                    ? color
                    : Colors.white.withOpacity(0.3),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isEnabled
                      ? Colors.white
                      : Colors.white.withOpacity(0.3),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
