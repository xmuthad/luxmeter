import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/measurement.dart';
import '../../../data/repositories/measurement_repository.dart';
import '../../../services/export_service.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final _repository = MeasurementRepository();
  List<LightMeasurement> _measurements = [];

  @override
  void initState() {
    super.initState();
    _loadMeasurements();
  }

  void _loadMeasurements() {
    setState(() {
      _measurements = _repository.getAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Update AppColors based on current theme
    AppColors.isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('历史记录'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: _exportData,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: _clearAll,
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(gradient: AppColors.gradient),
        child: _measurements.isEmpty ? _buildEmptyState() : _buildListView(),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppTheme.surface.withValues(alpha: 0.5),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.history_outlined,
              size: 64,
              color: AppColors.textMuted.withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            '暂无记录',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '开始测量并保存数据',
            style: TextStyle(color: AppColors.textMuted, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildListView() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _measurements.length,
      itemBuilder: (context, index) {
        final m = _measurements[index];
        final color = AppColors.getLuxColor(m.luxValue);
        final dateFormat = DateFormat('MM/dd HH:mm');

        return Dismissible(
          key: Key(m.id),
          direction: DismissDirection.endToStart,
          background: Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: AppColors.intense,
              borderRadius: BorderRadius.circular(16),
            ),
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            child: const Icon(Icons.delete_outline, color: Colors.white),
          ),
          onDismissed: (_) async {
            await _repository.delete(m.id);
            _loadMeasurements();
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.surfaceLight.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              leading: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color, color.withValues(alpha: 0.7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    m.luxValue >= 1000
                        ? '${(m.luxValue / 1000).toStringAsFixed(1)}k'
                        : m.luxValue.toStringAsFixed(0),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Roboto Mono',
                    ),
                  ),
                ),
              ),
              title: Text(
                '${m.luxValue.toStringAsFixed(1)} lux',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Roboto Mono',
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(
                    dateFormat.format(m.timestamp),
                    style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                  ),
                  if (m.note != null && m.note!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      m.note!,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
              trailing: IconButton(
                icon: Icon(Icons.share_outlined, color: AppColors.textMuted),
                onPressed: () => _shareSingle(m),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _exportData() async {
    if (_measurements.isEmpty) {
      _showSnackBar('没有数据可导出');
      return;
    }
    final path = await ExportService.exportToCsv(_measurements);
    await ExportService.shareFile(path);
  }

  Future<void> _shareSingle(LightMeasurement m) async {
    final path = await ExportService.exportToCsv([m]);
    await ExportService.shareFile(path);
  }

  void _clearAll() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('清空记录', style: TextStyle(color: AppColors.textPrimary)),
        content: Text(
          '确定要删除所有记录吗？此操作不可恢复。',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () async {
              await _repository.clear();
              if (context.mounted) {
                Navigator.pop(context);
                _loadMeasurements();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.intense,
              foregroundColor: Colors.white,
            ),
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.surface,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
