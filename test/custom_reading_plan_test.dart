import 'package:bible_tracker/data/bible_books.dart';
import 'package:bible_tracker/data/canonical_books.dart';
import 'package:bible_tracker/data/reading_plans_data.dart';
import 'package:bible_tracker/screens/reading_plan_screen.dart';
import 'package:bible_tracker/services/app_data.dart';
import 'package:bible_tracker/services/reading_plan_service.dart';
import 'package:bible_tracker/widgets/create_reading_plan_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppData.load();
    await ReadingPlanService.init();
  });

  group('Custom reading plan data & persistence', () {
    test('buildCustomPlan distributes chapters evenly and respects canonical numbers', () {
      final matthew = newTestamentBooks.firstWhere((b) => b.name == 'متى');
      final addDaniel =
          canonicalBooks.firstWhere((b) => b.name == 'تتمة دانيال');
      final selected = [matthew, addDaniel]; // 28 + 3 = 31 chapters

      expect(ReadingPlansData.countChaptersForBooks(selected), 31);

      final plan = ReadingPlansData.buildCustomPlan(
        title: '',
        selectedBooks: selected,
        totalDays: 10,
      );

      expect(plan.isCustom, isTrue);
      expect(plan.totalDays, 10);
      expect(plan.days.length, 10);
      expect(plan.title, contains('2 أسفار'));

      final flattened = plan.days.expand((d) => d.readings).toList();
      expect(flattened.length, 31);
      for (final day in plan.days) {
        expect(day.readings, isNotEmpty);
      }
      final danielChapters = flattened
          .where((r) => r.book == 'تتمة دانيال')
          .map((r) => r.chapter)
          .toList();
      expect(danielChapters, [3, 13, 14]);
    });

    test('ReadingPlan serialization and ReadingPlanService CRUD persist across init', () async {
      final mark = newTestamentBooks.firstWhere((b) => b.name == 'مرقس');
      final plan = ReadingPlansData.buildCustomPlan(
        title: 'إنجيل مرقس في 8 أيام',
        selectedBooks: [mark],
        totalDays: 8,
      );

      await ReadingPlanService.addCustomPlan(plan);
      expect(ReadingPlanService.getActivePlan().id, plan.id);
      expect(ReadingPlanService.getCustomPlans().length, 1);
      expect(
        ReadingPlanService.getAllPlans().first.id,
        plan.id,
      );

      // Simulate fresh app restart
      await ReadingPlanService.init();
      final reloaded = ReadingPlanService.getActivePlan();
      expect(reloaded.id, plan.id);
      expect(reloaded.title, 'إنجيل مرقس في 8 أيام');
      expect(reloaded.isCustom, isTrue);
      expect(reloaded.totalDays, 8);
      expect(reloaded.days.expand((d) => d.readings).length, 16);

      // Delete custom plan restores fallback default plan
      await ReadingPlanService.deleteCustomPlan(plan.id);
      expect(ReadingPlanService.getCustomPlans(), isEmpty);
      expect(
        ReadingPlanService.getActivePlan().id,
        ReadingPlansData.defaultPlan.id,
      );
    });
  });

  group('ReadingPlanScreen & CreateReadingPlanSheet widgets', () {
    testWidgets('ReadingPlanScreen title is خطط القراءة with add icon instead of share', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: ReadingPlanScreen()),
      );
      await tester.pump();

      expect(find.text('خطط القراءة'), findsOneWidget);
      expect(find.text('خطط القراءة والتحديات'), findsNothing);
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byIcon(Icons.add_rounded),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byIcon(Icons.share_outlined),
        ),
        findsNothing,
      );
    });

    testWidgets('CreateReadingPlanSheet enforces max days <= selected chapters and returns request', (tester) async {
      CustomPlanRequest? result;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: ElevatedButton(
                  onPressed: () async {
                    result = await showModalBottomSheet<CustomPlanRequest>(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => const CreateReadingPlanSheet(),
                    );
                  },
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      // Search for راعوث (4 chapters) while default days is 30 -> warns max days is 4
      final searchField = find.widgetWithText(TextField, 'ابحث عن سفر...');
      await tester.enterText(searchField, 'راعوث');
      await tester.pump();

      await tester.tap(
        find.descendant(
          of: find.byType(GridView),
          matching: find.text('راعوث'),
        ),
      );
      await tester.pump();

      expect(find.text('1 سفر • 4 أصحاح'), findsOneWidget);
      expect(
        find.textContaining('الحد الأقصى لعدد الأيام هو عدد الأصحاحات المختارة (4 يوم)'),
        findsOneWidget,
      );

      // Tap quick fix button 'ضبط (4)' -> removes warning and enables creation
      await tester.tap(find.text('ضبط (4)'));
      await tester.pump();

      expect(
        find.textContaining('الحد الأقصى لعدد الأيام'),
        findsNothing,
      );

      await tester.tap(find.text('إعداد الخطة (4 أصحاحاً على 4 يوم)'));
      await tester.pumpAndSettle();

      expect(result, isNotNull);
      expect(result!.selectedBooks.map((b) => b.name).toList(), ['راعوث']);
      expect(result!.totalDays, 4);
    });

    testWidgets('Full ReadingPlanScreen create flow shows 3s loading dialog and activates new custom plan on phone width', (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(home: ReadingPlanScreen()),
      );
      await tester.pump();

      await tester.tap(find.byIcon(Icons.add_rounded));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'ابحث عن سفر...'),
        'راعوث',
      );
      await tester.pump();

      await tester.tap(
        find.descendant(
          of: find.byType(GridView),
          matching: find.text('راعوث'),
        ),
      );
      await tester.pump();

      await tester.tap(find.text('ضبط (4)'));
      await tester.pump();

      await tester.tap(find.text('إعداد الخطة (4 أصحاحاً على 4 يوم)'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('جاري إعداد الخطة...'), findsOneWidget);

      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      expect(find.text('جاري إعداد الخطة...'), findsNothing);
      expect(find.text('خطة راعوث (4 يوماً)'), findsOneWidget);
      expect(find.text('مخصصة'), findsOneWidget);
      expect(ReadingPlanService.getActivePlan().isCustom, isTrue);
      expect(ReadingPlanService.getActivePlan().totalDays, 4);
    });
  });
}
