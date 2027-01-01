import 'dart:ui';
import 'package:flutter/material.dart';
import '../services/app_data.dart';
import '../widgets/coptic_glass.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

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
          title: const Text('سياسة الخصوصية'),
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
            // بطاقة الترويسة وتاريخ التحديث
            _card(
              isCoptic: isCoptic,
              isDark: isDark,
              child: Column(
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: accentColor.withValues(alpha: 0.15),
                      border: Border.all(
                        color: accentColor.withValues(alpha: 0.45),
                        width: 1.5,
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.verified_user_rounded,
                        color: accentColor,
                        size: 30,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'خصوصيتك أولويتنا المطلقة',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: headerColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'تاريخ السريان: نوفمبر 2026',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: accentColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'نحن نؤمن بحقك الكامل في الخصوصية التامة. صُمم هذا التطبيق (mybible) ليكون أداة روحية شخصية نقية وآمنة تعمل بدون جمع أي بيانات عنك.',
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.6,
                      color: isCoptic
                          ? CopticColors.ivoryText.withValues(alpha: 0.9)
                          : (isDark ? const Color(0xFFD6D1CA) : const Color(0xFF4A3427)),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // 1. عدم جمع البيانات الشخصية
            _policySection(
              isCoptic: isCoptic,
              isDark: isDark,
              accentColor: accentColor,
              headerColor: headerColor,
              icon: Icons.person_off_rounded,
              title: '١. عدم جمع أي بيانات شخصية',
              content:
                  '• لا يتطلب التطبيق إنشاء حساب أو تسجيل دخول.\n'
                  '• لا نطلب ولا نقوم بجمع اسمك، أو بريدك الإلكتروني، أو رقم هاتفك، أو موقعك الجغرافي.\n'
                  '• يمكنك استخدام كافة ميزات التطبيق بكامل حريتك وبشكل مجهول تماماً.',
            ),

            const SizedBox(height: 10),

            // 2. التخزين المحلي التام
            _policySection(
              isCoptic: isCoptic,
              isDark: isDark,
              accentColor: accentColor,
              headerColor: headerColor,
              icon: Icons.storage_rounded,
              title: '٢. التخزين المحلي الآمن (Offline-First)',
              content:
                  '• جميع بياناتك الشخصية مثل:\n'
                  '  - الأصحاحات والآيات المقروءة ونسب الإنجاز.\n'
                  '  - خطط القراءة المخصصة ومواعيدها.\n'
                  '  - الملاحظات والتأملات الخاصة والآيات المفضلة.\n'
                  '  - إعدادات المظهر والخطوط المفضلة.\n'
                  'تُخزن جميعها محلياً فقط على ذاكرة هاتفك (Local Storage). لا يتم رفعها أو مزامنتها مع أي خوادم خارجية خاصة بنا.',
            ),

            const SizedBox(height: 10),

            // 3. الصلاحيات والأذونات المطلوبة
            _policySection(
              isCoptic: isCoptic,
              isDark: isDark,
              accentColor: accentColor,
              headerColor: headerColor,
              icon: Icons.security_rounded,
              title: '٣. الأذونات والصلاحيات واستخدامها',
              content:
                  'يطلب التطبيق الحد الأدنى الضروري من الصلاحيات لأداء مهامه المحددة فقط:\n\n'
                  '• إذن الإشعارات (Notifications):\n'
                  'يُستخدم حصرياً لإرسال إشعار "آية اليوم" في التوقيت الذي تحدده بنفسك من الإعدادات. يعمل الإشعار بجدولة محلية على الجهاز دون الاتصال بأي خادم إشعارات خارجي.\n\n'
                  '• إذن حفظ الصور والوسائط (Storage / Photos):\n'
                  'يُطلب فقط عندما تقوم بالضغط على زر "حفظ كصورة" في استوديو تصميم الآيات لحفظ الصورة المصممة في معرض الصور الخاص بك.',
            ),

            const SizedBox(height: 10),

            // 4. انعدام الإعلانات والجهات الخارجية
            _policySection(
              isCoptic: isCoptic,
              isDark: isDark,
              accentColor: accentColor,
              headerColor: headerColor,
              icon: Icons.block_rounded,
              title: '٤. خلو التطبيق من الإعلانات والتتبع',
              content:
                  '• التطبيق خالٍ تماماً وبنسبة 100% من أي إعلانات تجارية.\n'
                  '• لا نستخدم أي حزم برمجية تتبعية لإعلانات أطراف ثالثة (No AdMob, No Tracking SDKs).\n'
                  '• لا نقوم ببيع أو تأجير أو مشاركة أي معلومات مع أي طرف ثالث تحت أي ظرف.',
            ),

            const SizedBox(height: 10),

            // 5. خصوصية الأطفال
            _policySection(
              isCoptic: isCoptic,
              isDark: isDark,
              accentColor: accentColor,
              headerColor: headerColor,
              icon: Icons.family_restroom_rounded,
              title: '٥. خصوصية الأطفال وجميع الأعمار',
              content:
                  'التطبيق آمن لجميع الفئات العمرية، ولا يحتوي على أي محتوى غير لائق أو موجه لأغراض تجارية، ولا يجمع أي بيانات من أي مستخدم صغيراً كان أم كبيراً.',
            ),

            const SizedBox(height: 10),

            // 6. التغييرات على هذه السياسة
            _policySection(
              isCoptic: isCoptic,
              isDark: isDark,
              accentColor: accentColor,
              headerColor: headerColor,
              icon: Icons.update_rounded,
              title: '٦. التعديلات على سياسة الخصوصية',
              content:
                  'نظراً لعدم قيامنا بجمع أي بيانات، فإن سياسة الخصوصية ستظل دائماً متمسكة بهذا المبدأ. إذا قمنا مستقبلاً بإضافة ميزة اختيارية تتطلب تعديلاً في هذه السياسة، سنقوم بتحديث هذا القسم والإشارة إلى تاريخ التحديث بوضوح داخل التطبيق.',
            ),

            const SizedBox(height: 10),

            // 7. التواصل والاستفسارات
            _policySection(
              isCoptic: isCoptic,
              isDark: isDark,
              accentColor: accentColor,
              headerColor: headerColor,
              icon: Icons.alternate_email_rounded,
              title: '٧. تواصل معنا',
              content:
                  'إذا كانت لديك أي أسئلة أو اقتراحات بشأن سياسة الخصوصية أو التطبيق بشكل عام، يمكنك التواصل معنا مباشرة عبر البريد الإلكتروني:\n\n'
                  '✉️ mybible.eg@gmail.com\n\n'
                  'نسعد دائماً باستقبال رسائلكم ومقترحاتكم.',
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _policySection({
    required bool isCoptic,
    required bool isDark,
    required Color accentColor,
    required Color headerColor,
    required IconData icon,
    required String title,
    required String content,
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
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: accentColor, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.bold,
                    color: headerColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            content,
            style: TextStyle(
              fontSize: 13.5,
              height: 1.65,
              color: isCoptic
                  ? CopticColors.ivoryText.withValues(alpha: 0.95)
                  : (isDark ? const Color(0xFFD6D1CA) : const Color(0xFF4A3427)),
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
