import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class EcoScoreLogo extends StatelessWidget {
  final double size;
  const EcoScoreLogo({super.key, this.size = 32});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(Icons.eco, color: Colors.black, size: size * 0.6),
        ),
        const SizedBox(width: 10),
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: 'EcoScore',
                style: TextStyle(
                  fontSize: size * 0.65,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              TextSpan(
                text: '.AI',
                style: TextStyle(
                  fontSize: size * 0.65,
                  fontWeight: FontWeight.w900,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
