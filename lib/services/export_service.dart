import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../data/models/measurement.dart';

class ExportService {
  static Future<String> exportToCsv(
    List<LightMeasurement> measurements, {
    String? filename,
  }) async {
    final rows = <List<dynamic>>[
      ['ID', '时间', '光照值(lux)', '位置', '备注', '纬度', '经度', '标签'],
    ];

    for (final m in measurements) {
      rows.add([
        m.id,
        m.timestamp.toIso8601String(),
        m.luxValue,
        m.location ?? '',
        m.note ?? '',
        m.latitude ?? '',
        m.longitude ?? '',
        m.tags.join(', '),
      ]);
    }

    final csv = const ListToCsvConverter().convert(rows);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/${filename ?? _generateFilename()}.csv');
    await file.writeAsString(csv);

    return file.path;
  }

  static Future<void> shareFile(String filePath, {String? subject}) async {
    await Share.shareXFiles(
      [XFile(filePath)],
      subject: subject ?? '光照测量数据',
    );
  }

  static String _generateFilename() {
    final now = DateTime.now();
    return 'lux_measurements_${now.year}${now.month}${now.day}_${now.hour}${now.minute}';
  }
}
