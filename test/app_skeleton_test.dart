import 'package:darzi_register/widgets/skeleton_scope.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skeletonizer/skeletonizer.dart';

class _Harness extends StatefulWidget {
  const _Harness();

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  bool loading = true;
  String content = 'old data';

  void finishLoading(String value) {
    setState(() {
      content = value;
      loading = false;
    });
  }

  void silentRefresh(String value) {
    setState(() => content = value);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Column(
          children: <Widget>[
            TextButton(
              onPressed: () => finishLoading('new data'),
              child: const Text('finish'),
            ),
            TextButton(
              onPressed: () => silentRefresh('silent data'),
              child: const Text('silent'),
            ),
            AppSkeleton(isLoading: loading, child: Text(content)),
          ],
        ),
      ),
    );
  }
}

Finder get skeletonFinder =>
    find.byWidgetPredicate((Widget widget) => widget is Skeletonizer);

/// During the cross-fade both the outgoing (enabled) and incoming (disabled)
/// skeletonizers are mounted, so check whether any is enabled.
bool skeletonEnabled(WidgetTester tester) => skeletonFinder.evaluate().any(
  (Element element) => (element.widget as Skeletonizer).enabled,
);

void main() {
  setUp(AppSkeleton.resetFirstLoadForTesting);

  testWidgets('first load waits ~300 ms before showing a skeleton', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const _Harness());
    await tester.pump(const Duration(milliseconds: 50));
    expect(skeletonEnabled(tester), isFalse);

    await tester.pump(const Duration(milliseconds: 300));
    expect(skeletonEnabled(tester), isTrue);

    await tester.tap(find.text('finish'));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(skeletonEnabled(tester), isFalse);
    expect(find.text('new data'), findsOneWidget);
  });

  testWidgets('fast first load never shows the skeleton', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const _Harness());
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.text('finish'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(skeletonEnabled(tester), isFalse);
  });

  testWidgets('later refreshes never bring the skeleton back', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const _Harness());
    await tester.pump(const Duration(milliseconds: 350));
    await tester.tap(find.text('finish'));
    await tester.pumpAndSettle();
    expect(skeletonEnabled(tester), isFalse);

    await tester.tap(find.text('silent'));
    await tester.pumpAndSettle();
    expect(skeletonEnabled(tester), isFalse);
    expect(find.text('silent data'), findsOneWidget);
  });

  testWidgets('reduced motion uses static bones and no cross-fade', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: const _Harness(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 350));

    final Skeletonizer skeletonizer = tester.widget<Skeletonizer>(
      skeletonFinder,
    );
    expect(skeletonizer.effect, isA<SolidColorEffect>());
    expect(
      tester.widget<AnimatedSwitcher>(find.byType(AnimatedSwitcher)).duration,
      Duration.zero,
    );
  });
}
