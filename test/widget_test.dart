import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sand_valley/theme/app_theme.dart';
import 'package:sand_valley/utils/route_args.dart';
import 'package:sand_valley/widgets/state_views.dart';

Widget host(Widget child) => MaterialApp(theme: AppTheme.light(), home: Scaffold(body: child));

void main() {
  testWidgets('AppErrorView shows the message and calls retry', (tester) async {
    var retried = 0;
    await tester.pumpWidget(host(AppErrorView(message: 'Boom', onRetry: () => retried++)));
    expect(find.text('Boom'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    expect(retried, 1);
  });

  testWidgets('AppErrorView uses Arabic label and offline icon for network errors', (tester) async {
    await tester.pumpWidget(host(AppErrorView(
      message: 'تعذر الاتصال بالخادم، تأكد من اتصالك بالإنترنت',
      arabic: true,
      onRetry: () {},
    )));
    expect(find.text('إعادة المحاولة'), findsOneWidget);
    expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);
  });

  testWidgets('AppErrorView without onRetry has no button', (tester) async {
    await tester.pumpWidget(host(const AppErrorView(message: 'x')));
    expect(find.byType(ElevatedButton), findsNothing);
  });

  testWidgets('AppEmptyView and AppLoading render', (tester) async {
    await tester.pumpWidget(host(const AppEmptyView(message: 'Nothing here')));
    expect(find.text('Nothing here'), findsOneWidget);
    await tester.pumpWidget(host(const AppLoading(label: 'Loading')));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Loading'), findsOneWidget);
  });

  testWidgets('showAppSnack shows error text', (tester) async {
    await tester.pumpWidget(host(Builder(
      builder: (c) => TextButton(onPressed: () => showAppSnack(c, 'Saved failed', error: true), child: const Text('go')),
    )));
    await tester.tap(find.text('go'));
    await tester.pump();
    expect(find.text('Saved failed'), findsOneWidget);
  });

  testWidgets('routeArgs returns an empty map instead of crashing without arguments', (tester) async {
    late Map<String, dynamic> got;
    await tester.pumpWidget(host(Builder(builder: (c) {
      got = routeArgs(c);
      return const SizedBox();
    })));
    expect(got, isEmpty);
  });
}
