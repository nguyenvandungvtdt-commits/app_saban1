import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io'; // 🟢 Cần thiết để sử dụng File(path).existsSync()
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/dynamic_image.dart';
import '../widgets/interactive_image_viewer.dart';
import 'package:path_provider/path_provider.dart';
class RoomsListScreen extends StatefulWidget {
  final Map<String, dynamic>? configData;
  final String floorName;
  final String? buildingName; // 🟢 THÊM DÒNG NÀY (Định danh tòa nhà để ghép key SharedPreferences)
  final List<dynamic> rooms;
  final Map<int, bool> ledStates;
  final Function(List<int> leds, bool state) onToggleLeds;
  final bool Function(List<int> leds) isAnyLedOn;
  final String? roomImageConfig;
  final String currentLang; // 🟢 Thêm thuộc tính lưu ngôn ngữ
  // final void Function(double val, {bool sendToEsp})? onBrightnessChanged;
  final void Function(double val, {bool sendToEsp, bool isTemporary})? onBrightnessChanged;
  const RoomsListScreen({
    super.key,
    required this.floorName,
    this.buildingName, // 🟢 THÊM DÒNG NÀY
    required this.rooms,
    required this.ledStates,
    required this.onToggleLeds,
    required this.isAnyLedOn,
    this.roomImageConfig,
    this.configData,
    this.onBrightnessChanged,
    this.currentLang = 'vi', // 🟢 Mặc định tiếng Việt nếu không truyền
    
  });
  @override
  State<RoomsListScreen> createState() => _RoomsListScreenState();
}

class _RoomsListScreenState extends State<RoomsListScreen>
    with SingleTickerProviderStateMixin {
  final ImagePicker _imagePicker = ImagePicker(); // 👈 THÊM DÒNG NÀY
  final TransformationController _transformationController =
      TransformationController();
  late AnimationController _animationController;
  Animation<Matrix4>? _animation;
  String _getCategoryStorageKey(String categoryKey) {
    // CHỈ lưu prefix cố định + categoryKey (Rất quan trọng: Không ghép thêm widget.buildingName hay towerName)
    return 'custom_room_layout_$categoryKey';
  }

  String?
  _activeRoomTitle; // 🟢 Để null mặc định để khi mở màn hình sẽ hiện Ảnh Tầng
  int? _activeRoomLedIdx; // 👈 THÊM DÒNG NÀY
  String? _currentRoomImageUrl; // 🟢 THÊM DÒNG NÀY VÀO ĐÂY
  void _resetZoomAndExecute(VoidCallback action) {
    if (_transformationController.value != Matrix4.identity()) {
      setState(() {
        _transformationController.value = Matrix4.identity();
      });
      Future.delayed(const Duration(milliseconds: 150), action);
    } else {
      action();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _transformationController.dispose();
    super.dispose();
  }

  String removeVietnameseDiacritics(String str) {
    var withDiacritics =
        'àáảãạâầấẩẫậăằắẳẵặèéẻẽẹêềếểễệìíỉĩịòóỏõọôồốổỗộơờớởỡợùúủũụưừứửữựỳýỷỹỵđ';
    var withoutDiacritics =
        'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd';
    String result = str;
    for (int i = 0; i < withDiacritics.length; i++) {
      result = result.replaceAll(withDiacritics[i], withoutDiacritics[i]);
      result = result.replaceAll(
        withDiacritics[i].toUpperCase(),
        withoutDiacritics[i].toUpperCase(),
      );
    }
    return result;
  }

  bool get _isEn => widget.currentLang == 'en';
  String _currentFloorName = '';
  String? _overrideFloorImagePath;
  String get _effectiveFloorPath =>
    (_overrideFloorImagePath != null && _overrideFloorImagePath!.isNotEmpty)
        ? _overrideFloorImagePath!
        : (widget.roomImageConfig ?? 'assets/images/default_floor.jpg');
  Map<String, String> _overrideRoomLayouts = {};
  // final ImagePicker _imagePicker = ImagePicker();
  @override
  void initState() {
    super.initState();
    _animationController =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 250),
        )..addListener(() {
          if (_animation != null) {
            _transformationController.value = _animation!.value;
          }
        });
    _currentFloorName = widget.floorName;
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _loadLocalImageOverrides();
  }

  // String _getStorageKey(String floorTitle) {
  //   String bName = widget.buildingName ?? '';
  //   // return 'saved_floor_image_${bName}_$floorTitle';
  //   final String key = 'saved_floor_image_${bName}_${widget.floorName}'; // ví dụ biến kết quả của bạn
  //   return key;
  // }
  String _getStorageKey(String floorTitle) {
  String bName = (widget.buildingName ?? '').trim();
  String cleanFloorTitle = floorTitle.trim();
  if (cleanFloorTitle.contains(' - ')) {
    List<String> parts = cleanFloorTitle.split(' - ');
    if (bName.isEmpty) {
      bName = parts[0].trim();
    }
    cleanFloorTitle = parts[1].trim();
  }
  return 'saved_floor_image_${bName}_$cleanFloorTitle';
}
Future<String> _persistPickedImage(String sourcePath, String prefix) async {
    try {
      final File sourceFile = File(sourcePath);
      if (!sourceFile.existsSync()) return sourcePath;
      final Directory appDocDir = await getApplicationDocumentsDirectory();
      final String ext = sourcePath.contains('.')
          ? sourcePath.substring(sourcePath.lastIndexOf('.'))
          : '.jpg';
      final String safePrefix =
          prefix.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
      final String destPath =
          '${appDocDir.path}/${safePrefix}_${DateTime.now().millisecondsSinceEpoch}$ext';
      final File copied = await sourceFile.copy(destPath);
      return copied.path;
    } catch (e) {
      return sourcePath;
    }
  }

  // 🟢 1. BÓC TÁCH LOẠI PHÒNG TỰ ĐỘNG TỪ FLAT_ROOMS (BỎ QUA NHÓM TỔNG MÃ 1000)
  List<String> getDynamicRoomTypes(Map<String, dynamic>? configData) {
    Set<String> categorySet = {};

    if (configData != null && configData.containsKey('flat_rooms')) {
      List<dynamic> flatRooms = configData['flat_rooms'] ?? [];
      for (var item in flatRooms) {
        if (item is List && item.length >= 6) {
          String roomName = item[2].toString().trim();
          String roomTypeCode = item[3].toString().trim();
          String description = item[5].toString().trim();

          // Bỏ qua nhóm tổng chung (master_filter_type == 1000, VD: THƯƠNG MẠI)
          if (roomTypeCode == '1000') {
            continue;
          }

          String category = _extractCategoryFromInfo(roomName, description);
          if (category.isNotEmpty) {
            categorySet.add(category);
          }
        }
      }
    }

    List<String> resultList = categorySet.toList();
    if (resultList.isEmpty) {
      resultList = [_isEn ? 'All Rooms' : 'Tất cả phòng'];
    }
    return resultList;
  }

  String _extractCategoryFromInfo(String roomName, String description) {
    String rName = roomName.trim();
    String desc = description.trim();
    if (rName.isEmpty) return '';

    bool isStandardAptCode = RegExp(
      r'^[A-Z]{1,2}\d+',
      caseSensitive: false,
    ).hasMatch(rName);

    // 1. Phòng/Tiện ích có hậu tố định danh vị trí (VD: "Penthouse-C1901" -> "Penthouse", "CO-WORKING-AB" -> "CO-WORKING")
    if (!isStandardAptCode) {
      int lastSepIdx = rName.lastIndexOf(RegExp(r'[_-]'));
      if (lastSepIdx > 0) {
        String prefix = rName.substring(0, lastSepIdx).trim();
        String suffix = rName.substring(lastSepIdx + 1).trim();
        bool isValidSuffix = RegExp(
          r'^[A-Z0-9]{1,6}$',
          caseSensitive: false,
        ).hasMatch(suffix);

        if (prefix.isNotEmpty &&
            !RegExp(r'^\d+$').hasMatch(prefix) &&
            isValidSuffix) {
          return prefix;
        }
      }
    }

    // 2. Căn hộ chuẩn (A301_2BR, B402...) -> Lấy loại căn từ Description trước dấu '|'
    if (isStandardAptCode && desc.contains('|')) {
      String firstPart = desc.split('|').first.trim();
      if (firstPart.isNotEmpty) {
        return firstPart;
      }
    }

    // 3. Tiện ích cụ thể đứng độc lập (không phải mã căn A301, và đã qua bộ lọc roomTypeCode != '1000')
    // VD: "ONSEN", "BEAUTYSALON", "GYM-SHCĐ", "SHOPHOUSE"
    if (!isStandardAptCode) {
      return rName;
    }

    return '';
  }

  // 🟢 2. TỰ ĐỘNG TÌM LẠI DESCRIPTION TỪ FLAT_ROOMS NẾU ROOM OBJECT TRUYỀN VÀO BỊ THIẾU
  String _resolveRoomDescription(
    String roomName,
    String currentDesc,
    Map<String, dynamic>? configData,
  ) {
    if (currentDesc.trim().isNotEmpty) return currentDesc.trim();
    if (configData != null && configData['flat_rooms'] is List) {
      final List<dynamic> flatRooms = configData['flat_rooms'];
      final String target = roomName.trim().toLowerCase();
      for (var item in flatRooms) {
        if (item is List && item.length >= 6) {
          if (item[2].toString().trim().toLowerCase() == target) {
            return item[5].toString().trim();
          }
        }
      }
    }
    return '';
  }

  // 🟢 3. TRA CỨU ĐƯỜNG DẪN ẢNH PHÒNG TỐI ƯU
  String getRoomLayoutPath(
    String roomName,
    String description,
    Map<String, dynamic>? configData,
    String defaultRoomPath,
  ) {
    // 1. ƯU TIÊN 1: Tìm chính xác theo tên phòng lẻ (nếu có đổi riêng ở Tab 2)
    if (_overrideRoomLayouts.containsKey(roomName)) {
      String path = _overrideRoomLayouts[roomName]!;
      if (path.isNotEmpty && File(path).existsSync()) {
        return path;
      }
    }

    // 2. Bổ sung lại description từ flat_rooms nếu roomObj truyền từ màn hình tầng không mang theo description
    String fullDesc = _resolveRoomDescription(
      roomName,
      description,
      configData,
    );

    // 3. Bóc tách Category (VD: A301_2BR + fullDesc -> "Căn hộ 2 Phòng ngủ")
    String categoryKey = _extractCategoryFromInfo(roomName, fullDesc);

    if (categoryKey.isNotEmpty) {
      if (_overrideRoomLayouts.containsKey(categoryKey)) {
        String path = _overrideRoomLayouts[categoryKey]!;
        if (path.isNotEmpty && File(path).existsSync()) {
          return path;
        }
      }

      for (String key in _overrideRoomLayouts.keys) {
        if (key.toLowerCase().contains(categoryKey.toLowerCase()) ||
            categoryKey.toLowerCase().contains(key.toLowerCase())) {
          String path = _overrideRoomLayouts[key]!;
          if (path.isNotEmpty && File(path).existsSync()) {
            return path;
          }
        }
      }
    }

    return defaultRoomPath;
  }

  // 🟢 3. DIALOG BẤM NÚT MENU 3 GẠCH CHO PHÉP ĐỔI ẢNH THEO LOẠI CĂN HOẶC PHÒNG LẺ
  void _showQuickEditRoomDialog(BuildContext context) {
    final List<String> dynamicRoomTypes = getDynamicRoomTypes(
      widget.configData,
    );

    showDialog(
      context: context,
      builder: (dialogContext) {
        return DefaultTabController(
          length: 2,
          child: StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                title: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.collections_bookmark_rounded,
                          color: Color(0xFF0369A1),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _isEn ? 'Manage Room Images' : 'Quản Lý Ảnh Căn Hộ',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TabBar(
                      labelColor: const Color(0xFF0284C7),
                      unselectedLabelColor: Colors.grey,
                      indicatorColor: const Color(0xFF0284C7),
                      tabs: [
                        Tab(
                          icon: const Icon(Icons.category_rounded, size: 20),
                          text: _isEn ? 'By Type' : 'Theo Loại Căn',
                        ),
                        Tab(
                          icon: const Icon(
                            Icons.format_list_bulleted_rounded,
                            size: 20,
                          ),
                          text: _isEn ? 'All Rooms' : 'Tất Cả Phòng',
                        ),
                      ],
                    ),
                  ],
                ),
                content: SizedBox(
                  width: double.maxFinite,
                  height: 390,
                  child: TabBarView(
                    children: [
                      // =========================================================================
                      // TAB 1: THAY ĐỔI ẢNH THEO LOẠI CĂN / TIỆN ÍCH DÙNG CHUNG
                      // =========================================================================
                      ListView.separated(
                        itemCount: dynamicRoomTypes.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (ctx, index) {
                          String typeKey = dynamicRoomTypes[index];
                          String defaultRoomPath =
                              widget.roomImageConfig ??
                              'assets/images/default_room.jpg';

                          // Gọi getRoomLayoutPath đúng 4 tham số
                          String imgPath = getRoomLayoutPath(
                            typeKey, // 1. roomName (String)
                            '', // 2. description (String - để rỗng vì typeKey đã là tên loại căn)
                            widget.configData, // 3. configData (Map<String, dynamic>?)
                            defaultRoomPath, // 4. defaultRoomPath (String)
                          );

                          return ListTile(
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: Container(
                                width: 50,
                                height: 40,
                                color: Colors.black12,
                                child: imgPath.startsWith('assets/')
                                    ? Image.asset(imgPath, fit: BoxFit.cover)
                                    : Image.file(
                                        File(imgPath),
                                        fit: BoxFit.cover,
                                      ),
                              ),
                            ),
                            title: Text(
                              typeKey,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            subtitle: const Text(
                              'Đổi ảnh cho tất cả vị trí cùng loại này',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.grey,
                              ),
                            ),
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.photo_library,
                                color: Color(0xFF0284C7),
                                size: 22,
                              ),
                              tooltip: 'Đổi ảnh loại căn',
onPressed: () async {
                                final XFile? image = await _imagePicker
                                    .pickImage(
                                      source: ImageSource.gallery,
                                      imageQuality: 85,
                                    );
                                if (image != null) {
                                  final prefs =
                                      await SharedPreferences.getInstance();
                                  final String savedPath =
                                      await _persistPickedImage(
                                        image.path,
                                        'room_type_$typeKey',
                                      );

                                  String storageKey = _getCategoryStorageKey(
                                    typeKey,
                                  );
                                  await prefs.setString(storageKey, savedPath);

                                  // Xóa mọi key phòng lẻ cũ cùng loại để đồng bộ 100%
                                  final List<String> keysToRemove = [];
                                  for (String k in _overrideRoomLayouts.keys) {
                                    if (k == typeKey) continue;
                                    String desc = _resolveRoomDescription(
                                      k,
                                      '',
                                      widget.configData,
                                    );
                                    if (_extractCategoryFromInfo(k, desc)
                                            .toLowerCase() ==
                                        typeKey.toLowerCase()) {
                                      keysToRemove.add(k);
                                    }
                                  }
                                  for (String k in keysToRemove) {
                                    await prefs.remove(
                                      _getCategoryStorageKey(k),
                                    );
                                    _overrideRoomLayouts.remove(k);
                                  }


                                  imageCache.clear();
                                  imageCache.clearLiveImages();

                                  if (mounted) {
                                    setState(() {
                                      _overrideRoomLayouts[typeKey] = savedPath;
                                      if (_activeRoomTitle != null) {
                                        String activeDesc =
                                            _resolveRoomDescription(
                                              _activeRoomTitle!,
                                              '',
                                              widget.configData,
                                            );
                                        if (_extractCategoryFromInfo(
                                                  _activeRoomTitle!,
                                                  activeDesc,
                                                ).toLowerCase() ==
                                            typeKey.toLowerCase()) {
                                          _currentRoomImageUrl = savedPath;
                                        }
                                      }
                                    });
                                  }
                                  setDialogState(() {});
                                }
                              },
                            ),
                          );
                        },
                      ),

                      // =========================================================================
                      // TAB 2: DANH SÁCH CHI TIẾT TỪNG PHÒNG LẺ
                      // =========================================================================
                      ListView.separated(
                        itemCount: widget.rooms.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (ctx, index) {
                          final room = widget.rooms[index];

                          // Bóc tách tên và description chuẩn của từng phòng lẻ
                          String rName =
                              room['room_number'] ??
                              room['name'] ??
                              room['roomName'] ??
                              'Phòng ${index + 1}';
                          String rDesc = room['description'] ?? '';
                          String defaultRoomPath =
                              widget.roomImageConfig ??
                              'assets/images/default_room.jpg';

                          // Tra cứu ảnh hiển thị cho chính phòng lẻ này với 4 tham số chuẩn
                          String imgPath = getRoomLayoutPath(
                            rName, // 1. roomName (String)
                            rDesc, // 2. description (String)
                            widget.configData, // 3. configData (Map<String, dynamic>?)
                            defaultRoomPath, // 4. defaultRoomPath (String)
                          );

                          return ListTile(
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: Container(
                                width: 50,
                                height: 40,
                                color: Colors.black12,
                                child: imgPath.startsWith('assets/')
                                    ? Image.asset(imgPath, fit: BoxFit.cover)
                                    : Image.file(
                                        File(imgPath),
                                        fit: BoxFit.cover,
                                      ),
                              ),
                            ),
                            title: Text(
                              rName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            subtitle: Text(
                              rDesc.isNotEmpty ? rDesc : 'Ảnh riêng phòng lẻ',
                              style: const TextStyle(
                                fontSize: 10,
                                color: Colors.grey,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.photo_library,
                                color: Color(0xFF0284C7),
                                size: 20,
                              ),
                              tooltip: 'Đổi ảnh riêng phòng này',
onPressed: () async {
                                final XFile? image = await _imagePicker
                                    .pickImage(
                                      source: ImageSource.gallery,
                                      imageQuality: 85,
                                    );
                                if (image != null) {
                                  final prefs =
                                      await SharedPreferences.getInstance();
                                  String fullDesc = _resolveRoomDescription(
                                    rName,
                                    rDesc,
                                    widget.configData,
                                  );
                                  String categoryKey =
                                      _extractCategoryFromInfo(rName, fullDesc);
                                  String targetKey = categoryKey.isNotEmpty
                                      ? categoryKey
                                      : rName;

                                  final String savedPath =
                                      await _persistPickedImage(
                                        image.path,
                                        'room_$targetKey',
                                      );
                                  String storageKey = _getCategoryStorageKey(
                                    targetKey,
                                  );
                                  await prefs.setString(storageKey, savedPath);

                                  // Xóa key lẻ cũ của rName nếu trước đó từng lưu riêng
                                  if (targetKey != rName) {
                                    await prefs.remove(
                                      _getCategoryStorageKey(rName),
                                    );
                                    _overrideRoomLayouts.remove(rName);
                                  }


                                  imageCache.clear();
                                  imageCache.clearLiveImages();

                                  if (mounted) {
                                    setState(() {
                                      _overrideRoomLayouts[targetKey] =
                                          savedPath;
                                      if (_activeRoomTitle != null) {
                                        String activeDesc =
                                            _resolveRoomDescription(
                                              _activeRoomTitle!,
                                              '',
                                              widget.configData,
                                            );
                                        String activeCat =
                                            _extractCategoryFromInfo(
                                              _activeRoomTitle!,
                                              activeDesc,
                                            );
                                        if (_activeRoomTitle == rName ||
                                            (categoryKey.isNotEmpty &&
                                                activeCat.toLowerCase() ==
                                                    categoryKey
                                                        .toLowerCase())) {
                                          _currentRoomImageUrl = savedPath;
                                        }
                                      }
                                    });
                                  }
                                  setDialogState(() {});
                                }
                              },
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                    },
                    child: Text(_isEn ? 'Close' : 'Đóng'),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Future<void> _loadLocalImageOverrides() async {
    final prefs = await SharedPreferences.getInstance();
    String fName = widget.floorName;
    String floorKey = _getStorageKey(fName);
    String? savedFloorImg = prefs.getString(floorKey);

    String activeFloorImagePath =
        (savedFloorImg != null && savedFloorImg.isNotEmpty)
        ? savedFloorImg
        : (widget.roomImageConfig ?? 'assets/images/default_floor.jpg');

    Map<String, String> loadedRoomLayouts = {};

    // 🟢 1. Nạp ảnh cho các Loại Căn Động trước
    List<String> roomTypes = getDynamicRoomTypes(widget.configData);
    for (String typeKey in roomTypes) {
      String categoryStorageKey = _getCategoryStorageKey(typeKey);
      String? savedCategoryImg = prefs.getString(categoryStorageKey);
      if (savedCategoryImg != null && savedCategoryImg.isNotEmpty) {
        loadedRoomLayouts[typeKey] = savedCategoryImg;
      }
    }

    // 🟢 2. Nạp ảnh cho từng Căn Hộ lẻ (nếu có override riêng)
    for (var r in widget.rooms) {
      String rName = r is List
          ? r[2].toString().trim()
          : (r['room_number'] ?? r['name'] ?? '').toString().trim();
      if (rName.isNotEmpty) {
        String roomKey = _getCategoryStorageKey(rName);
        String? savedRoomImg = prefs.getString(roomKey);
        if (savedRoomImg != null && savedRoomImg.isNotEmpty) {
          loadedRoomLayouts[rName] = savedRoomImg;
        }
      }
    }
  
    if (mounted) {
      setState(() {
        _overrideFloorImagePath = activeFloorImagePath;
        _overrideRoomLayouts = loadedRoomLayouts;
        _currentRoomImageUrl = activeFloorImagePath;
      });
    }
  }

  @override
  void didUpdateWidget(covariant RoomsListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.configData != oldWidget.configData &&
        widget.configData != null &&
        widget.configData!.containsKey('room_layouts')) {
      setState(() {
      });
    }
  }

  Map<String, String> _getRoomInfoDetails(
    String roomName,
    Map<String, dynamic>? configData,
  ) {
    String cleanName = roomName.trim().toUpperCase();
    Map<String, dynamic> customInfos = configData?['custom_room_info'] ?? {};
    if (customInfos.containsKey(roomName)) {
      var info = customInfos[roomName];
      return {
        'Area': info['area'] ?? '68.5 m²',
        'Type': info['type'] ?? '2 Bedroom',
        'Balcony': info['balcony'] ?? 'South-East',
        'Status': info['status'] ?? 'Available',
      };
    }
    if (cleanName.contains('2BR') || cleanName.contains('2PN')) {
      return {
        'Area': '65 - 72 m²',
        'Type': '2 Bedrooms + 2 WC',
        'View': 'City & Swimming Pool View',
      };
    }
    if (cleanName.contains('3BR') || cleanName.contains('3PN')) {
      return {
        'Area': '88 - 105 m²',
        'Type': '3 Bedrooms + 2 WC',
        'View': 'River & Park View',
      };
    }
    if (cleanName.contains('SHOPHOUSE') || cleanName.contains('SHOUSE')) {
      return {
        'Area': '120 - 180 m²',
        'Type': 'Duplex Commercial Shophouse',
        'View': 'Main Street Frontage',
      };
    }
    return {
      'Area': 'Public Amenity',
      'Type': 'Shared Facility',
      'Access': '24/7 Residents Only',
    };
  }
  void _handleRoomTap(String roomName, int ledIdx, dynamic roomObj) {
    // 1. Đảo trạng thái LED & đồng bộ qua MasterControlScreen
    bool isOn = widget.isAnyLedOn([ledIdx]);
    bool newState = !isOn;
    widget.onToggleLeds([ledIdx], newState);
    if (newState) {
    widget.onBrightnessChanged?.call(100.0, isTemporary: true);
  } else {
    // Kiểm tra xem còn phòng nào khác trong tầng đang bật không
    bool anyOtherRoomOn = widget.rooms.any((r) {
      int idx = int.tryParse('${r['led_index'] ?? r['hardwareIndex'] ?? 0}') ?? 0;
      return widget.isAnyLedOn([idx]);
    });
    if (!anyOtherRoomOn) {
      widget.onBrightnessChanged?.call(-1, isTemporary: true);
    }
  }

    // 2. Xác định các đường dẫn ảnh Fallback chuẩn
    // String defaultFloorPath =
    //     _overrideFloorImagePath ?? 'assets/images/default_floor.jpg';
    // String defaultRoomPath =
    //     widget.roomImageConfig ?? 'assets/images/default_room.jpg';
    // 2. Xác định các đường dẫn ảnh Fallback chuẩn
  String defaultFloorPath =
      (_overrideFloorImagePath != null && _overrideFloorImagePath!.isNotEmpty)
          ? _overrideFloorImagePath!
          : (widget.roomImageConfig ?? 'assets/images/default_floor.jpg');
  String defaultRoomPath =
      widget.roomImageConfig ?? 'assets/images/default_room.jpg';

    // 3. Bóc tách mô tả căn hộ từ roomObj
    String description = '';
    if (roomObj is Map<String, dynamic>) {
      description = roomObj['description']?.toString() ?? '';
    } else if (roomObj is List && roomObj.length > 5) {
      description = roomObj[5]?.toString() ?? '';
    }

    // 4. Tính toán đường dẫn ảnh render (ON: ảnh mặt bằng căn | OFF: ảnh mặt bằng tầng)
    String finalPath = newState
        ? getRoomLayoutPath(
            roomName,
            description,
            widget.configData,
            defaultRoomPath,
          )
        : defaultFloorPath;

    // 5. Cập nhật Giao diện
    if (mounted) {
      setState(() {
        _activeRoomTitle = newState ? roomName : null;
        _activeRoomLedIdx = newState ? ledIdx : null; // 👈 THÊM DÒNG NÀY
        _currentRoomImageUrl = finalPath;
      });
    }
  }

  List<List<dynamic>> _chunkRooms(List<dynamic> list, int itemsPerRow) {
    List<List<dynamic>> chunks = [];
    for (int i = 0; i < list.length; i += itemsPerRow) {
      int end = (i + itemsPerRow < list.length) ? i + itemsPerRow : list.length;
      chunks.add(list.sublist(i, end));
    }
    return chunks;
  }

  @override
  Widget build(BuildContext context) {
    Map<String, dynamic>? configMap = widget.configData;
    final bool showRoomInfo = configMap?['settings']?['show_room_info'] ?? true;
    String defaultFloorPath =
        widget.roomImageConfig ?? 'assets/images/room.jpg';
    String activeFloorPath =
        (_overrideFloorImagePath != null && _overrideFloorImagePath!.isNotEmpty)
        ? _overrideFloorImagePath!
        : defaultFloorPath;
    final String currentImagePath =
        (_currentRoomImageUrl != null && _currentRoomImageUrl!.isNotEmpty)
        ? _currentRoomImageUrl!
        : activeFloorPath;
    Map<String, String>? activeRoomInfo = _activeRoomTitle != null
        ? _getRoomInfoDetails(_activeRoomTitle!, configMap)
        : null;
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: DynamicImage(
              imagePath: currentImagePath,
              fit: BoxFit.cover,
              fallbackAsset: 'assets/images/room.jpg',
            ),
          ),
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color(0xFFF0F9FF).withValues(alpha: 0.88),
                      const Color(0xFFE0F2FE).withValues(alpha: 0.82),
                      const Color(0xFFF8FAFC).withValues(alpha: 0.92),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                double screenWidth = constraints.maxWidth;
                bool isPhone = screenWidth < 600;
                return Column(
                  children: [
                    _buildTopBar(context, activeFloorPath),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isPhone ? 12.0 : 16.0,
                          vertical: isPhone ? 4.0 : 8.0,
                        ),
                        child: Center(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            child: GestureDetector(
                              key: ValueKey(
                                'gesture_room_${_activeRoomTitle}_$currentImagePath',
                              ),
                              behavior: HitTestBehavior.opaque,
                              onHorizontalDragStart: (details) {},
                              onHorizontalDragUpdate: (details) {},
                              onHorizontalDragEnd: (details) {
                                double velocity = details.primaryVelocity ?? 0;
                                if (velocity > 150) {
                                  if (Navigator.canPop(context)) {
                                    _resetZoomAndExecute(() {
                                      // Navigator.pop(context);
                        
                                      widget.onBrightnessChanged?.call(-1, isTemporary: true);
    Navigator.pop(context);
                                    });
                                  }
                                }
                              },
                              child: Container(
                                key: ValueKey(
                                  '${_activeRoomTitle}_$currentImagePath',
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF0284C7)
                                          .withValues(alpha: 0.22),
                                      blurRadius: 24,
                                      spreadRadius: 1,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(20),
                                  child: Stack(
                                    children: [
                                      InteractiveImageViewer(
                                        key: ValueKey(
                                          'img_${_activeRoomTitle}_$currentImagePath',
                                        ),
                                        imagePath: currentImagePath,
                                        borderRadius: 20.0,
                                      ),
                                      if (_activeRoomTitle != null &&
                                          activeRoomInfo != null &&
                                          showRoomInfo)
                                        Positioned(
                                          top: 12,
                                          left: 12,
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              14,
                                            ),
                                            child: BackdropFilter(
                                              filter: ImageFilter.blur(
                                                sigmaX: 12,
                                                sigmaY: 12,
                                              ),
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 14,
                                                      vertical: 10,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: Colors.black
                                                      .withValues(alpha: 0.55),
                                                  borderRadius:
                                                      BorderRadius.circular(14),
                                                  border: Border.all(
                                                    color: Colors.white
                                                        .withValues(
                                                          alpha: 0.25,
                                                        ),
                                                    width: 1,
                                                  ),
                                                ),
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Row(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        const Icon(
                                                          Icons.sensor_door,
                                                          color: Color(
                                                            0xFF38BDF8,
                                                          ),
                                                          size: 16,
                                                        ),
                                                        const SizedBox(
                                                          width: 6,
                                                        ),
                                                        Text(
                                                          _activeRoomTitle!,
                                                          style:
                                                              const TextStyle(
                                                                color: Colors
                                                                    .white,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                fontSize: 13,
                                                              ),
                                                        ),
                                                      ],
                                                    ),
                                                    const SizedBox(height: 6),
                                                    ...activeRoomInfo.entries.map(
                                                      (e) => Padding(
                                                        padding:
                                                            const EdgeInsets.only(
                                                              top: 2.0,
                                                            ),
                                                        child: Text(
                                                          '• ${e.key.toUpperCase()}: ${e.value}',
                                                          style: TextStyle(
                                                            color: Colors.white
                                                                .withValues(
                                                                  alpha: 0.88,
                                                                ),
                                                            fontSize: 10.5,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(isPhone ? 8.0 : 12.0),
                      child: _buildAdaptiveRoomPanel(context, isPhone),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, String defaultFloorPath) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.white.withValues(alpha: 0.85),
            child: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new,
                color: Color(0xFF0369A1),
                size: 18,
              ),
              // onPressed: () => Navigator.pop(context),
              onPressed: () {
  widget.onBrightnessChanged?.call(-1.0, isTemporary: true);
  Navigator.pop(context);
},
            ),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            backgroundColor: Colors.white.withValues(alpha: 0.85),
            child: IconButton(
              tooltip: _isEn ? 'Manage Room Images' : 'Quản lý ảnh các căn hộ',
              icon: const Icon(
                Icons.edit_note_rounded,
                color: Color(0xFF0369A1),
                size: 22,
              ),
              onPressed: () => _showQuickEditRoomDialog(
                context,
              ), // 🟢 Gọi Dialog Menu 3 gạch
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactRoomButton(dynamic room, bool isPhone) {
    int ledIdx =
        int.tryParse('${room['led_index'] ?? room['hardwareIndex'] ?? 0}') ?? 0;
    bool isOn = widget.isAnyLedOn([ledIdx]);
    String roomName = room['room_number'] ?? room['name'] ?? 'Room';
    // final bool isSelected =
    //     _activeRoomTitle?.toLowerCase() == roomName.toLowerCase();
    final bool isSelected =
        _activeRoomTitle?.toLowerCase() == roomName.toLowerCase() &&
        _activeRoomLedIdx == ledIdx;
    return InkWell(
      onTap: () => _handleRoomTap(roomName, ledIdx, room),
      // onDoubleTap: () => _handleRoomTap(roomName, ledIdx, room),
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(
          horizontal: isPhone ? 2 : 8,
          vertical: isPhone ? 6 : 8,
        ),
        decoration: BoxDecoration(
          gradient: isOn
              ? const LinearGradient(
                  colors: [Color(0xFFFF9800), Color(0xFFF57C00)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : const LinearGradient(
                  colors: [Color(0xFFFCE7F3), Color(0xFFFBCFE8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected
                ? const Color(
                    0xFF0284C7,
                  ) // Viền xanh dương Cyan nổi bật khi Active
                : (isOn ? Colors.amberAccent : const Color(0xFFF472B6)),
            width: isSelected
                ? 2.5
                : 1.2, // Tăng độ dầy viền lên 2.5px khi active
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(isPhone ? 2 : 4),
              decoration: BoxDecoration(
                color: isOn
                    ? Colors.white.withValues(alpha: 0.25)
                    : const Color(0xFFF472B6).withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isOn ? Icons.lightbulb : Icons.king_bed_outlined,
                size: isPhone ? 11 : 13,
                color: isOn ? Colors.white : const Color(0xFFDB2777),
              ),
            ),
            SizedBox(width: isPhone ? 3 : 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      roomName,
                      style: TextStyle(
                        fontSize: isPhone ? 10.0 : 12.0,
                        fontWeight: FontWeight.bold,
                        color: isOn ? Colors.white : const Color(0xFF831843),
                      ),
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'LED #$ledIdx | ${isOn ? "ON" : "OFF"}',
                      style: TextStyle(
                        fontSize: isPhone ? 7.5 : 8.5,
                        fontWeight: isOn ? FontWeight.bold : FontWeight.w600,
                        color: isOn
                            ? Colors.yellow.shade100
                            : const Color(0xFF9D174D),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdaptiveRoomPanel(BuildContext context, bool isPhone) {
    int itemsPerRow = isPhone ? 4 : 5;
    List<List<dynamic>> roomRows = _chunkRooms(widget.rooms, itemsPerRow);
    double spacing = isPhone ? 4.0 : 12.0;
    dynamic activeRoomObj;
    bool isRoomSelected =
        _activeRoomTitle != null && _activeRoomTitle!.isNotEmpty;
    if (isRoomSelected) {
      try {
        activeRoomObj = widget.rooms.firstWhere(
          (r) =>
              (r['room_number'] ?? r['name'] ?? '').toString().toLowerCase() ==
              _activeRoomTitle!.toLowerCase(),
        );
      } catch (_) {
        activeRoomObj = null;
      }
    }
    String activeDisplayTitle = isRoomSelected
        ? (activeRoomObj != null
              ? (activeRoomObj['room_number'] ??
                        activeRoomObj['name'] ??
                        _activeRoomTitle!)
                    .toString()
                    .toUpperCase()
              : _activeRoomTitle!.toUpperCase())
        : _currentFloorName.toUpperCase();
    List<int> allFloorRoomLeds = [];
    bool isAnyRoomOn = false;
    for (var r in widget.rooms) {
      int ledIdx =
          int.tryParse('${r['led_index'] ?? r['hardwareIndex'] ?? 0}') ?? 0;
      allFloorRoomLeds.add(ledIdx);
      if (widget.isAnyLedOn([ledIdx])) {
        isAnyRoomOn = true; // Chỉ cần 1 căn hộ BẬT -> Master On
      }
    }
    allFloorRoomLeds = allFloorRoomLeds.toSet().toList();
    bool isFloorMasterOn = isAnyRoomOn;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 4.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.layers, size: 18, color: Color(0xFF0284C7)),
                  const SizedBox(width: 6),
                  Text(
                    'Mặt bằng: $activeDisplayTitle',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0369A1),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: isPhone ? 8 : 16,
            vertical: isPhone ? 8 : 12,
          ),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFBAE6FD), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0284C7).withValues(alpha: 0.1),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.tune,
                    size: isPhone ? 13 : 15,
                    color: const Color(0xFF0369A1),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _isEn
                        ? 'DIRECT ROOM CONTROL'
                        : 'ĐIỀU KHIỂN CĂN HỘ TRỰC TIẾP',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0369A1),
                    ),
                  ),
                ],
              ),
              SizedBox(height: isPhone ? 6 : 8),
              InkWell(
onTap: () {
  if (allFloorRoomLeds.isEmpty) return;
  bool targetState = !isFloorMasterOn;
  widget.onToggleLeds(allFloorRoomLeds, targetState);
  widget.onBrightnessChanged?.call(targetState ? 100.0 : -1.0, isTemporary: true);
  setState(() {
    if (!targetState) {
      _activeRoomTitle = null;
      _activeRoomLedIdx = null;
      _currentRoomImageUrl = _effectiveFloorPath;
    }
  });
},
                borderRadius: BorderRadius.circular(20),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  padding: EdgeInsets.symmetric(
                    horizontal: isPhone ? 14 : 22,
                    vertical: isPhone ? 5 : 7,
                  ),
                  decoration: BoxDecoration(
                    gradient: isFloorMasterOn
                        ? const LinearGradient(
                            colors: [Color(0xFF8B5CF6), Color(0xFFEC4899)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          )
                        : const LinearGradient(
                            colors: [Colors.white, Color(0xFFF0F9FF)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isFloorMasterOn
                          ? const Color(0xFFF43F5E)
                          : const Color(0xFF0284C7),
                      width: isFloorMasterOn ? 1.8 : 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: isFloorMasterOn
                            ? const Color(0xFFEC4899).withValues(alpha: 0.45)
                            : const Color(0xFF0284C7).withValues(alpha: 0.15),
                        blurRadius: isFloorMasterOn ? 12 : 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: isFloorMasterOn
                              ? Colors.white.withValues(alpha: 0.25)
                              : const Color(0xFF0284C7).withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isFloorMasterOn
                              ? Icons.lightbulb
                              : Icons.lightbulb_outline,
                          size: isPhone ? 13 : 15,
                          color: isFloorMasterOn
                              ? Colors.amberAccent
                              : const Color(0xFF0284C7),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            isFloorMasterOn
                                ? (_isEn
                                      ? 'TURN OFF ALL ROOMS'
                                      : 'TẮT TỔNG TẦNG')
                                : (_isEn
                                      ? 'TURN ON ALL ROOMS'
                                      : 'BẬT TỔNG TẦNG'),
                            style: TextStyle(
                              fontSize: isPhone ? 10.5 : 12.0,
                              fontWeight: FontWeight.bold,
                              color: isFloorMasterOn
                                  ? Colors.white
                                  : const Color(0xFF0284C7),
                              letterSpacing: 0.5,
                            ),
                          ),
                          Text(
                            '${allFloorRoomLeds.length} p | ${isFloorMasterOn ? (_isEn ? "ON" : "ĐANG BẬT") : (_isEn ? "OFF" : "ĐANG TẮT")}',
                            style: TextStyle(
                              fontSize: isPhone ? 8.0 : 9.0,
                              fontWeight: FontWeight.w600,
                              color: isFloorMasterOn
                                  ? Colors.yellow.shade200
                                  : const Color(0xFF0369A1),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: isPhone ? 8 : 10),
              Column(
                children: roomRows.map((rowRooms) {
                  return Padding(
                    padding: EdgeInsets.only(bottom: isPhone ? 4 : 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: rowRooms.asMap().entries.map((entry) {
                        int idx = entry.key;
                        var room = entry.value;
                        Widget item = _buildCompactRoomButton(room, isPhone);
                        return isPhone
                            ? Flexible(
                                fit: FlexFit.tight,
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    right: idx == rowRooms.length - 1
                                        ? 0
                                        : spacing,
                                  ),
                                  child: item,
                                ),
                              )
                            : Padding(
                                padding: EdgeInsets.only(
                                  right: idx == rowRooms.length - 1
                                      ? 0
                                      : spacing,
                                ),
                                child: SizedBox(width: 140.0, child: item),
                              );
                      }).toList(),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  _isEn
                      ? '• 1-Tap: Toggle Light & View Layout'
                      : '• Chạm 1 lần: Bật/Tắt Đèn & Hiển thị Layout',
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF0284C7),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
