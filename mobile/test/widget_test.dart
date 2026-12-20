import 'package:flutter_test/flutter_test.dart';
import 'package:repairlens_mobile/main.dart';

void main() {
  testWidgets('renders RepairLens placeholder home screen', (tester) async {
    await tester.pumpWidget(const RepairLensApp());

    expect(find.text('RepairLens'), findsWidgets);
    expect(
      find.text('Smartphone diagnostic workspace initialized.'),
      findsOneWidget,
    );
  });
}
