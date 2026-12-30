// Integration test untuk App Sampah
//
// Test ini membuat instance AppSampah dan memverifikasi basic UI structure
// Untuk fitur-fitur yang lebih kompleks, buat test file terpisah

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app_sampah/main.dart';

void main() {
  testWidgets('App Sampah - Verify basic app structure', (WidgetTester tester) async {
    // Build AppSampah widget dan trigger frame
    await tester.pumpWidget(const AppSampah());

    // Verifikasi app title dan basic structure
    expect(find.text('App Sampah – Petugas'), findsOneWidget);
    
    // Verifikasi scaffold dengan center text widget
    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.byType(Center), findsOneWidget);
    
    // TODO: Add more specific tests saat features dikembangkan:
    // - Test authentication flow (login_page)
    // - Test navigation dengan go_router
    // - Test BLoC state management
    // - Test API integration dengan core_network
  });
}
