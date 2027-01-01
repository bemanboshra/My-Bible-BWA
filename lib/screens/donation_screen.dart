import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/app_data.dart';
import '../widgets/coptic_glass.dart';

class DonationScreen extends StatelessWidget {
  const DonationScreen({super.key});

  static const String walletAndInstapayNumber = '01128019339';
  static const String secondWalletNumber = '01286253208';

  void _copyToClipboard(BuildContext context, String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'تم نسخ $label بنجاح ($text)',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF2E7D32),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCoptic = AppData.copticTheme;
    final isDark = AppData.darkMode;
    final accentColor = isCoptic ? CopticColors.goldAccent : const Color(0xFFE78132);
    final headerColor = isCoptic
        ? CopticColors.goldAccent
        : (isDark ? const Color(0xFFF1EDE5) : const Color(0xFF764622));

    return CopticBackground(
      child: Scaffold(
        backgroundColor: isCoptic ? Colors.transparent : null,
        appBar: AppBar(
          title: const Text('دعم وتطوير التطبيق'),
          centerTitle: true,
          backgroundColor: isCoptic
              ? const Color(0x88140D07)
              : (isDark ? const Color(0xDD2C3338) : const Color(0xD9A78A62)),
          foregroundColor: isCoptic
              ? CopticColors.ivoryText
              : (isDark ? const Color(0xFFF1EDE5) : const Color(0xFF764622)),
          elevation: 0,
        ),
        body: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          children: [
            // بطاقة الرسالة الترحيبية
            _card(
              isCoptic: isCoptic,
              isDark: isDark,
              child: Column(
                children: [
                  Container(
                    width: 95,
                    height: 95,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: (isCoptic ? CopticColors.goldAccent : accentColor)
                              .withValues(alpha: 0.35),
                          blurRadius: 16,
                          spreadRadius: 2,
                        ),
                      ],
                      border: Border.all(
                        color: isCoptic ? CopticColors.goldAccent : accentColor,
                        width: 2,
                      ),
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        (isCoptic || isDark)
                            ? 'assets/images/dev_logo_dark.jpg'
                            : 'assets/images/dev_logo_light.jpg',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'مساندتك تصنع فرقاً ☕',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: headerColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'هذا التطبيق مجاني بالكامل وبدون أي إعلانات لخدمة كلمة الله وتيسير قراءة الكتاب المقدس ودراسته.\n\nإذا كان التطبيق سبباً لبركة في حياتك وترغب في دعم المطور لمواصلة الصيانة والتطوير وإضافة ميزات جديدة باستمرار، نسعد بمساهمتك ومحبتك.\n\n(الدعم اختياري تماماً؛ كافة ميزات التطبيق متاحة للجميع مجاناً بالكامل).',
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.6,
                      color: isCoptic
                          ? CopticColors.ivoryText.withValues(alpha: 0.9)
                          : (isDark ? const Color(0xFFD6D1CA) : const Color(0xFF4A3427)),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 14),
                  if (isCoptic)
                    const GoldenCrossDivider(lineWidth: 36)
                  else
                    Divider(
                      color: accentColor.withValues(alpha: 0.3),
                      indent: 30,
                      endIndent: 30,
                    ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // عنوان قسم وسائل الدفع
            Text(
              'وسائل الدعم والمساهمة',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: headerColor,
              ),
            ),
            const SizedBox(height: 8),

            // 1. إنستاباي (InstaPay)
            _paymentOptionCard(
              context: context,
              isCoptic: isCoptic,
              isDark: isDark,
              accentColor: accentColor,
              headerColor: headerColor,
              icon: Icons.flash_on_rounded,
              iconColor: const Color(0xFF673AB7),
              iconBgColor: const Color(0xFF673AB7).withValues(alpha: 0.15),
              title: 'إنستاباي (InstaPay)',
              badge: 'تحويل بنكي ولحظي',
              subtitle: 'تحويل مباشر من أي حساب بنكي أو محفظة ذكية',
              valueToCopy: walletAndInstapayNumber,
              copyLabel: 'رقم إنستاباي',
            ),

            const SizedBox(height: 10),

            // 2. محفظة إلكترونية 1 (فودافون كاش ومحافظ المحمول)
            _paymentOptionCard(
              context: context,
              isCoptic: isCoptic,
              isDark: isDark,
              accentColor: accentColor,
              headerColor: headerColor,
              icon: Icons.account_balance_wallet_rounded,
              iconColor: const Color(0xFFE53935),
              iconBgColor: const Color(0xFFE53935).withValues(alpha: 0.15),
              title: 'محفظة إلكترونية (كاش)',
              badge: 'فودافون / اتصالات / أورانج / وي',
              subtitle: 'تحويل محفظة كاش أو إيداع مباشر',
              valueToCopy: walletAndInstapayNumber,
              copyLabel: 'رقم المحفظة (011)',
            ),

            const SizedBox(height: 10),

            // 3. محفظة إلكترونية 2
            _paymentOptionCard(
              context: context,
              isCoptic: isCoptic,
              isDark: isDark,
              accentColor: accentColor,
              headerColor: headerColor,
              icon: Icons.phone_android_rounded,
              iconColor: const Color(0xFFFF9800),
              iconBgColor: const Color(0xFFFF9800).withValues(alpha: 0.15),
              title: 'محفظة إلكترونية بديلة (كاش)',
              badge: 'أورانج / فودافون / محافظ كاش',
              subtitle: 'تحويل محفظة كاش إضافية',
              valueToCopy: secondWalletNumber,
              copyLabel: 'رقم المحفظة (012)',
            ),

            const SizedBox(height: 18),

            // بطاقة شكر وصلاة
            _card(
              isCoptic: isCoptic,
              isDark: isDark,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: accentColor.withValues(alpha: 0.14),
                    ),
                    child: Icon(
                      Icons.favorite_rounded,
                      color: accentColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'شكراً لمحبتكم وتشجيعكم! 🙏',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14.5,
                            color: headerColor,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'صلواتكم ودعمكم سند حقيقي لاستمرار التطوير والتحديث دائماً.',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: isCoptic
                                ? CopticColors.subGoldText
                                : (isDark ? Colors.white70 : const Color(0xFF6E5E4E)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _paymentOptionCard({
    required BuildContext context,
    required bool isCoptic,
    required bool isDark,
    required Color accentColor,
    required Color headerColor,
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required String title,
    required String badge,
    required String subtitle,
    required String valueToCopy,
    required String copyLabel,
  }) {
    return _card(
      isCoptic: isCoptic,
      isDark: isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.bold,
                        color: headerColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: isCoptic
                            ? CopticColors.subGoldText
                            : (isDark ? Colors.white60 : const Color(0xFF6E5E4E)),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  badge,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: accentColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // حقل الرقم وزر النسخ
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isCoptic
                  ? const Color(0x99100804)
                  : (isDark ? const Color(0xFF1E2328) : const Color(0xFFF4EDE2)),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isCoptic
                    ? const Color(0x66E5B56A)
                    : (isDark ? Colors.white12 : const Color(0x33764622)),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      valueToCopy,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                        color: isCoptic
                            ? CopticColors.brightGold
                            : (isDark ? Colors.white : const Color(0xFF2A1F17)),
                      ),
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _copyToClipboard(context, valueToCopy, copyLabel),
                  icon: const Icon(Icons.copy_rounded, size: 16),
                  label: const Text(
                    'نسخ',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    foregroundColor: isCoptic ? const Color(0xFF1B1107) : Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _card({
    required bool isCoptic,
    required bool isDark,
    required Widget child,
  }) {
    if (isCoptic) {
      return Container(
        margin: const EdgeInsets.only(bottom: 4),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 9, sigmaY: 9),
            child: Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: const Color(0x551E140C),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0x77E5B56A),
                  width: 1.2,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: child,
            ),
          ),
        ),
      );
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF252B30) : const Color(0xE8F8F0E3),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0x445D8B87) : const Color(0x668B6A3E),
        ),
      ),
      child: child,
    );
  }
}
