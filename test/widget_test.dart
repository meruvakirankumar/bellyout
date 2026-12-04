import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:belly_burn_app/main.dart';
import 'package:belly_burn_app/providers/workout_provider.dart';

void main() {
  testWidgets('BellyBurnApp renders home screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => WorkoutProvider(),
        child: const BellyBurnApp(),
      ),
    );
    expect(find.text("Let's Burn 🔥"), findsOneWidget);
  });
}
