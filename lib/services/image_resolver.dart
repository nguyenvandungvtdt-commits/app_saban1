import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';

class ImageResolver {
  // Các key và tiền tố liên quan đến ảnh
  static const Set<String> _exactImageKeys = {
    'saved_connect_bg',
    'last_cloud_connect_bg',
    'saved_overview_image',
    'master_overview_image',
    'saved_building_overview_image',
  };

  static const List<String> _imagePrefixes = [
    'is_custom_',
    'custom_path_',
    'saved_building_image_',
    'saved_tower_image_',
    'saved_floor_image_',
    'custom_room_layout_',
    'custom_type_layout_',
  ];

  // Lấy đường dẫn ảnh đang được sử dụng
  static Future<String> getActiveImagePath({
    required String projectId,
    required String imageKey,
    required String cloudUrl,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final isCustomKey = 'is_custom_${projectId}_$imageKey';
    final customPathKey = 'custom_path_${projectId}_$imageKey';

    final bool isCustom = prefs.getBool(isCustomKey) ?? false;
    final String? customPath = prefs.getString(customPathKey);

    if (isCustom && customPath != null && customPath.isNotEmpty) {
      final cleanPath = customPath.replaceAll('file://', '');

      if (customPath.startsWith('http') ||
          File(cleanPath).existsSync()) {
        return customPath;
      }
    }

    return cloudUrl;
  }

  // Hàm tương thích với các vị trí gọi cũ
  static Future<String> resolveImagePath({
    required String projectId,
    required String imageKey,
    required String defaultCloudUrl,
  }) async {
    return getActiveImagePath(
      projectId: projectId,
      imageKey: imageKey,
      cloudUrl: defaultCloudUrl,
    );
  }

  // Lưu ảnh tùy chỉnh
  static Future<void> saveCustomImage({
    required String projectId,
    required String imageKey,
    required String newFilePath,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(
      'is_custom_${projectId}_$imageKey',
      true,
    );

    await prefs.setString(
      'custom_path_${projectId}_$imageKey',
      newFilePath,
    );
  }

  // Khôi phục ảnh mặc định trên cloud
  static Future<void> resetToCloudImage({
    required String projectId,
    required String imageKey,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('is_custom_${projectId}_$imageKey');
    await prefs.remove('custom_path_${projectId}_$imageKey');
  }

  // Dọn các key ảnh có đường dẫn file không còn tồn tại
  static Future<int> cleanMissingImageKeys() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().toList();

    int removedCount = 0;

    for (final key in keys) {
      final isTargetImageKey =
          _exactImageKeys.contains(key) ||
          _imagePrefixes.any((prefix) => key.startsWith(prefix));

      if (!isTargetImageKey) continue;

      final val = prefs.get(key);

      if (val is! String || val.isEmpty) continue;

      // Không kiểm tra asset và ảnh mạng như file cục bộ
      if (val.startsWith('assets/') || val.startsWith('http')) {
        continue;
      }

      final cleanPath = val.replaceAll('file://', '');

      if (!File(cleanPath).existsSync()) {
        await prefs.remove(key);

        // Nếu mất đường dẫn ảnh tùy chỉnh,
        // xóa luôn cờ đánh dấu ảnh tùy chỉnh.
        if (key.startsWith('custom_path_')) {
          final boolKey =
              key.replaceFirst('custom_path_', 'is_custom_');

          await prefs.remove(boolKey);
        }

        removedCount++;
      }
    }

    return removedCount;
  }
}
