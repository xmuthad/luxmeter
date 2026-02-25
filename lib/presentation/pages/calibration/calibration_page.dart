import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/local/hive_boxes.dart';
import '../../providers/sensor_provider.dart';

class CalibrationPage extends ConsumerStatefulWidget {
  const CalibrationPage({super.key});

  @override
  ConsumerState<CalibrationPage> createState() => _CalibrationPageState();
}

class _CalibrationPageState extends ConsumerState<CalibrationPage> {
  double _offset = 0.0;
  double _multiplier = 1.0;

  @override
  Widget build(BuildContext context) {
    final luxAsync = ref.watch(luxStreamProvider);
    final isMeasuring = ref.watch(isMeasuringProvider);
    final sensorService = ref.watch(lightSensorServiceProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('校准'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '当前读数',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      luxAsync.when(
                        data: (lux) => '${lux.toStringAsFixed(1)} lux',
                        loading: () => '---',
                        error: (_, __) => '---',
                      ),
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              '校准参数',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildSlider(
              label: '偏移量',
              value: _offset,
              min: -1000,
              max: 1000,
              onChanged: (value) async {
                setState(() => _offset = value);
                await sensorService.setCalibration(
                  offset: _offset,
                  multiplier: _multiplier,
                );
              },
            ),
            const SizedBox(height: 16),
            _buildSlider(
              label: '倍数',
              value: _multiplier,
              min: 0.1,
              max: 5.0,
              onChanged: (value) async {
                setState(() => _multiplier = value);
                await sensorService.setCalibration(
                  offset: _offset,
                  multiplier: _multiplier,
                );
              },
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async {
                  await HiveBoxes.resetCalibration();
                  setState(() {
                    _offset = 0.0;
                    _multiplier = 1.0;
                  });
                  await sensorService.setCalibration(
                    offset: 0.0,
                    multiplier: 1.0,
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('校准已重置')),
                    );
                  }
                },
                icon: const Icon(Icons.restore),
                label: const Text('重置校准'),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              '校准说明',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '1. 使用已知光照强度的标准光源\n'
              '2. 调整偏移量和倍数使读数与标准值一致\n'
              '3. 偏移量用于零点校准\n'
              '4. 倍数用于量程校准',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
                height: 1.5,
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  if (isMeasuring) {
                    await sensorService.stop();
                    ref.read(isMeasuringProvider.notifier).state = false;
                  } else {
                    try {
                      await sensorService.start();
                      ref.read(isMeasuringProvider.notifier).state = true;
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('启动失败: $e')),
                        );
                      }
                    }
                  }
                },
                icon: Icon(isMeasuring ? Icons.stop : Icons.play_arrow),
                label: Text(isMeasuring ? '停止测量' : '开始测量'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isMeasuring ? Colors.red : Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlider({
    required String label,
    required double value,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label),
            Text(
              value.toStringAsFixed(2),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: 100,
          label: value.toStringAsFixed(2),
          onChanged: onChanged,
        ),
      ],
    );
  }
}
