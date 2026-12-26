import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/app/theme.dart';
import 'package:soretoday/features/launch/launch_logic.dart';
import 'package:soretoday/features/launch/launch_splash.dart';

void main() {
  const splash = Key('launch-splash');

  Widget app({bool reduceMotion = false}) => MaterialApp(
    theme: appTheme(Brightness.light),
    home: const Scaffold(body: Center(child: _Counter())),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
      child: LaunchSplash(child: child!),
    ),
  );

  testWidgets('plays over the app, then leaves it as it was', (tester) async {
    await tester.pumpWidget(app());
    expect(find.byKey(splash), findsOneWidget);
    // The app underneath is live during the animation.
    tester.state<_CounterState>(find.byType(_Counter)).bump();
    await tester.pump(LaunchTimes.total);
    await tester.pump(const Duration(milliseconds: 16));
    expect(find.byKey(splash), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('a tap skips it', (tester) async {
    await tester.pumpWidget(app());
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(splash));
    await tester.pump();
    expect(find.byKey(splash), findsNothing);
  });

  testWidgets('does not play with reduced motion', (tester) async {
    await tester.pumpWidget(app(reduceMotion: true));
    expect(find.byKey(splash), findsNothing);
    expect(find.text('0'), findsOneWidget);
  });
}

class _Counter extends StatefulWidget {
  const _Counter();

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  int _count = 0;

  void bump() => setState(() => _count++);

  @override
  Widget build(BuildContext context) => Text('$_count');
}
