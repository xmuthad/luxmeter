class LightReference {
  final String name;
  final String description;
  final double minLux;
  final double maxLux;
  final String icon;
  final String recommendation;

  const LightReference({
    required this.name,
    required this.description,
    required this.minLux,
    required this.maxLux,
    required this.icon,
    required this.recommendation,
  });

  bool contains(double lux) => lux >= minLux && lux <= maxLux;
}

class LightReferences {
  static const List<LightReference> references = [
    LightReference(
      name: '极暗',
      description: '月光、星光',
      minLux: 0,
      maxLux: 1,
      icon: '🌙',
      recommendation: '光线过暗，建议开灯',
    ),
    LightReference(
      name: '昏暗',
      description: '黄昏、路灯下',
      minLux: 1,
      maxLux: 50,
      icon: '🌆',
      recommendation: '光线较暗，需要补充照明',
    ),
    LightReference(
      name: '居家',
      description: '客厅、走廊',
      minLux: 50,
      maxLux: 200,
      icon: '🏠',
      recommendation: '适合一般活动',
    ),
    LightReference(
      name: '阅读',
      description: '读书、写字',
      minLux: 200,
      maxLux: 500,
      icon: '📖',
      recommendation: '适合阅读写作',
    ),
    LightReference(
      name: '办公',
      description: '办公室、学习',
      minLux: 300,
      maxLux: 750,
      icon: '💼',
      recommendation: '适合长时间工作',
    ),
    LightReference(
      name: '精细工作',
      description: '手工、绘图',
      minLux: 500,
      maxLux: 1000,
      icon: '✏️',
      recommendation: '适合精细操作',
    ),
    LightReference(
      name: '明亮',
      description: '商场、超市',
      minLux: 750,
      maxLux: 2000,
      icon: '🏪',
      recommendation: '光线充足',
    ),
    LightReference(
      name: '阴天户外',
      description: '阴天室外',
      minLux: 1000,
      maxLux: 10000,
      icon: '☁️',
      recommendation: '自然光充足',
    ),
    LightReference(
      name: '晴天阴影',
      description: '晴天阴影处',
      minLux: 10000,
      maxLux: 25000,
      icon: '⛅',
      recommendation: '光线强烈',
    ),
    LightReference(
      name: '晴天直射',
      description: '阳光直射',
      minLux: 25000,
      maxLux: 100000,
      icon: '☀️',
      recommendation: '光线极强，注意防晒',
    ),
  ];

  static LightReference? getReferenceForLux(double lux) {
    for (final ref in references) {
      if (ref.contains(lux)) return ref;
    }
    return null;
  }

  static String getRecommendation(double lux) {
    final ref = getReferenceForLux(lux);
    return ref?.recommendation ?? '未知光照条件';
  }
}
