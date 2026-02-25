import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/measurement.dart';
import '../../../data/repositories/measurement_repository.dart';
import '../../../services/light_sensor_service.dart';
import '../../providers/sensor_provider.dart';
import '../../widgets/lux_gauge.dart';
import '../../widgets/light_indicator.dart';
import '../../widgets/stats_panel.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final _repository = MeasurementRepository();
  bool _isSensorAvailable = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _checkSensorAvailability();
  }

  Future<void> _checkSensorAvailability() async {
    final sensorService = ref.read(lightSensorServiceProvider);
    final isAvailable = await sensorService.initialize();
    if (mounted) {
      setState(() {
        _isSensorAvailable = isAvailable;
        if (!isAvailable) {
          _errorMessage = '设备不支持光线传感器';
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentLux = ref.watch(currentLuxProvider);
    final currentStats = ref.watch(currentStatsProvider);
    final isMeasuring = ref.watch(isMeasuringProvider);
    final sensorService = ref.watch(lightSensorServiceProvider);

    // Update AppColors based on current theme
    AppColors.isDarkMode = Theme.of(context).brightness == Brightness.dark;

    if (!_isSensorAvailable) {
      return _buildErrorPage();
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('光度计'),
        actions: [
          IconButton(
            icon: const Icon(Icons.menu_book_outlined),
            onPressed: () => Navigator.pushNamed(context, '/reference'),
          ),
          IconButton(
            icon: const Icon(Icons.history_outlined),
            onPressed: () => Navigator.pushNamed(context, '/history'),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: AppColors.gradient,
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                const SizedBox(height: 20),
                // 仪表盘
                LuxGauge(value: currentLux),
                const SizedBox(height: 24),
                // 环境指示器
                LightIndicator(luxValue: currentLux),
                const SizedBox(height: 20),
                // 统计面板
                StatsPanel(stats: currentStats),
                const Spacer(),
                // 操作按钮区域
                _buildActionButtons(context, isMeasuring, currentLux, sensorService),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons(
    BuildContext context,
    bool isMeasuring,
    double lux,
    LightSensorService sensorService,
  ) {
    return Column(
      children: [
        // 主按钮 - 开始/停止
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: () async {
              HapticFeedback.mediumImpact();
              if (isMeasuring) {
                await sensorService.stop();
                ref.read(isMeasuringProvider.notifier).state = false;
              } else {
                try {
                  await sensorService.start();
                  ref.read(isMeasuringProvider.notifier).state = true;
                } on SensorPermissionDeniedException {
                  if (mounted) {
                    _showPermissionDeniedDialog();
                  }
                } on SensorNotAvailableException {
                  if (mounted) {
                    _showSensorNotAvailableDialog();
                  }
                } catch (e) {
                  if (mounted) {
                    _showErrorSnackBar('启动失败: $e');
                  }
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: isMeasuring ? AppColors.intense : AppColors.comfortable,
              foregroundColor: AppColors.textPrimary,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isMeasuring ? Icons.stop_rounded : Icons.play_arrow_rounded,
                  size: 28,
                ),
                const SizedBox(width: 8),
                Text(
                  isMeasuring ? '停止测量' : '开始测量',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        // 次要按钮 - 保存
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton(
            onPressed: isMeasuring
                ? () {
                    HapticFeedback.lightImpact();
                    _saveMeasurement(context, lux);
                  }
                : null,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.textPrimary,
              side: BorderSide(
                color: isMeasuring
                    ? AppColors.surfaceLight
                    : AppColors.surfaceLight.withValues(alpha: 0.3),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.save_outlined, size: 20),
                const SizedBox(width: 8),
                Text(
                  '保存记录',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: isMeasuring
                        ? AppTheme.textPrimary
                        : AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildErrorPage() {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('光度计'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: AppColors.intense,
            ),
            const SizedBox(height: 16),
            Text(
              _errorMessage ?? '传感器不可用',
              style: TextStyle(
                fontSize: 18,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _checkSensorAvailability,
              child: Text('重新检测'),
            ),
          ],
        ),
      ),
    );
  }

  void _showPermissionDeniedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          '权限被拒绝',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: Text(
          '需要相机/传感器权限才能测量光照。请在设置中开启权限。',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('取消'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: Text('去设置'),
          ),
        ],
      ),
    );
  }

  void _showSensorNotAvailableDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          '传感器不可用',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: Text(
          '您的设备不支持光线传感器功能。',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('确定'),
          ),
        ],
      ),
    );
  }

  void _saveMeasurement(BuildContext context, double lux) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          '保存测量',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: Text(
          '当前光照值: ${lux.toStringAsFixed(1)} lux',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('取消'),
          ),
          ElevatedButton(
            onPressed: () async {
              final measurement = LightMeasurement(
                luxValue: lux,
                timestamp: DateTime.now(),
              );
              await _repository.save(measurement);
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('已保存'),
                    backgroundColor: AppColors.comfortable,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                );
              }
            },
            child: Text('保存'),
          ),
        ],
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.intense,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
