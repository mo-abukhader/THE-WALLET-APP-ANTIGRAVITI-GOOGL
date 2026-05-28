import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CategoryProgressBar extends StatelessWidget {
  final String category;
  final double amount;
  final double percentage; // value between 0.0 and 1.0

  const CategoryProgressBar({
    super.key,
    required this.category,
    required this.amount,
    required this.percentage,
  });

  @override
  Widget build(BuildContext context) {
    // Generate a distinct color or use primary theme color
    final Color barColor = AppTheme.primary;
    final IconData categoryIcon = AppTheme.getCategoryIcon(category);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
      child: Column(
        children: [
          Row(
            children: [
              // Icon
              Icon(
                categoryIcon,
                color: Colors.white70,
                size: 20,
              ),
              const SizedBox(width: 8),
              
              // Category Name
              Expanded(
                child: Text(
                  category,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
              
              // Amount & Percentage
              Text(
                '${amount.toStringAsFixed(2)} د.أ (${(percentage * 100).toStringAsFixed(1)}%)',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          
          // Progress Bar
          Stack(
            children: [
              // Track
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: AppTheme.darkCard,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              
              // Fill
              FractionallySizedBox(
                widthFactor: percentage,
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        barColor,
                        barColor.withOpacity(0.7),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(4),
                    boxShadow: [
                      BoxShadow(
                        color: barColor.withOpacity(0.3),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
