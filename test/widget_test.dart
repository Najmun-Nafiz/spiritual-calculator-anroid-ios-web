import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spiritual_calculator/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('calculates, deletes digits via backspace, and toggles full scientific mode', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const SpiritualCalculatorApp());
    await tester.pumpAndSettle();

    expect(find.text('Bismillah'), findsOneWidget);

    // Type 1, 2, 3 and delete one digit with the visible Backspace icon
    await tester.tap(find.text('1'));
    await tester.tap(find.text('2'));
    await tester.tap(find.text('3'));
    await tester.pump();
    expect(find.text('123'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.backspace_outlined));
    await tester.pump();
    expect(find.text('12'), findsOneWidget);

    // Clear and test 7 × 6 = 42
    await tester.tap(find.text('AC'));
    await tester.pump();
    await tester.tap(find.text('7'));
    await tester.tap(find.text('×'));
    await tester.tap(find.text('6'));
    await tester.tap(find.text('='));
    await tester.pumpAndSettle();
    expect(find.text('42'), findsOneWidget);

    // Toggle Scientific mode on and verify Casio/Google keys render cleanly without overflow on 360x740
    await tester.tap(find.text('Sci'));
    await tester.pumpAndSettle();
    expect(find.text('Inv'), findsOneWidget);
    expect(find.text('hyp'), findsOneWidget);
    expect(find.text('Ans'), findsOneWidget);
    expect(find.text('EXP'), findsOneWidget);
    expect(find.text('nPr'), findsOneWidget);
    expect(find.text('MC'), findsOneWidget);

    // Toggle hyp + Inv to verify sinh⁻¹ appears
    await tester.tap(find.text('hyp'));
    await tester.tap(find.text('Inv'));
    await tester.pump();
    expect(find.text('sinh⁻¹'), findsOneWidget);
    expect(find.text('nCr'), findsOneWidget);
    expect(find.text('Ran#'), findsOneWidget);

    // Turn off hyp & Inv and test (2 + 3) × 4 = 20
    await tester.tap(find.text('hyp'));
    await tester.tap(find.text('Inv'));
    await tester.pump();

    await tester.tap(find.text('AC'));
    await tester.tap(find.text('('));
    await tester.tap(find.text('2'));
    await tester.tap(find.text('+'));
    await tester.tap(find.text('3'));
    await tester.tap(find.text(')'));
    await tester.tap(find.text('×'));
    await tester.tap(find.text('4'));
    await tester.tap(find.text('='));
    await tester.pumpAndSettle();
    expect(find.text('20'), findsOneWidget);

    // Open Themes tab and switch to Hinduism
    await tester.tap(find.text('Themes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hinduism'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Calculator'));
    await tester.pumpAndSettle();
    expect(find.text('|| Om Namah Shivaya ||'), findsOneWidget);

    // Open History tab and verify (2 + 3) × 4 = 20 is saved
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.text('(2 + 3) × 4'), findsOneWidget);
    expect(find.text('= 20'), findsOneWidget);
  });
}
