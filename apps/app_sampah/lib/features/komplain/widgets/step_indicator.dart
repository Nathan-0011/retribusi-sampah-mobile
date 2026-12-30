/// STEP INDICATOR - Widget untuk menampilkan 3 tahap komplain
///
/// Tahap:
/// 1. Detail (informasi komplain)
/// 2. Tindakan (input komentar & penjelasan)
/// 3. Bukti (upload foto bukti)

import 'package:flutter/material.dart';

class StepIndicator extends StatelessWidget {
  const StepIndicator({
    super.key,
    required this.currentStep,
    required this.onStepTapped,
  });

  final int currentStep; // 1, 2, atau 3
  final Function(int) onStepTapped;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (index) {
            final stepNum = index + 1;
            final isCompleted = stepNum < currentStep;
            final isActive = stepNum == currentStep;

            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Step circle
                GestureDetector(
                  onTap: stepNum <= currentStep
                      ? () => onStepTapped(stepNum)
                      : null,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isActive
                          ? const Color(0xFF00B14F)
                          : isCompleted
                              ? const Color(0xFF00B14F)
                              : Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isActive || isCompleted
                            ? const Color(0xFF00B14F)
                            : const Color(0xFFE0E0E0),
                        width: 2,
                      ),
                      boxShadow: isActive
                          ? [
                              BoxShadow(
                                color: const Color(0xFF00B14F)
                                    .withValues(alpha: 0.2),
                                blurRadius: 8,
                              ),
                            ]
                          : [],
                    ),
                    child: Center(
                      child: isCompleted
                          ? const Icon(
                              Icons.check_rounded,
                              size: 20,
                              color: Colors.white,
                            )
                          : Text(
                              stepNum.toString(),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: isActive
                                    ? Colors.white
                                    : const Color(0xFFC0C0C0),
                              ),
                            ),
                    ),
                  ),
                ),

                // Connector line (fixed width)
                if (index < 2)
                  Container(
                    width: 48,
                    height: 2,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    color: stepNum < currentStep
                        ? const Color(0xFF00B14F)
                        : const Color(0xFFE0E0E0),
                  ),
              ],
            );
          }),
        ),
      );
}

class StepContent extends StatelessWidget {
  const StepContent({
    super.key,
    required this.step,
    required this.child,
  });

  final int step;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFFE0E0E0),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Step label
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF00B14F).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Tahap $step',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF00B14F),
                    letterSpacing: 0.3,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Content
              child,
            ],
          ),
        ),
      );
}
