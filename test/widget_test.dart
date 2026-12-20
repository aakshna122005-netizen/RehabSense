import 'package:flutter_test/flutter_test.dart';
import 'package:rehabsense_app/main.dart';
import 'package:rehabsense_app/repositories/prescription_repository.dart';

void main() {
  testWidgets('RehabSense App initial route displays Login Screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump();

    // Verify initial screen contains RehabSense login elements
    expect(find.text('Rehab Sense'), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Activate account'), findsOneWidget);
  });

  test('PrescriptionRepository loads today doctor prescriptions', () async {
    final prescriptions = await PrescriptionRepository.getTodayPrescriptions();
    expect(prescriptions.isNotEmpty, isTrue);
    expect(prescriptions.length, 2);

    final firstRx = prescriptions.first;
    expect(firstRx.exerciseName, 'Seated arm raise');
    expect(firstRx.sets, 3);
    expect(firstRx.reps, 10);

    final exercise = PrescriptionRepository.getExerciseForPrescription(firstRx);
    expect(exercise, isNotNull);
    expect(exercise?.instructions.isNotEmpty, isTrue);
  });
}
