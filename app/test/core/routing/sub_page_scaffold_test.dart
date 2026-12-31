import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/routing/sub_page_scaffold.dart';
import 'package:spectra_ui/spectra_ui.dart';

Widget _themed(Widget child) => MaterialApp(
  builder: (context, child) => SpectraTheme(
    colors: SpectraColors.light,
    brightness: Brightness.light,
    child: child!,
  ),
  home: child,
);

void main() {
  testWidgets('it shows a title and a back button', (tester) async {
    await tester.pumpWidget(
      _themed(
        const SubPageScaffold(
          title: 'Slot 3',
          children: <Widget>[Text('body')],
        ),
      ),
    );
    expect(find.text('Slot 3'), findsOneWidget);
    expect(find.text('body'), findsOneWidget);
    expect(find.byType(BackButton), findsOneWidget);
  });

  testWidgets('back on a sub-page still goes through PopScope', (tester) async {
    var attempts = 0;
    await tester.pumpWidget(
      _themed(
        PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) attempts++;
          },
          child: const SubPageScaffold(
            title: 'Guarded',
            children: <Widget>[Text('edits')],
          ),
        ),
      ),
    );
    await tester.tap(find.byType(BackButton));
    await tester.pump();
    expect(attempts, 1, reason: 'the guard saw the back tap');
    expect(
      find.text('edits'),
      findsOneWidget,
      reason: 'and it blocked the pop',
    );
  });
}
