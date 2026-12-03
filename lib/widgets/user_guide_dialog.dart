import 'package:flutter/material.dart';

class UserGuideDialog extends StatefulWidget {
  final String selectedLang; // 'vi' hoặc 'en'

  const UserGuideDialog({super.key, required this.selectedLang});

  static void show(BuildContext context, {required String selectedLang}) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => UserGuideDialog(selectedLang: selectedLang),
    );
  }

  @override
  State<UserGuideDialog> createState() => _UserGuideDialogState();
}

class _UserGuideDialogState extends State<UserGuideDialog> {
  int _selectedTabIndex = 0;

  bool get isVi => widget.selectedLang == 'vi';

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    final List<Map<String, dynamic>> tabs = [
  {
    'icon': Icons.wifi_tethering_rounded,
    'label': isVi ? '1. Kết nối' : '1. Connect',
  },
  {
    'icon': Icons.touch_app_rounded,
    'label': isVi ? '2. Chạm & Vuốt' : '2. Gestures',
  },
  {
    'icon': Icons.auto_awesome_rounded,
    'label': isVi ? '3. Trình chiếu' : '3. Effects',
  },
  {
    'icon': Icons.admin_panel_settings_rounded,
    'label': isVi ? '4. Quản trị' : '4. Admin',
  },
];

    // return Dialog(
    //   backgroundColor: Colors.transparent,
    //   insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
    //   child: Container(
    //     width: screenWidth > 680 ? 640 : double.infinity,
    //     constraints: BoxConstraints(maxHeight: screenHeight * 0.85),
    //     decoration: BoxDecoration(
    //       color: Colors.white,
    //       borderRadius: BorderRadius.circular(24),
    //       border: Border.all(color: const Color(0xFFBAE6FD), width: 1.5),
    //       boxShadow: [
    //         BoxShadow(
    //           color: const Color(0xFF0284C7).withValues(alpha: 0.2),
    //           blurRadius: 24,
    //           offset: const Offset(0, 10),
    //         ),
    //       ],
    //     ),
    //     child: Column(
    //       mainAxisSize: MainAxisSize.min,
    //       children: [
    //         // HEADER
    //         Container(
    //           padding: const EdgeInsets.fromLTRB(20, 16, 14, 16),
    //           decoration: const BoxDecoration(
    //             gradient: LinearGradient(
    //               colors: [Color(0xFF0284C7), Color(0xFF0369A1)],
    //               begin: Alignment.topLeft,
    //               end: Alignment.bottomRight,
    //             ),
    //             borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    //           ),
    //           child: Row(
    //             children: [
    //               Container(
    //                 padding: const EdgeInsets.all(8),
    //                 decoration: BoxDecoration(
    //                   color: Colors.white.withValues(alpha: 0.2),
    //                   borderRadius: BorderRadius.circular(12),
    //                 ),
    //                 child: const Icon(
    //                   Icons.menu_book_rounded,
    //                   color: Colors.white,
    //                   size: 22,
    //                 ),
    //               ),
    //               const SizedBox(width: 12),
    //               Expanded(
    //                 child: Column(
    //                   crossAxisAlignment: CrossAxisAlignment.start,
    //                   children: [
    //                     Text(
    //                       isVi
    //                           ? 'HƯỚNG DẪN SỬ DỤNG SA BÀN'
    //                           : 'SCALE MODEL USER GUIDE',
    //                       style: const TextStyle(
    //                         color: Colors.white,
    //                         fontSize: 15,
    //                         fontWeight: FontWeight.bold,
    //                         letterSpacing: 0.5,
    //                       ),
    //                     ),
    //                     const SizedBox(height: 2),
    //                     Text(
    //                       isVi
    //                           ? 'Thao tác nhanh & Trình chiếu tương tác'
    //                           : 'Quick Operations & Interactive Presentation',
    //                       style: TextStyle(
    //                         color: Colors.white.withValues(alpha: 0.85),
    //                         fontSize: 12,
    //                       ),
    //                     ),
    //                   ],
    //                 ),
    //               ),
    //               IconButton(
    //                 onPressed: () => Navigator.pop(context),
    //                 icon: const Icon(Icons.close_rounded, color: Colors.white),
    //                 style: IconButton.styleFrom(
    //                   backgroundColor: Colors.white.withValues(alpha: 0.15),
    //                 ),
    //               ),
    //             ],
    //           ),
    //         ),

    //         // TAB BAR
    //         Container(
    //           padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
    //           decoration: const BoxDecoration(
    //             color: Color(0xFFF0F9FF),
    //             border: Border(
    //               bottom: BorderSide(color: Color(0xFFBAE6FD), width: 1),
    //             ),
    //           ),
    //           child: SingleChildScrollView(
    //             scrollDirection: Axis.horizontal,
    //             child: Row(
    //               children: List.generate(tabs.length, (index) {
    //                 final isSelected = _selectedTabIndex == index;
    //                 return Padding(
    //                   padding: const EdgeInsets.only(right: 8),
    //                   child: InkWell(
    //                     onTap: () => setState(() => _selectedTabIndex = index),
    //                     borderRadius: BorderRadius.circular(20),
    //                     child: AnimatedContainer(
    //                       duration: const Duration(milliseconds: 200),
    //                       padding: const EdgeInsets.symmetric(
    //                         horizontal: 14,
    //                         vertical: 8,
    //                       ),
    //                       decoration: BoxDecoration(
    //                         color: isSelected
    //                             ? const Color(0xFF0284C7)
    //                             : Colors.white,
    //                         borderRadius: BorderRadius.circular(20),
    //                         border: Border.all(
    //                           color: isSelected
    //                               ? const Color(0xFF0284C7)
    //                               : const Color(0xFFBAE6FD),
    //                         ),
    //                       ),
    //                       child: Row(
    //                         children: [
    //                           Icon(
    //                             tabs[index]['icon'],
    //                             size: 16,
    //                             color: isSelected
    //                                 ? Colors.white
    //                                 : const Color(0xFF0369A1),
    //                           ),
    //                           const SizedBox(width: 6),
    //                           Text(
    //                             tabs[index]['label'],
    //                             style: TextStyle(
    //                               fontSize: 13,
    //                               fontWeight: FontWeight.bold,
    //                               color: isSelected
    //                                   ? Colors.white
    //                                   : const Color(0xFF0369A1),
    //                             ),
    //                           ),
    //                         ],
    //                       ),
    //                     ),
    //                   ),
    //                 );
    //               }),
    //             ),
    //           ),
    //         ),
    return Dialog(
      backgroundColor: Colors.transparent,
      // Giảm lề ngoài để khung rộng tối đa trên mobile & tablet
      insetPadding: EdgeInsets.symmetric(
        horizontal: screenWidth > 800 ? 32 : 10,
        vertical: 14,
      ),
      child: Container(
        // Mở rộng chiều ngang tối đa lên 860px (thay vì 640px)
        width: screenWidth > 900 ? 860 : double.infinity,
        // Tăng chiều cao tối đa lên 92% màn hình
        constraints: BoxConstraints(maxHeight: screenHeight * 0.92),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFBAE6FD), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0284C7).withValues(alpha: 0.2),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // HEADER
            Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 14, 14),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF0284C7), Color(0xFF0369A1)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.menu_book_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isVi
                              ? 'HƯỚNG DẪN SỬ DỤNG SA BÀN'
                              : 'SCALE MODEL USER GUIDE',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isVi
                              ? 'Thao tác nhanh & Trình chiếu tương tác'
                              : 'Quick Operations & Interactive Presentation',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.15),
                    ),
                  ),
                ],
              ),
            ),

            // TAB BAR (Tự động co giãn đều 4 tab, không bao giờ bị cắt chữ)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
              decoration: const BoxDecoration(
                color: Color(0xFFF0F9FF),
                border: Border(
                  bottom: BorderSide(color: Color(0xFFBAE6FD), width: 1),
                ),
              ),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: List.generate(tabs.length, (index) {
                  final isSelected = _selectedTabIndex == index;
                  return InkWell(
                    onTap: () => setState(() => _selectedTabIndex = index),
                    borderRadius: BorderRadius.circular(20),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFF0284C7)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFF0284C7)
                              : const Color(0xFFBAE6FD),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            tabs[index]['icon'],
                            size: 16,
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFF0369A1),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            tabs[index]['label'],
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.bold,
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xFF0369A1),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),

            // NỘI DUNG TỪNG TAB
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(18),
                child: _buildTabContent(),
              ),
            ),

            // FOOTER NÚT ĐÓNG
            Container(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
              decoration: const BoxDecoration(
                color: Color(0xFFF8FAFC),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(22)),
                border: Border(
                  top: BorderSide(color: Color(0xFFE2E8F0), width: 1),
                ),
              ),
              child: SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0284C7),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    isVi
                        ? 'ĐÃ HIỂU, BẮT ĐẦU TRẢI NGHIỆM'
                        : 'GOT IT, LET’S START',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabContent() {
    switch (_selectedTabIndex) {
      case 0:
        return _buildConnectTab();
      case 1:
        return _buildGesturesTab();
      case 2:
        return _buildEffectsTab();
      case 3:
      default:
        return _buildAdminTab();
    }
  }

  // TAB 1: KẾT NỐI HỆ THỐNG
  Widget _buildConnectTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Khung chỉ đường vị trí thao tác (đồng bộ giao diện với Tab 3)
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFE0F2FE),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF7DD3FC)),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.location_on_rounded,
                color: Color(0xFF0284C7),
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isVi
                      ? 'Vị trí: Thực hiện ngay tại Màn hình Kết nối (màn hình đầu tiên khi mở ứng dụng).'
                      : 'Location: Perform on the Connect Screen (the first screen when opening the app).',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0369A1),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _buildStepItem(
          step: '1',
          title: isVi
              ? 'Kết nối Wi-Fi nội bộ đi kèm với Sa bàn'
              : 'Connect to the Local Wi-Fi Provided with the Scale Model',
          desc: isVi
              ? 'Mở phần Cài đặt Wi-Fi trên thiết bị (iPad/điện thoại) và kết nối đúng vào mạng Wi-Fi nội bộ (LAN) đi kèm với hệ thống sa bàn.'
              : 'Open Wi-Fi Settings on your device (iPad/phone) and connect to the local Wi-Fi (LAN) network provided with the scale model.',
        ),
        const SizedBox(height: 12),
        _buildStepItem(
          step: '2',
          title: isVi
              ? 'Nhập thông tin bàn giao dự án (IP, Project ID, Passcode)'
              : 'Enter Handover Credentials (IP, Project ID, Passcode)',
          desc: isVi
              ? 'Điền lần lượt vào 3 ô nhập liệu ở giữa Màn hình Kết nối theo thông số được cung cấp khi bàn giao:\n'
                '1. Địa chỉ IP / Server Sa bàn (lan_ip)\n'
                '2. Mã dự án (Project ID)\n'
                '3. Mã PIN bảo mật (Passcode)\n'
                '*(Lưu ý: Các thông tin này có thể đã được cấu hình sẵn và tự động lưu lại sau lần đăng nhập đầu tiên)*.'
              : 'Fill in the 3 input fields in the center of the Connect Screen using your handover credentials:\n'
                '1. IP Address / Model Server (lan_ip)\n'
                '2. Project ID\n'
                '3. Security Passcode\n'
                '*(Note: These details may already be pre-filled and are automatically saved after your first login)*.',
        ),
        const SizedBox(height: 12),
        _buildStepItem(
          step: '3',
          title: isVi
              ? 'Kết nối và kiểm tra trạng thái'
              : 'Connect & Verify Status',
          desc: isVi
              ? 'Bấm nút màu xanh "KẾT NỐI VÀ TẢI SA BÀN" ngay bên dưới 3 ô nhập liệu để vào màn hình điều khiển (huy hiệu trạng thái chuyển Xanh lá là hệ thống đã sẵn sàng).'
              : 'Tap the blue "CONNECT & LOAD SCALE MODEL" button right below the fields to enter the control screen (a Green status badge means ready).',
        ),
      ],
    );
  }

  // TAB 2: CHẠM & VUỐT
  Widget _buildGesturesTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isVi
              ? 'Ghi nhớ 4 thao tác cảm ứng để đi từ Tổng thể vào chi tiết từng Căn hộ:'
              : 'Master 4 touch gestures to navigate from Masterplan down to each Unit:',
          style: const TextStyle(fontSize: 13.5, color: Color(0xFF475569)),
        ),
        const SizedBox(height: 14),
        _buildGestureCard(
          icon: Icons.touch_app_rounded,
          color: const Color(0xFF0284C7),
          title: isVi ? 'Chạm 1 lần (Single Tap)' : 'Single Tap',
          desc: isVi
              ? 'Bật / Tắt đèn của đối tượng đang chọn (Loại căn, Tòa, Tầng hoặc Căn hộ) và xem bản vẽ mặt bằng tương ứng.'
              : 'Toggle lights for the selected item (Category, Tower, Floor, or Unit) and view its floorplan.',
        ),
        const SizedBox(height: 10),
        _buildGestureCard(
          icon: Icons.ads_click_rounded,
          color: const Color(0xFF16A34A),
          title: isVi ? 'Nhấn đúp 2 lần (Double Tap)' : 'Double Tap',
          desc: isVi
              ? 'Đi sâu vào cấp bên trong:\nTổng Sa Bàn → Danh sách Tòa → Danh sách Tầng → Danh sách Căn hộ.'
              : 'Drill down to the next level:\nMasterplan → Towers → Floors → Units.',
        ),
        const SizedBox(height: 10),
        _buildGestureCard(
          icon: Icons.swipe_rounded,
          color: const Color(0xFFD97706),
          title: isVi ? 'Vuốt ngang màn hình' : 'Horizontal Swipe',
          desc: isVi
              ? '• Vuốt Trái → Phải: Quay lại cấp trước đó.\n• Vuốt Phải → Trái (tại màn chính): Mở danh sách Tòa nhà.'
              : '• Swipe Left → Right: Go back.\n• Swipe Right → Left (on Main): Open Tower list.',
        ),
        const SizedBox(height: 10),
        _buildGestureCard(
          icon: Icons.pinch_rounded,
          color: const Color(0xFF7C3AED),
          title: isVi ? 'Chụm / Mở 2 ngón tay' : 'Pinch to Zoom',
          desc: isVi
              ? 'Phóng to, thu nhỏ tự do trên mọi hình ảnh phối cảnh và mặt bằng chi tiết căn hộ.'
              : 'Zoom in and out freely on all perspective renders and unit layouts.',
        ),
      ],
    );
  }
  // TAB 3: HIỆU ỨNG & TRÌNH CHIẾU
  Widget _buildEffectsTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Đường dẫn vị trí chung
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFE0F2FE),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF7DD3FC)),
          ),
          child: Row(
            children: [
              const Icon(Icons.location_on_rounded, color: Color(0xFF0284C7), size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isVi
                      ? 'Vị trí: Sau khi kết nối thành công → Tại màn hình Điều khiển Tổng thể → Bấm nút Menu (3 gạch góc trên bên trái).'
                      : 'Location: After connecting → On Main Control Screen → Tap Menu button (top-left 3-bar icon).',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0369A1),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _buildInfoCard(
          title: isVi
              ? '1. Chế độ "Trạng thái bán hàng" (Giỏ hàng trực tiếp)'
              : '1. "Sales Status" Mode (Live Inventory)',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isVi
                    ? 'Trong Menu 3 gạch → Chọn "Chế độ & Tốc độ Hiệu ứng" → Bật công tắc "Trạng thái bán hàng" để đèn sa bàn tự động hiển thị tình trạng căn hộ:'
                    : 'In 3-bar Menu → Select "Effect Mode & Speed" → Toggle "Sales Status" ON to display live unit status on the model:',
                style: const TextStyle(fontSize: 13, color: Color(0xFF334155), height: 1.45),
              ),
              const SizedBox(height: 10),
              _buildStatusRow(
                const Color(0xFF16A34A),
                isVi ? 'Đèn sáng đứng: Căn còn trống' : 'Solid Light: Available',
              ),
              const SizedBox(height: 6),
              _buildStatusRow(
                const Color(0xFFEAB308),
                isVi
                    ? 'Đèn nhấp nháy: Đang giao dịch / Giữ chỗ'
                    : 'Blinking Light: Reserved / In Deal',
              ),
              const SizedBox(height: 6),
              _buildStatusRow(
                const Color(0xFF64748B),
                isVi ? 'Đèn tắt: Đã bán' : 'Light Off: Sold',
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _buildInfoCard(
          title: isVi
              ? '2. Các Hiệu ứng ánh sáng & Mô-tơ chuyển động'
              : '2. Lighting Effects & Moving Models',
          child: Column(
            children: [
              _buildSubFeatureTile(
                icon: Icons.auto_awesome_rounded,
                iconColor: const Color(0xFF0284C7),
                title: isVi ? 'Bật Hiệu ứng trình diễn' : 'Show Lighting Effects',
                desc: isVi
                    ? 'Mở Menu 3 gạch (góc trên bên trái) → Chọn "Chế độ & Tốc độ Hiệu ứng" → Chọn kiểu chạy (Xếp tầng, Ngẫu nhiên, Lấp lánh, Sóng Sin) và kéo thanh trượt chỉnh tốc độ.'
                    : 'Open top-left 3-bar Menu → Select "Effect Mode & Speed" → Pick pattern (Stacking, Random, Twinkle, Sine Wave) & adjust speed slider.',
              ),
              const SizedBox(height: 8),
              _buildSubFeatureTile(
                icon: Icons.touch_app_rounded,
                iconColor: const Color(0xFFD97706),
                title: isVi ? 'Tắt nhanh hiệu ứng' : 'Quick Stop Effects',
                desc: isVi
                    ? 'Khi đang chạy hiệu ứng, chỉ cần chạm 1 lần vào bất kỳ nút tầng/căn nào trên màn hình để trả về chế độ điều khiển tay.'
                    : 'While effects are running, tap any floor/unit button once to automatically stop effects and return to manual control.',
              ),
              const SizedBox(height: 8),
              _buildSubFeatureTile(
                icon: Icons.directions_transit_filled_rounded,
                iconColor: const Color(0xFF16A34A),
                title: isVi ? 'Mô-tơ Xe / Tàu từ trường' : 'Vehicle / Train Motor',
                desc: isVi
                    ? 'Mở Menu 3 gạch (góc trên bên trái) → Gạt công tắc bật/tắt hệ thống xe/tàu chạy tự động trên sa bàn.'
                    : 'Open top-left 3-bar Menu → Toggle the moving vehicle/train system ON or OFF.',
              ),
            ],
          ),
        ),
      ],
    );
  }
Widget _buildSubFeatureTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String desc,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE0F2FE)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: iconColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  desc,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF475569),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
// TAB 4: QUẢN TRỊ & XỬ LÝ SỰ CỐ (GIAO DIỆN TRỰC QUAN CÓ MÀU SẮC & ICON)
  Widget _buildAdminTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // =====================================================================
        // KHỐI 1: CẬP NHẬT GIỎ HÀNG & TRẠNG THÁI BÁN HÀNG (5 BƯỚC TRỰC QUAN)
        // =====================================================================
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF0F9FF),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFBAE6FD)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: const Color(0xFF16A34A).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Icon(
                      Icons.table_chart_rounded,
                      color: Color(0xFF16A34A),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      isVi
                          ? '1. Cập nhật giỏ hàng & trạng thái bán hàng'
                          : '1. Update Inventory & Sales Status',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0369A1),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Bước 1
              _buildMiniStepRow(
                num: '1',
                title: isVi ? 'Mở bảng tính Google Sheet:' : 'Open Google Sheet:',
                desc: isVi
                    ? 'Tại Màn hình Kết nối (đã lưu sẵn thông tin dự án) → mở Menu 3 gạch → chọn "Chỉnh sửa dữ liệu Google Sheet".'
                    : 'On Connect screen (with saved project info) → open 3-bar Menu → select "Edit Project Google Sheet".',
              ),
              const SizedBox(height: 10),

              // Bước 2 + Nhãn màu Status + Cảnh báo đỏ HardwareIndex
              _buildMiniStepRow(
                num: '2',
                title: isVi
                    ? 'Chỉnh sửa thông tin cho phép:'
                    : 'Edit allowed columns:',
                desc: isVi
                    ? 'Sửa cột Status (Trạng thái) hoặc tên hiển thị (Building, Floor, Room, RoomType):'
                    : 'Update Status column or display names (Building, Floor, Room, RoomType):',
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.only(left: 28),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _buildStatusChip(
                      const Color(0xFF16A34A),
                      isVi ? '0 = Trống' : '0 = Available',
                    ),
                    _buildStatusChip(
                      const Color(0xFFD97706),
                      isVi ? '1 = Đang GD' : '1 = Reserved',
                    ),
                    _buildStatusChip(
                      const Color(0xFF64748B),
                      isVi ? '2 = Đã bán' : '2 = Sold',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              // Hộp cảnh báo đỏ nổi bật cấm sửa HardwareIndex
              Container(
                margin: const EdgeInsets.only(left: 28),
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: const Color(0xFFFECACA)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: Color(0xFFDC2626),
                      size: 18,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        isVi
                            ? 'TUYỆT ĐỐI KHÔNG sửa cột "HardwareIndex" (mã định danh chân đèn LED vật lý trên sa bàn).'
                            : 'NEVER modify the "HardwareIndex" column (physical LED hardware mapping).',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFB91C1C),
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Bước 3
              _buildMiniStepRow(
                num: '3',
                title: isVi
                    ? 'Đẩy dữ liệu lên Cloud:'
                    : 'Push data to Cloud:',
                desc: isVi
                    ? 'Bấm nút màu xanh "ĐỒNG BỘ LÊN GIST" ngay trên trang Google Sheet và chờ 1–3 phút để hệ thống cập nhật.'
                    : 'Click the green "ĐỒNG BỘ LÊN GIST" button inside Google Sheet and wait 1–3 minutes.',
              ),
              const SizedBox(height: 10),

              // Bước 4
              // Bước 4
              _buildMiniStepRow(
                num: '4',
                title: isVi
                    ? 'Tải dữ liệu về App (Cần Internet / 4G):'
                    : 'Pull data to App (Internet / 4G Required):',
                desc: isVi
                    ? 'Chuyển thiết bị sang Wi-Fi có Internet hoặc 4G → quay lại App → Menu 3 gạch → "Đồng bộ lại dữ liệu Cloud" → bấm "Đồng bộ Sơ đồ & Căn hộ".'
                    : 'Switch your device to an Internet-enabled Wi-Fi or 4G/5G → return to App → 3-bar Menu → "Re-sync Cloud Data" → tap "Sync Layout & Rooms".',
              ),
              const SizedBox(height: 10),

              // Bước 5
              _buildMiniStepRow(
                num: '5',
                title: isVi
                    ? 'Kết nối lại Wi-Fi sa bàn & kiểm tra:'
                    : 'Reconnect Model Wi-Fi & verify:',
                desc: isVi
                    ? 'Sau khi báo đồng bộ thành công, kết nối lại Wi-Fi nội bộ sa bàn (nếu cục phát chưa cấp Internet) → bấm "KẾT NỐI VÀ TẢI SA BÀN" để xem ngay thay đổi mới nhất.'
                    : 'Once synced, reconnect to the model local Wi-Fi (if the router has no Internet) → tap "CONNECT & LOAD SCALE MODEL" to view updated layout and LED statuses.',
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // =====================================================================
        // KHỐI 2: THAY ẢNH MẶT BẰNG HÀNG LOẠT
        // =====================================================================
        _buildInfoCard(
          title: isVi
              ? '2. Thay ảnh mặt bằng hàng loạt (Theo dải tầng / loại căn)'
              : '2. Batch-Replace Floorplan Images',
          child: Column(
            children: [
              _buildSubFeatureTile(
                icon: Icons.edit_note_rounded,
                iconColor: const Color(0xFF0284C7),
                title: isVi
                    ? 'Mở chế độ chỉnh sửa ảnh'
                    : 'Open Image Edit Mode',
                desc: isVi
                    ? 'Bấm biểu tượng Cây bút (Edit) ở góc trên bên trái mỗi màn hình.'
                    : 'Tap the Pencil (Edit) icon at top-left of any screen.',
              ),
              const SizedBox(height: 8),
              _buildSubFeatureTile(
                icon: Icons.layers_rounded,
                iconColor: const Color(0xFF7C3AED),
                title: isVi
                    ? 'Áp dụng nhanh cho nhiều tầng / căn'
                    : 'Apply to Multiple Floors / Units',
                desc: isVi
                    ? '• Màn hình Tòa/Tầng: Chọn tab "Theo Dải", nhập dải số (VD: 3-9 hoặc 1-5, 10) để gán 1 ảnh cho nhiều tầng.\n'
                      '• Màn hình Căn hộ: Chọn tab "Theo Loại Căn" để đổi 1 ảnh cho toàn bộ căn cùng loại (2PN, Shophouse...).'
                    : '• Tower/Floor screen: Select "By Range" tab, enter range (e.g., 3-9 or 1-5, 10) for multiple floors.\n'
                      '• Unit screen: Select "By Unit Type" to apply one layout to all matching units.',
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // =====================================================================
        // KHỐI 3: XỬ LÝ NHANH KHI KHÔNG KẾT NỐI ĐƯỢC SA BÀN
        // =====================================================================
        // =====================================================================
        // KHỐI 3: XỬ LÝ NHANH KHI KHÔNG KẾT NỐI ĐƯỢC SA BÀN
        // =====================================================================
        _buildInfoCard(
          title: isVi
              ? '3. Xử lý nhanh khi không kết nối được sa bàn'
              : '3. Troubleshooting Connection Issues',
          child: Column(
            children: [
              _buildSubFeatureTile(
                icon: Icons.wifi_find_rounded,
                iconColor: const Color(0xFF0284C7),
                title: isVi
                    ? 'Kiểm tra kết nối Wi-Fi nội bộ'
                    : 'Check Local Wi-Fi Connection',
                desc: isVi
                    ? 'Đảm bảo điện thoại/iPad đã kết nối đúng vào mạng Wi-Fi nội bộ (LAN) đi kèm với hệ thống sa bàn.'
                    : 'Ensure your phone/iPad is connected to the local Wi-Fi (LAN) network provided with the scale model.',
              ),
              const SizedBox(height: 8),
              _buildSubFeatureTile(
                icon: Icons.power_settings_new_rounded,
                iconColor: const Color(0xFFEA580C),
                title: isVi
                    ? 'Kiểm tra nguồn điện & thông số IP sa bàn'
                    : 'Check Scale Model Power & IP Address',
                desc: isVi
                    ? 'Đảm bảo tủ điện/mạch điều khiển sa bàn đã được bật nguồn (chờ khoảng 5–10 giây để hệ thống khởi động xong) và kiểm tra lại địa chỉ IP bàn giao.'
                    : 'Ensure the scale model controller is powered on (wait ~5–10 seconds for startup) and verify the handover IP address.',
              ),
            ],
          ),
        ),
      ],
    );
  }
  Widget _buildMiniStepRow({
    required String num,
    required String title,
    required String desc,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 20,
          height: 20,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: Color(0xFF0284C7),
            shape: BoxShape.circle,
          ),
          child: Text(
            num,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(
                fontSize: 12.8,
                color: Color(0xFF334155),
                height: 1.4,
              ),
              children: [
                TextSpan(
                  text: '$title ',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
                TextSpan(text: desc),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusChip(Color color, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildStepItem({
    required String step,
    required String title,
    required String desc,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F9FF),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFBAE6FD)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: const Color(0xFF0284C7),
            child: Text(
              step,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  desc,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF334155),
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGestureCard({
    required IconData icon,
    required Color color,
    required String title,
    required String desc,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  desc,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF475569),
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F9FF),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFBAE6FD)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: Color(0xFF0369A1),
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }

  Widget _buildStatusRow(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1E293B),
          ),
        ),
      ],
    );
  }
}