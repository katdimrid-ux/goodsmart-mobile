import 'package:flutter/material.dart';
import '../core/localization/app_translations.dart';
import '../core/theme/app_theme.dart';

/// Barre d'étapes numérotées et rassurantes (1. Panier -> 2. Livraison -> 3. Confirmation).
class CheckoutStepIndicator extends StatelessWidget {
  /// Étape courante : 1, 2 ou 3.
  final int currentStep;
  final String lang;

  const CheckoutStepIndicator({
    super.key,
    required this.currentStep,
    required this.lang,
  });

  @override
  Widget build(BuildContext context) {
    final steps = [
      (number: 1, label: AppTranslations.t(lang, 'step_cart')),
      (number: 2, label: AppTranslations.t(lang, 'step_delivery')),
      (number: 3, label: AppTranslations.t(lang, 'step_confirm')),
    ];

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          for (int i = 0; i < steps.length; i++) ...[
            Expanded(
              child: _StepPill(
                number: steps[i].number,
                label: steps[i].label,
                isActive: currentStep == steps[i].number,
                isCompleted: currentStep > steps[i].number || currentStep == 3,
              ),
            ),
            if (i < steps.length - 1)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 16,
                  color: currentStep > steps[i].number
                      ? AppColors.islandGreen
                      : AppColors.textSecondary.withValues(alpha: 0.45),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _StepPill extends StatelessWidget {
  final int number;
  final String label;
  final bool isActive;
  final bool isCompleted;

  const _StepPill({
    required this.number,
    required this.label,
    required this.isActive,
    required this.isCompleted,
  });

  @override
  Widget build(BuildContext context) {
    final Color circleColor = isCompleted || isActive
        ? AppColors.islandGreen
        : AppColors.surface;
    final Color textColor = isActive || isCompleted
        ? AppColors.marineBlue
        : AppColors.textSecondary;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: circleColor,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: isCompleted && !isActive
                ? const Icon(
                    Icons.check_rounded,
                    size: 15,
                    color: Colors.white,
                  )
                : Text(
                    '$number',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: isActive || isCompleted
                          ? Colors.white
                          : AppColors.textSecondary,
                    ),
                  ),
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
              color: textColor,
            ),
          ),
        ),
      ],
    );
  }
}
