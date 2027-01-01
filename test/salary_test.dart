import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trustedmaid/core/di/injection_container.dart' as di;
import 'package:trustedmaid/features/maid_services/domain/entities/location_entity.dart';
import 'package:trustedmaid/features/maid_services/presentation/screens/shift_selection_screen.dart';

/// Accepts every enquiry and keeps the last one. Nothing leaves the test.
class FakeServer implements HttpClientAdapter {
  Map<String, dynamic> enquiry = {};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    enquiry = Map<String, dynamic>.from(options.data as Map);
    return ResponseBody.fromString(
      '{"statusCode": 200, "message": "ok", "data": null, "error": ""}',
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late FakeServer server;

  setUp(() async {
    await di.sl.reset();
    await di.init();
    di.sl<Dio>().httpClientAdapter = server = FakeServer();
  });

  /// Answers the questions from the hours on, and submits.
  Future<void> estimate(
    WidgetTester tester, {
    required String service,
    required String area,
    required List<String> answers,
  }) async {
    tester.view.physicalSize = const Size(411, 1600);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 0.5;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      MaterialApp(
        home: ShiftSelectionScreen(
          service: {'title': service},
          selectedLocation: LocationEntity(id: 1, displayName: area),
        ),
      ),
    );
    for (final answer in answers) {
      await tester.tap(find.text(answer));
      await tester.pumpAndSettle();
    }
    await tester.enterText(find.byType(TextFormField).at(0), 'Test');
    await tester.enterText(find.byType(TextFormField).at(1), '9000000000');
    await tester.tap(find.text('Calculate Salary & Submit Enquiry'));
    await tester.pumpAndSettle();
  }

  for (final area in ['Bandra, Mumbai', 'Kalyan, Thane']) {
    testWidgets('a house maid costs the same in $area', (tester) async {
      await estimate(
        tester,
        service: 'House Maid',
        area: area,
        answers: ['8 Hrs', '2 BHK', '3 to 4 Members'],
      );
      expect(find.text('₹16,000 - ₹17,000'), findsOneWidget);
    });
  }

  testWidgets('home size and members both raise the rate', (tester) async {
    await estimate(
      tester,
      service: 'House Maid',
      area: 'Bandra, Mumbai',
      answers: ['4 Hrs', '3 BHK (+5% admin fee)', '5 to 6 Members (+10%)'],
    );
    expect(find.text('₹11,550 - ₹13,860'), findsOneWidget);
    expect(server.enquiry['message'], contains('Home Size: 3 BHK\n'));
    expect(
      server.enquiry['message'],
      contains('People/Members: 5 to 6 Members\n'),
    );
  });

  testWidgets('a cook is not priced by home size', (tester) async {
    await estimate(
      tester,
      service: 'Cook for Home',
      area: 'Bandra, Mumbai',
      answers: ['4 Hrs', '7+ People (+30%)'],
    );
    expect(find.text('₹13,000 - ₹15,600'), findsOneWidget);
    expect(server.enquiry['message'], isNot(contains('Home Size')));
  });
}
