import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/local/hive_boxes.dart';
import '../../../main.dart';

// Settings providers
final samplingRateProvider = StateProvider<int>((ref) {
  return HiveBoxes.settings.get('samplingRate', defaultValue: 3);
});

final measurementUnitProvider = StateProvider<String>((ref) {
  return HiveBoxes.settings.get('measurementUnit', defaultValue: 'lux');
});

final darkModeProvider = StateProvider<bool>((ref) {
  return HiveBoxes.settings.get('darkMode', defaultValue: true);
});

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final samplingRate = ref.watch(samplingRateProvider);
    final measurementUnit = ref.watch(measurementUnitProvider);
    final isDarkMode = ref.watch(darkModeProvider);

    // Update AppColors based on current theme
    AppColors.isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('设置'),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: AppColors.gradient,
        ),
        child: ListView(
          padding: EdgeInsets.all(16),
          children: [
            _buildSection(
              title: '测量',
              children: [
                _buildSettingItem(
                  icon: Icons.speed_outlined,
                  iconColor: AppColors.primary,
                  title: '采样频率',
                  subtitle: _getSamplingRateText(samplingRate),
                  onTap: () => _showSamplingRateDialog(context, ref),
                ),
                _buildDivider(),
                _buildSettingItem(
                  icon: Icons.straighten_outlined,
                  iconColor: AppColors.accent,
                  title: '测量单位',
                  subtitle: measurementUnit.toUpperCase(),
                  onTap: () => _showUnitDialog(context, ref),
                ),
                _buildDivider(),
                _buildSettingItem(
                  icon: Icons.tune_outlined,
                  iconColor: AppColors.comfortable,
                  title: '校准',
                  subtitle: '调整测量精度',
                  onTap: () => Navigator.pushNamed(context, '/calibration'),
                ),
              ],
            ),
            SizedBox(height: 16),
            _buildSection(
              title: '显示',
              children: [
                _buildSettingItem(
                  icon: Icons.palette_outlined,
                  iconColor: AppColors.bright,
                  title: '主题',
                  subtitle: isDarkMode ? '深色模式' : '浅色模式',
                  onTap: () => _showThemeDialog(context, ref),
                ),
              ],
            ),
            SizedBox(height: 16),
            _buildSection(
              title: '关于',
              children: [
                _buildSettingItem(
                  icon: Icons.info_outline,
                  iconColor: AppColors.textMuted,
                  title: '版本',
                  subtitle: '1.0.0',
                  showArrow: false,
                ),
                _buildDivider(),
                _buildSettingItem(
                  icon: Icons.description_outlined,
                  iconColor: AppColors.textMuted,
                  title: '隐私政策',
                  onTap: () => _showPrivacyPolicy(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getSamplingRateText(int rate) {
    switch (rate) {
      case 1:
        return '慢速（省电）';
      case 2:
        return '正常';
      case 3:
        return '快速';
      case 4:
        return '实时';
      default:
        return '正常';
    }
  }

  void _showSamplingRateDialog(BuildContext context, WidgetRef ref) {
    final options = [
      (1, '慢速（省电）', '较低采样频率，更省电'),
      (2, '正常', '平衡性能和精度'),
      (3, '快速', '较高采样频率'),
      (4, '实时', '最高采样频率'),
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: EdgeInsets.only(top: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                '采样频率',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            ...options.map((option) {
              final (rate, title, subtitle) = option;
              final isSelected = ref.read(samplingRateProvider) == rate;
              return ListTile(
                title: Text(
                  title,
                  style: TextStyle(
                    color: isSelected ? AppTheme.primary : AppColors.textPrimary,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                subtitle: Text(
                  subtitle,
                  style: TextStyle(color: AppColors.textMuted),
                ),
                trailing: isSelected
                    ? Icon(Icons.check, color: AppColors.primary)
                    : null,
                onTap: () async {
                  await HiveBoxes.settings.put('samplingRate', rate);
                  ref.read(samplingRateProvider.notifier).state = rate;
                  Navigator.pop(context);
                },
              );
            }),
            SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showUnitDialog(BuildContext context, WidgetRef ref) {
    final options = [
      ('lux', 'Lux (勒克斯)', '国际标准单位'),
      ('fc', 'Foot-candle (英尺烛光)', '英制单位'),
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: EdgeInsets.only(top: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                '测量单位',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            ...options.map((option) {
              final (unit, title, subtitle) = option;
              final isSelected = ref.read(measurementUnitProvider) == unit;
              return ListTile(
                title: Text(
                  title,
                  style: TextStyle(
                    color: isSelected ? AppTheme.primary : AppColors.textPrimary,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                subtitle: Text(
                  subtitle,
                  style: TextStyle(color: AppColors.textMuted),
                ),
                trailing: isSelected
                    ? Icon(Icons.check, color: AppColors.primary)
                    : null,
                onTap: () async {
                  await HiveBoxes.settings.put('measurementUnit', unit);
                  ref.read(measurementUnitProvider.notifier).state = unit;
                  Navigator.pop(context);
                },
              );
            }),
            SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showThemeDialog(BuildContext context, WidgetRef ref) {
    final options = [
      (true, '深色模式', '适合夜间使用'),
      (false, '浅色模式', '适合白天使用'),
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: EdgeInsets.only(top: 8),
              width: 40,
            height: 4,
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                '主题',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            ...options.map((option) {
              final (isDark, title, subtitle) = option;
              final isSelected = ref.read(darkModeProvider) == isDark;
              return ListTile(
                title: Text(
                  title,
                  style: TextStyle(
                    color: isSelected ? AppTheme.primary : AppColors.textPrimary,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                subtitle: Text(
                  subtitle,
                  style: TextStyle(color: AppColors.textMuted),
                ),
                trailing: isSelected
                    ? Icon(Icons.check, color: AppColors.primary)
                    : null,
                onTap: () async {
                  await HiveBoxes.settings.put('darkMode', isDark);
                  ref.read(darkModeProvider.notifier).state = isDark;
                  // Update global theme mode
                  ref.read(themeModeProvider.notifier).state =
                      isDark ? ThemeMode.dark : ThemeMode.light;
                  // Update AppColors for pages using it
                  AppColors.isDarkMode = isDark;
                  Navigator.pop(context);
                },
              );
            }),
            SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showPrivacyPolicy(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          '隐私政策',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: SingleChildScrollView(
          child: Text(
            '光度计隐私政策\n\n'
            '1. 数据收集\n'
            '本应用仅使用设备的光线传感器进行光照测量，不会收集任何个人身份信息。\n\n'
            '2. 数据存储\n'
            '测量记录仅存储在您的设备本地，不会上传到任何服务器。\n\n'
            '3. 权限使用\n'
            '• 传感器权限：用于读取光线传感器数据\n'
            '• 存储权限：用于保存测量记录（可选）\n\n'
            '4. 第三方服务\n'
            '本应用不包含任何第三方广告或分析服务。\n\n'
            '5. 联系我们\n'
            '如有任何问题，请通过应用商店反馈。',
            style: TextStyle(
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('关闭'),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 8, bottom: 8),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
              letterSpacing: 0.5,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.surfaceLight.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    String? subtitle,
    VoidCallback? onTap,
    bool showArrow = true,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                size: 22,
                color: iconColor,
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (subtitle != null) ...[
                    SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (showArrow)
              Icon(
                Icons.chevron_right,
                color: AppColors.textMuted,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      indent: 56,
      endIndent: 16,
      color: AppColors.surfaceLight.withValues(alpha: 0.3),
    );
  }
}
