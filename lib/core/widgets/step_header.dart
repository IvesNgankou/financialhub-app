import 'package:flutter/material.dart';
import '../../app/colors.dart';

/// Indicateur d'étapes horizontal réutilisable (examen de dossier, création
/// d'entreprise, etc.) — cercles numérotés reliés par une ligne, étape active
/// en couleur primaire, étapes validées en vert avec coche.
class StepHeader extends StatelessWidget {
  final int currentStep;
  final List<String> titles;

  const StepHeader(
      {super.key, required this.currentStep, required this.titles});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        for (var i = 0; i < titles.length; i++) ...[
          Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < currentStep
                      ? AppColors.success
                      : (i == currentStep
                          ? scheme.primary
                          : scheme.surfaceContainerHighest),
                ),
                child: i < currentStep
                    ? const Icon(Icons.check_rounded,
                        color: Colors.white, size: 16)
                    : Text('${i + 1}',
                        style: TextStyle(
                          color:
                              i == currentStep ? Colors.white : scheme.outline,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        )),
              ),
              const SizedBox(height: 6),
              Text(
                titles[i],
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight:
                      i == currentStep ? FontWeight.bold : FontWeight.normal,
                  color: i == currentStep ? scheme.primary : scheme.outline,
                ),
              ),
            ],
          ),
          if (i != titles.length - 1)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: Container(
                    height: 2,
                    color: i < currentStep
                        ? AppColors.success
                        : scheme.surfaceContainerHighest),
              ),
            ),
        ],
      ],
    );
  }
}
