import 'package:flutter/material.dart';

import '../utils/app_colors.dart';

class AppLogo extends StatelessWidget {
  final double imageSize;
  final String subtitle;

  const AppLogo({
    super.key,
    this.imageSize = 120,
    this.subtitle = 'Communauté sénégalaise de l’Ontario',
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Image.asset(
          'assets/images/logo_senontario.jpeg',
          width: imageSize,
          height: imageSize,
          fit: BoxFit.contain,
        ),

        const SizedBox(height: 16),

        const Text(
          'SenOntario',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 15, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
