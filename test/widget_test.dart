// This is a basic Flutter widget test for the Doctor Appointment App.

import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:prueba/main.dart';

void main() {
  testWidgets('Doctor Appointment App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const DoctorAppointmentApp());

    // Verify that the app loads with the correct title.
    expect(find.text('Agendar Cita'), findsOneWidget);
    expect(find.text('Citas'), findsOneWidget);
    expect(find.text('Configuración'), findsOneWidget);

    // Verify that we can find the patient name text field.
    expect(find.byType(CupertinoTextField), findsOneWidget);
  });
}
