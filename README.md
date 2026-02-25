# 光度计 (Luxmeter)

一款使用 Flutter 开发的跨平台光照测量应用，支持 Android 和 iOS 设备。

## 功能特性

- 📊 **实时测光**: 通过手机光线传感器或相机测量环境光照强度（lux）
- 📈 **数据统计**: 显示最大、最小、平均光照值
- 🎯 **场景参考**: 10种常见光照场景对照（月光、室内、阳光等）
- 📜 **历史记录**: 保存测量数据，支持查看和管理
- 📤 **数据导出**: 支持 CSV 格式导出和分享
- 🔧 **校准功能**: 可调整偏移量和倍数进行精度校准
- 🌓 **主题支持**: 支持浅色/深色模式

## 技术架构

- **框架**: Flutter 3.x
- **状态管理**: Riverpod
- **本地存储**: Hive
- **平台通道**: 自定义 MethodChannel + EventChannel
- **架构模式**: Clean Architecture

## 平台支持

| 平台 | 传感器类型 | 实现方式 |
|------|-----------|----------|
| Android | 光线传感器 | SensorManager (Kotlin) |
| iOS | 相机测光 | AVFoundation (Swift) |

## 项目结构

```
lib/
├── core/               # 核心配置（主题、常量）
├── data/               # 数据层（模型、存储、仓库）
├── platform/           # 平台通道实现
├── presentation/       # 表现层（页面、组件、状态管理）
└── services/           # 业务服务层
```

## 编译方法

### 环境要求

- Flutter SDK >= 3.0.0
- Dart SDK >= 3.0.0
- Android SDK (Android 编译)
- Xcode (iOS 编译)

### 安装依赖

```bash
cd luxmeter
flutter pub get
```

### 生成 Hive 适配器

```bash
flutter packages pub run build_runner build --delete-conflicting-outputs
```

### Android 编译

**Debug 版本:**
```bash
flutter build apk --debug
```
输出: `build/app/outputs/flutter-apk/app-debug.apk`

**Release 版本:**
```bash
flutter build apk --release
```
输出: `build/app/outputs/flutter-apk/app-release.apk`

**App Bundle (Google Play 上架):**
```bash
flutter build appbundle --release
```
输出: `build/app/outputs/bundle/release/app-release.aab`

### iOS 编译

**Debug 版本:**
```bash
flutter build ios --debug
```

**Release 版本:**
```bash
flutter build ios --release
```

**导出 IPA:**
```bash
flutter build ipa --release
```
输出: `build/ios/ipa/*.ipa`

### 运行调试

**连接设备运行:**
```bash
flutter run
```

**指定设备运行:**
```bash
flutter run -d <device_id>
```

**热重载调试:**
```bash
flutter run --hot
```

## 权限说明

### Android

在 `android/app/src/main/AndroidManifest.xml` 中已声明:
```xml
<uses-permission android:name="android.permission.HIGH_SAMPLING_RATE_SENSORS" />
```

### iOS

在 `ios/Runner/Info.plist` 中已声明:
```xml
<key>NSCameraUsageDescription</key>
<string>需要使用相机来测量环境光照强度</string>
```

## 常见问题

### 1. 编译失败: CardThemeData 错误

**问题**: `The argument type 'CardTheme' can't be assigned to the parameter type 'CardThemeData?'`

**解决**: 确保使用 `CardThemeData` 而不是 `CardTheme`

### 2. Hive 适配器未生成

**问题**: 运行时报错 `measurement.g.dart` 不存在

**解决**: 执行 `flutter packages pub run build_runner build --delete-conflicting-outputs`

### 3. iOS 编译失败

**问题**: Swift 版本不兼容

**解决**: 在 Xcode 中设置 Swift 版本为 5.0+

## 开发团队

- 开发者: Holger
- 版本: 1.0.0

## 许可证

MIT License
