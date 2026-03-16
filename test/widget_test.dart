import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_scan_app_v2/screens/historial_screen.dart';
import 'package:qr_scan_app_v2/services/qr_service.dart';

void main() {
  testWidgets('HistorialScreen muestra mensaje vacío',
      (WidgetTester tester) async {
    final service = QRService();
    await tester.pumpWidget(
      MaterialApp(
        home: HistorialScreen(service: service),
      ),
    );
    expect(find.text('Sin escaneos aún'), findsOneWidget);
  });
}
