import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sand_valley/screens/Communicate/Communicate-call.dart';
import 'package:sand_valley/screens/Fertilizer/Fertilizer.description.dart';
import 'package:sand_valley/screens/Insecticide/Insecticide.description.dart';
import 'package:sand_valley/screens/seeds/seed-description.dart';
import 'package:sand_valley/theme/app_theme.dart';
import 'package:sand_valley/widgets/animations.dart';
import 'package:sand_valley/widgets/basicContainer.dart';
import 'package:sand_valley/widgets/customWidget2.dart';
import 'package:sand_valley/widgets/customWidget2Reversed.dart';

const _longName = 'سماد النيتروجين المركب عالي الكفاءة للمحاصيل الحقلية والخضروات والفاكهة';
const _longText = 'هذا وصف طويل جداً للمنتج يشرح طريقة الاستخدام والجرعات الموصى بها ومواعيد الإضافة. '
    'يضاف السماد على دفعتين خلال موسم النمو مع الري المنتظم وتجنب الإضافة في الأجواء شديدة الحرارة. '
    'يحفظ بعيداً عن الرطوبة وأشعة الشمس المباشرة وفي مكان جيد التهوية بعيداً عن متناول الأطفال.';

/// Pumps [page] on a [size] screen with [textScale] and route [args]; fails on any layout exception.
Future<void> pumpPage(
  WidgetTester tester,
  Widget page,
  Map<String, dynamic> args, {
  Size size = const Size(360, 640),
  double textScale = 1.2,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      onGenerateRoute: (_) => MaterialPageRoute(builder: (_) => page, settings: RouteSettings(arguments: args)),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  const sizes = {
    'small phone 320x480': Size(320, 480),
    'phone 360x640': Size(360, 640),
    'landscape 640x360': Size(640, 360),
    'tablet 800x1280': Size(800, 1280),
  };

  for (final entry in sizes.entries) {
    group('no overflow on ${entry.key}', () {
      testWidgets('seed description', (tester) async {
        await pumpPage(
          tester,
          const SeedDescriptionPage(),
          {'typeName': _longName, 'company': _longName, 'description': _longText},
          size: entry.value,
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('fertilizer description', (tester) async {
        await pumpPage(
          tester,
          const FertilizerDescriptionPage(),
          {'name': _longName, 'company': _longName, 'description': _longText},
          size: entry.value,
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('insecticide description', (tester) async {
        await pumpPage(
          tester,
          const InsecticideDescriptionPage(),
          {'typeName': _longName, 'typeCompany': _longName, 'typeDescription': _longText},
          size: entry.value,
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('engineer call page', (tester) async {
        await pumpPage(
          tester,
          const CallPage(),
          {'name': _longName, 'phone': '01000000000'},
          size: entry.value,
        );
        expect(tester.takeException(), isNull);
      });
    });
  }

  testWidgets('list cards with long names do not overflow on a narrow screen', (tester) async {
    await pumpPage(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: Column(
            children: [
              CustomWidget2(
                text: _longName,
                image: 'assets/images/seeds-img.png',
                routeName: '/x',
                arguments: const {},
                customColor: Colors.orange,
                customBorderColor: Colors.green,
              ),
              CustomWidget2Reversed(
                text: _longName,
                image: 'assets/images/seeds-img.png',
                routeName: '/x',
                arguments: const {},
                customColor: Colors.orange,
                customBorderColor: Colors.green,
                animationIndex: 1,
              ),
              const Basiccontainer(text: _longName, color: Colors.green),
            ],
          ),
        ),
      ),
      {},
      size: const Size(320, 640),
    );
    expect(tester.takeException(), isNull);
  });

  group('animations', () {
    testWidgets('FadeSlideIn ends fully visible and in place', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: FadeSlideIn(index: 3, dx: 24, child: Text('hello'))));
      final fade = find.ancestor(of: find.text('hello'), matching: find.byType(Opacity));
      expect(tester.widget<Opacity>(fade.first).opacity, 0);
      await tester.pump(const Duration(seconds: 2));
      expect(tester.widget<Opacity>(fade.first).opacity, 1);
    });

    testWidgets('FadeSlideIn skips motion when animations are disabled', (tester) async {
      await tester.pumpWidget(const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: MaterialApp(home: FadeSlideIn(index: 5, child: Text('hi'))),
      ));
      final fade = find.ancestor(of: find.text('hi'), matching: find.byType(Opacity));
      expect(tester.widget<Opacity>(fade.first).opacity, 1);
    });

    testWidgets('PressableScale shrinks while pressed and still taps', (tester) async {
      var taps = 0;
      await tester.pumpWidget(MaterialApp(
        home: Center(child: PressableScale(onTap: () => taps++, child: const SizedBox(width: 80, height: 80))),
      ));
      final gesture = await tester.startGesture(tester.getCenter(find.byType(PressableScale)));
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale, lessThan(1));
      await gesture.up();
      await tester.pump(const Duration(milliseconds: 200));
      expect(taps, 1);
      expect(tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale, 1);
    });
  });
}
