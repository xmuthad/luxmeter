import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luxmeter/core/theme/app_theme.dart';

void main() {
  group('AppColors', () {
    group('getLuxColor', () {
      test('should return dark color for lux < 100', () {
        expect(AppColors.getLuxColor(0), equals(AppColors.dark));
        expect(AppColors.getLuxColor(50), equals(AppColors.dark));
        expect(AppColors.getLuxColor(99), equals(AppColors.dark));
        expect(AppColors.getLuxColor(99.9), equals(AppColors.dark));
      });

      test('should return dim color for 100 <= lux < 300', () {
        expect(AppColors.getLuxColor(100), equals(AppColors.dim));
        expect(AppColors.getLuxColor(150), equals(AppColors.dim));
        expect(AppColors.getLuxColor(299), equals(AppColors.dim));
        expect(AppColors.getLuxColor(299.9), equals(AppColors.dim));
      });

      test('should return comfortable color for 300 <= lux < 1000', () {
        expect(AppColors.getLuxColor(300), equals(AppColors.comfortable));
        expect(AppColors.getLuxColor(500), equals(AppColors.comfortable));
        expect(AppColors.getLuxColor(999), equals(AppColors.comfortable));
        expect(AppColors.getLuxColor(999.9), equals(AppColors.comfortable));
      });

      test('should return bright color for 1000 <= lux < 10000', () {
        expect(AppColors.getLuxColor(1000), equals(AppColors.bright));
        expect(AppColors.getLuxColor(5000), equals(AppColors.bright));
        expect(AppColors.getLuxColor(9999), equals(AppColors.bright));
        expect(AppColors.getLuxColor(9999.9), equals(AppColors.bright));
      });

      test('should return intense color for lux >= 10000', () {
        expect(AppColors.getLuxColor(10000), equals(AppColors.intense));
        expect(AppColors.getLuxColor(50000), equals(AppColors.intense));
        expect(AppColors.getLuxColor(100000), equals(AppColors.intense));
      });

      test('should handle boundary values correctly', () {
        expect(AppColors.getLuxColor(99), equals(AppColors.dark));
        expect(AppColors.getLuxColor(100), equals(AppColors.dim));
        expect(AppColors.getLuxColor(299), equals(AppColors.dim));
        expect(AppColors.getLuxColor(300), equals(AppColors.comfortable));
        expect(AppColors.getLuxColor(999), equals(AppColors.comfortable));
        expect(AppColors.getLuxColor(1000), equals(AppColors.bright));
        expect(AppColors.getLuxColor(9999), equals(AppColors.bright));
        expect(AppColors.getLuxColor(10000), equals(AppColors.intense));
      });
    });

    group('getLuxColorWithOpacity', () {
      test('should return color with specified opacity', () {
        final color = AppColors.getLuxColorWithOpacity(500, 0.5);
        expect(color, isA<Color>());
      });

      test('should return different colors for different lux values', () {
        final darkColor = AppColors.getLuxColorWithOpacity(50, 0.5);
        final brightColor = AppColors.getLuxColorWithOpacity(5000, 0.5);
        expect(darkColor, isNot(equals(brightColor)));
      });
    });

    group('color constants', () {
      test('should have correct primary colors', () {
        expect(AppColors.primary, equals(const Color(0xFF6366F1)));
        expect(AppColors.primaryLight, equals(const Color(0xFF818CF8)));
        expect(AppColors.primaryDark, equals(const Color(0xFF4F46E5)));
        expect(AppColors.accent, equals(const Color(0xFF8B5CF6)));
      });

      test('should have correct background colors', () {
        expect(AppColors.background, equals(const Color(0xFF0F172A)));
        expect(AppColors.surface, equals(const Color(0xFF1E293B)));
        expect(AppColors.surfaceLight, equals(const Color(0xFF334155)));
      });

      test('should have correct functional colors', () {
        expect(AppColors.dark, equals(const Color(0xFF1E3A5F)));
        expect(AppColors.dim, equals(const Color(0xFF3B82F6)));
        expect(AppColors.comfortable, equals(const Color(0xFF10B981)));
        expect(AppColors.bright, equals(const Color(0xFFF59E0B)));
        expect(AppColors.intense, equals(const Color(0xFFEF4444)));
      });

      test('should have correct text colors', () {
        expect(AppColors.textPrimary, equals(const Color(0xFFF8FAFC)));
        expect(AppColors.textSecondary, equals(const Color(0xFF94A3B8)));
        expect(AppColors.textMuted, equals(const Color(0xFF64748B)));
      });
    });
  });
}
