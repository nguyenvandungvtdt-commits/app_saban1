import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

// ============================================================================
// 1. POPUP PHẢN HỒI & HỖ TRỢ KỸ THUẬT
// ============================================================================
class SupportFeedbackDialog extends StatefulWidget {
  final String selectedLang;
  final String projectId;
  final String currentIp;

  const SupportFeedbackDialog({
    super.key,
    required this.selectedLang,
    this.projectId = '',
    this.currentIp = '',
  });

  static void show(
    BuildContext context, {
    required String selectedLang,
    String projectId = '',
    String currentIp = '',
  }) {
    showDialog(
      context: context,
      builder: (ctx) => SupportFeedbackDialog(
        selectedLang: selectedLang,
        projectId: projectId,
        currentIp: currentIp,
      ),
    );
  }

  @override
  State<SupportFeedbackDialog> createState() => _SupportFeedbackDialogState();
}

class _SupportFeedbackDialogState extends State<SupportFeedbackDialog> {
  final TextEditingController _feedbackController = TextEditingController();
  bool get isVi => widget.selectedLang == 'vi';

  static const String _phone = '0774596015';
  static const String _zaloUrl = 'https://zalo.me/0774596015';
  static const String _email = 'smartscalemodelcontroller@gmail.com';

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  Future<void> _launchExternal(String urlString) async {
    final Uri uri = Uri.parse(urlString);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isVi
                ? 'Không thể mở ứng dụng liên kết trên thiết bị này.'
                : 'Could not launch external app on this device.',
          ),
        ),
      );
    }
  }

  Future<void> _sendViaEmail() async {
    final String note = _feedbackController.text.trim();
    final String proj = widget.projectId.isNotEmpty
        ? widget.projectId
        : 'Chưa nhập';
    final String ip = widget.currentIp.isNotEmpty ? widget.currentIp : 'N/A';

    final String subject = Uri.encodeComponent(
      isVi
          ? '[Hỗ Trợ Sa Bàn] Dự án: $proj'
          : '[Scale Model Support] Project: $proj',
    );
    final String body = Uri.encodeComponent(
      isVi
          ? 'Thông tin hệ thống:\n'
                '- Mã dự án: $proj\n'
                '- Địa chỉ IP: $ip\n\n'
                'Nội dung phản hồi / Lỗi phát sinh:\n'
                '${note.isEmpty ? "(Nhập nội dung cần hỗ trợ tại đây...)" : note}'
          : 'System Info:\n'
                '- Project ID: $proj\n'
                '- IP Address: $ip\n\n'
                'Feedback / Issue details:\n'
                '${note.isEmpty ? "(Describe your issue here...)" : note}',
    );

    await _launchExternal('mailto:$_email?subject=$subject&body=$body');
  }

  Future<void> _sendViaZalo() async {
    final String note = _feedbackController.text.trim();
    if (note.isNotEmpty) {
      final String proj = widget.projectId.isNotEmpty
          ? widget.projectId
          : 'N/A';
      final String fullText = '[Dự án: $proj] $note';
      await Clipboard.setData(ClipboardData(text: fullText));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isVi
                  ? '📋 Đã sao chép nội dung báo lỗi! Hãy dán (Paste) vào khung chat Zalo.'
                  : '📋 Issue text copied! Paste it into the Zalo chat window.',
            ),
            backgroundColor: const Color(0xFF0284C7),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
    await _launchExternal(_zaloUrl);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(
        horizontal: screenWidth > 700 ? 40 : 14,
        vertical: 20,
      ),
      child: Container(
        width: screenWidth > 760 ? 640 : double.infinity,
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
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // HEADER
              Container(
                padding: const EdgeInsets.fromLTRB(20, 16, 14, 16),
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
                        Icons.support_agent_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isVi
                                ? 'PHẢN HỒI & HỖ TRỢ KỸ THUẬT'
                                : 'FEEDBACK & TECHNICAL SUPPORT',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isVi
                                ? 'Đội ngũ kỹ thuật sẵn sàng hỗ trợ 24/7'
                                : 'Technical team ready to assist 24/7',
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
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                      ),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: 0.15),
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isVi
                          ? 'Kênh liên hệ trực tiếp (Chạm để kết nối ngay):'
                          : 'Direct Contact Channels (Tap to connect):',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // 1. HOTLINE KỸ THUẬT
                    _buildContactTile(
                      icon: Icons.phone_in_talk_rounded,
                      color: const Color(0xFF16A34A),
                      title: isVi
                          ? 'Hotline Kỹ thuật viên'
                          : 'Technician Hotline',
                      subtitle: '0774 596 015',
                      badgeText: isVi ? 'Gọi ngay' : 'Call',
                      onTap: () => _launchExternal('tel:$_phone'),
                    ),
                    const SizedBox(height: 8),

                    // 2. ZALO KỸ THUẬT
                    _buildContactTile(
                      icon: Icons.chat_bubble_rounded,
                      color: const Color(0xFF0284C7),
                      title: isVi
                          ? 'Zalo Hỗ trợ nhanh (Gửi ảnh / Video lỗi)'
                          : 'Zalo Quick Support (Send photos / videos)',
                      subtitle: 'zalo.me/0774596015',
                      badgeText: isVi ? 'Mở Zalo' : 'Open Zalo',
                      onTap: () => _launchExternal(_zaloUrl),
                    ),
                    const SizedBox(height: 8),

                    // 3. GMAIL
                    _buildContactTile(
                      icon: Icons.email_rounded,
                      color: const Color(0xFFEA580C),
                      title: isVi
                          ? 'Email Tiếp nhận phản hồi'
                          : 'Support Email',
                      subtitle: _email,
                      badgeText: isVi ? 'Gửi Mail' : 'Email',
                      onTap: _sendViaEmail,
                    ),

                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      child: Divider(color: Color(0xFFE2E8F0)),
                    ),

                    // KHUNG GỬI PHẢN HỒI NHANH
                    Text(
                      isVi
                          ? 'Mô tả nhanh sự cố hoặc góp ý của bạn:'
                          : 'Quickly describe your issue or feedback:',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _feedbackController,
                      maxLines: 3,
                      style: const TextStyle(fontSize: 13.5),
                      decoration: InputDecoration(
                        hintText: isVi
                            ? 'Ví dụ: Tầng 5 tòa A đèn chưa sáng khi bấm chọn, hoặc cần cập nhật thêm mặt bằng...'
                            : 'E.g., Floor 5 Tower A light not responding, or need floorplan update...',
                        hintStyle: const TextStyle(
                          fontSize: 12.5,
                          color: Color(0xFF94A3B8),
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        contentPadding: const EdgeInsets.all(12),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFCBD5E1),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFF0284C7),
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // 2 NÚT GỬI KÈM NỘI DUNG
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _sendViaZalo,
                            icon: const Icon(Icons.send_rounded, size: 17),
                            label: Text(
                              isVi ? 'Gửi qua Zalo' : 'Send via Zalo',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0284C7),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _sendViaEmail,
                            icon: const Icon(
                              Icons.mark_email_unread_rounded,
                              size: 17,
                            ),
                            label: Text(
                              isVi ? 'Gửi qua Gmail' : 'Send via Gmail',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF0369A1),
                              side: const BorderSide(
                                color: Color(0xFF0284C7),
                                width: 1.3,
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContactTile({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required String badgeText,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFF0F9FF),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFBAE6FD)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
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
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                badgeText,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// 2. POPUP VỀ CHÚNG TÔI (ABOUT US)
// ============================================================================
// ============================================================================
// 2. POPUP VỀ CHÚNG TÔI (ABOUT US - ĐỐI TÁC CHẾ TÁC & HỆ THỐNG ĐIỀU KHIỂN)
// ============================================================================
class AboutUsDialog extends StatelessWidget {
  final String selectedLang;

  const AboutUsDialog({super.key, required this.selectedLang});

  static void show(BuildContext context, {required String selectedLang}) {
    showDialog(
      context: context,
      builder: (ctx) => AboutUsDialog(selectedLang: selectedLang),
    );
  }

  bool get isVi => selectedLang == 'vi';

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(
        horizontal: screenWidth > 700 ? 40 : 14,
        vertical: 20,
      ),
      child: Container(
        width: screenWidth > 760 ? 680 : double.infinity,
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
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // BANNER HEADER
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 16, 16, 22),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF0369A1), Color(0xFF0284C7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(
                            Icons.close_rounded,
                            color: Colors.white,
                          ),
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.white.withValues(
                              alpha: 0.15,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Container(
                      height: 92,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(
                          0xFF0F172A,
                        ), // Nền tối làm nổi bật nét vàng đồng của logo
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFFFDE68A)
                              .withValues(alpha: 0.45),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.22),
                            blurRadius: 14,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Image.asset(
                        'assets/images/logo.png',
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(
                              Icons.apartment_rounded,
                              size: 42,
                              color: Color(0xFFFBBF24),
                            ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      isVi
                          ? 'CÔNG TY TNHH MÔ HÌNH KIẾN TRÚC PHƯƠNG NAM'
                          : 'PHUONG NAM ARCHITECTURAL MODEL CO., LTD',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16.5,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isVi
                          ? '& Hệ thống Điều khiển Sa bàn Thông minh (Smart Scale Model)'
                          : '& Smart Scale Model Interactive Control System',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // KHỐI 1: ĐƠN VỊ THIẾT KẾ & CHẾ TÁC SA BÀN (PHƯƠNG NAM)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFFDE68A)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.architecture_rounded,
                                color: Color(0xFFD97706),
                                size: 22,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  isVi
                                      ? 'Đơn vị Thiết kế & Chế tác Sa bàn'
                                      : 'Scale Model Design & Crafting Unit',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFB45309),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            isVi
                                ? 'CÔNG TY TNHH MÔ HÌNH KIẾN TRÚC PHƯƠNG NAM'
                                : 'PHUONG NAM ARCHITECTURAL MODEL CO., LTD',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isVi
                                ? 'Đơn vị uy tín hàng đầu trong lĩnh vực thiết kế, chế tác mô hình kiến trúc, sa bàn bất động sản, quy hoạch đô thị và khu công nghiệp với độ tinh xảo cao và thẩm mỹ vượt trội.'
                                : 'A premier specialist in designing and crafting architectural models, real estate scale models, urban planning, and industrial parks with exceptional precision and aesthetics.',
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF334155),
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // KHỐI 2: GIẢI PHÁP CÔNG NGHỆ & ĐIỀU KHIỂN THÔNG MINH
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
                              const Icon(
                                Icons.developer_board_rounded,
                                color: Color(0xFF0284C7),
                                size: 22,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  isVi
                                      ? 'Giải pháp Điều khiển Tương tác Thông minh'
                                      : 'Smart Interactive Control Solution',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF0369A1),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            isVi
                                ? 'Hệ thống điều khiển ánh sáng & tương tác đa nền tảng (Smart Scale Model Controller) được phát triển chuyên biệt để nâng tầm trải nghiệm trình chiếu bán hàng:'
                                : 'Multi-platform lighting & interactive control system (Smart Scale Model Controller) engineered to elevate sales presentations:',
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF334155),
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _buildFeatureHighlight(
                            icon: Icons.bolt_rounded,
                            title: isVi
                                ? 'Điều khiển nội bộ tốc độ cao'
                                : 'High-Speed Local Control',
                            desc: isVi
                                ? 'Phản hồi tức thì qua mạng Wi-Fi nội bộ (WebSocket LAN), vận hành ổn định không phụ thuộc Internet.'
                                : 'Instant response via local Wi-Fi (WebSocket LAN), reliable operation without Internet dependency.',
                          ),
                          const SizedBox(height: 8),
                          _buildFeatureHighlight(
                            icon: Icons.sync_alt_rounded,
                            title: isVi
                                ? 'Đồng bộ giỏ hàng trực tuyến'
                                : 'Live Inventory Synchronization',
                            desc: isVi
                                ? 'Cập nhật trạng thái căn hộ (Trống / Đang GD / Đã bán) từ Google Sheet lên đèn sa bàn tức thì.'
                                : 'Sync unit availability directly from Google Sheets onto physical model LEDs.',
                          ),
                          const SizedBox(height: 8),
                          _buildFeatureHighlight(
                            icon: Icons.devices_rounded,
                            title: isVi
                                ? 'Đa nền tảng & Tùy biến linh hoạt'
                                : 'Multi-platform & Flexible Customization',
                            desc: isVi
                                ? 'Song ngữ Việt - Anh, tự thay đổi mặt bằng/phối cảnh ngay trên App (iOS, Android, Windows).'
                                : 'Bilingual VN-EN, on-device floorplan replacement across iOS, Android, and Windows.',
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // THÔNG TIN HỖ TRỢ KỸ THUẬT
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        children: [
                          Text(
                            isVi
                                ? 'Hỗ trợ kỹ thuật hệ thống điều khiển'
                                : 'Control System Technical Support',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Hotline / Zalo: 0774 596 015\nEmail: smartscalemodelcontroller@gmail.com',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFF475569),
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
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
                          isVi ? 'ĐÓNG' : 'CLOSE',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureHighlight({
    required IconData icon,
    required String title,
    required String desc,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: const Color(0xFFBAE6FD)),
          ),
          child: Icon(icon, color: const Color(0xFF0284C7), size: 18),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 2),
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
    );
  }
}
