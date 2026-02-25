import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../services/light_sensor_service.dart';

class StatsPanel extends StatelessWidget {
  final LightStats stats;

  const StatsPanel({
    super.key,
    required this.stats,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.surfaceLight.withValues(alpha: 0.5),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('当前', stats.current, AppColors.primary),
          _buildDivider(),
          _buildStatItem('最大', stats.max, AppColors.getLuxColor(stats.max)),
          _buildDivider(),
          _buildStatItem('最小', stats.min, AppColors.getLuxColor(stats.min)),
          _buildDivider(),
          _buildStatItem('平均', stats.average, AppColors.accent),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, double value, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.textMuted,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            value.toStringAsFixed(0),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: color,
              fontFamily: 'Roboto Mono',
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'lux',
          style: TextStyle(
            fontSize: 10,
            color: AppColors.textMuted.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 40,
      width: 1,
      color: AppColors.surfaceLight.withValues(alpha: 0.5),
    );
  }
}
