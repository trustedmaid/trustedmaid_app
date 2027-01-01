import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trustedmaid/core/di/injection_container.dart' as di;
import 'package:trustedmaid/features/maid_services/domain/usecases/search_locations_usecase.dart';
import 'package:trustedmaid/features/maid_services/presentation/screens/maid_service_detail_screen.dart';
import 'package:trustedmaid/features/profile/presentation/screens/maid_registration_screen.dart';

/// Stands in for https://api.trustedmaid.in and answers in its format.
class FakeServer implements HttpClientAdapter {
  static const areas = [
    {'id': 1, 'display_name': 'Churchgate, Mumbai, Maharashtra'},
    {'id': 28, 'display_name': 'Andheri, Mumbai, Maharashtra'},
    {'id': 30, 'display_name': 'Andheri West, Mumbai, Maharashtra'},
    {'id': 33, 'display_name': 'Powai, Mumbai, Maharashtra'},
    {'id': 607, 'display_name': 'Powai, Mumbai, Maharashtra'},
  ];

  bool isDown = false;

  /// How long the answer to a search takes, when it is not immediate.
  final delays = <String, Duration>{};

  /// What the app sent to be stored: the path, and the fields.
  final sent = <String, Map<String, dynamic>>{};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (isDown) {
      throw DioException.connectionError(requestOptions: options, reason: '');
    }
    if (options.method == 'POST') {
      final data = options.data;
      sent[options.uri.path] = data is FormData
          ? Map.fromEntries(data.fields)
          : Map<String, dynamic>.from(data as Map);
      return _reply(null);
    }
    final query = options.uri.queryParameters['q'] ?? '';
    if (delays[query] case final delay?) await Future<void>.delayed(delay);
    return _reply([
      for (final area in areas)
        if ('${area['display_name']}'.toLowerCase().contains(
          query.toLowerCase(),
        ))
          area,
    ]);
  }

  ResponseBody _reply(Object? data) => ResponseBody.fromString(
    jsonEncode({'statusCode': 200, 'message': 'ok', 'data': data, 'error': ''}),
    200,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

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

  Future<void> open(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(411, 1600);
    tester.view.devicePixelRatio = 1;
    // Letters are about twice as wide in tests as in the app.
    tester.platformDispatcher.textScaleFactorTestValue = 0.5;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(MaterialApp(home: screen));
    await tester.pumpAndSettle();
  }

  /// Types into the field with this hint and waits for the answer, and for the
  /// entrance animations that a longer form starts.
  Future<void> search(WidgetTester tester, String hint, String text) async {
    await tester.enterText(find.widgetWithText(TextFormField, hint), text);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  }

  Future<void> tapOn(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  test('reads the list from the reply and shows each name once', () async {
    final result = await di.sl<SearchLocationsUseCase>()('powai');

    expect(result.getOrElse(() => []).map((area) => area.id), [33]);
  });

  group('a customer', () {
    const hint = 'Search locality (e.g. Bandra, Thane)';

    Future<void> openSearch(WidgetTester tester) async {
      await open(tester, const MaidServiceDetailScreen(serviceIndex: 0));
      await tapOn(tester, 'Check Estimated Salary');
    }

    /// From the hours to the end. Returns what staff receive.
    Future<Map<String, dynamic>?> finish(WidgetTester tester) async {
      await tapOn(tester, '4 Hrs');
      await tapOn(tester, '2 BHK');
      await tapOn(tester, '3 to 4 Members');
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Test');
      await tester.enterText(fields.at(1), '9000000000');
      await tapOn(tester, 'Calculate Salary & Submit Enquiry');
      return server.sent['/customers'];
    }

    testWidgets('sees areas before typing, then the matching ones', (
      tester,
    ) async {
      await openSearch(tester);
      expect(find.text('Popular Localities'), findsOneWidget);
      expect(find.text('Churchgate'), findsOneWidget);

      await search(tester, hint, 'andheri');
      expect(find.text('Andheri West'), findsOneWidget);
      expect(find.text('Churchgate'), findsNothing);
    });

    testWidgets('sends the area they picked', (tester) async {
      await openSearch(tester);
      await search(tester, hint, 'andheri');
      await tapOn(tester, 'Andheri West');

      final enquiry = await finish(tester);
      expect(enquiry?['location'], 'Andheri West, Mumbai, Maharashtra');
      expect(enquiry?['location_id'], 30);
    });

    testWidgets('sends the right number for a popular area', (tester) async {
      await openSearch(tester);
      await tapOn(tester, 'Bandra');

      final enquiry = await finish(tester);
      expect(enquiry?['location'], 'Bandra, Mumbai, Maharashtra');
      expect(enquiry?['location_id'], 25);
    });

    testWidgets('can use an area that is not in the list', (tester) async {
      await openSearch(tester);
      await search(tester, hint, 'Aarey Colony');
      await tapOn(tester, 'Use "Aarey Colony" anyway');

      final enquiry = await finish(tester);
      expect(enquiry?['location'], 'Aarey Colony');
      expect(enquiry?['location_id'], isNull);
    });

    testWidgets('can go on when the list does not load', (tester) async {
      server.isDown = true;
      await openSearch(tester);
      expect(find.textContaining('Exception'), findsNothing);

      server.isDown = false;
      await tapOn(tester, 'Try again');
      expect(find.text('Churchgate'), findsOneWidget);

      server.isDown = true;
      await search(tester, hint, 'andheri');
      expect(find.text('Use "andheri" anyway'), findsOneWidget);
    });

    testWidgets('never sees a slow answer to an earlier text', (tester) async {
      server.delays['church'] = const Duration(seconds: 3);
      await openSearch(tester);
      await tester.enterText(find.byType(TextFormField), 'church');
      await tester.pump(const Duration(milliseconds: 500));
      await search(tester, hint, 'andheri');

      expect(find.text('Andheri West'), findsOneWidget);
      expect(find.text('Churchgate'), findsNothing);
    });

    testWidgets('can change the area from a later step', (tester) async {
      await openSearch(tester);
      await tapOn(tester, 'Bandra');
      await tapOn(tester, '4 Hrs');
      final changeArea = find.byIcon(Icons.close_rounded).first;
      await tester.tap(changeArea);
      await tester.pumpAndSettle();

      expect(find.text('WHERE DO YOU NEED HELP?'), findsOneWidget);
    });
  });

  group('a helper', () {
    /// Fills in what the form requires. Returns what staff receive.
    Future<Map<String, dynamic>?> submit(WidgetTester tester) async {
      await tester.enterText(find.byType(TextFormField).at(0), 'Test');
      await tester.enterText(find.byType(TextFormField).at(1), '9000000000');
      await tester.ensureVisible(find.byType(Checkbox).first);
      await tester.tap(find.byType(Checkbox).first);
      await tapOn(tester, 'Submit Application');
      return server.sent['/maids'];
    }

    testWidgets('sends the city and the work areas they picked', (
      tester,
    ) async {
      await open(tester, const MaidRegistrationScreen());
      await search(tester, 'e.g. Mumbai, Andheri...', 'powai');
      await tapOn(tester, 'Powai, Mumbai, Maharashtra');

      await tapOn(tester, 'Select preferred locations...');
      expect(find.text('Churchgate'), findsOneWidget);
      await search(tester, 'Search location...', 'andheri');
      await tapOn(tester, 'Andheri');
      await tapOn(tester, 'Andheri West');

      final application = await submit(tester);
      expect(application?['current_location_id'], '33');
      expect(application?['preferred_location_ids'], '[28,30]');
    });

    testWidgets('is not put in Churchgate when they pick nothing', (
      tester,
    ) async {
      await open(tester, const MaidRegistrationScreen());
      await search(tester, 'e.g. Mumbai, Andheri...', 'My village');

      final application = await submit(tester);
      expect(application?['current_location_id'], '');
      expect(application?['preferred_location_ids'], '[]');
    });

    testWidgets('can close the form while areas are loading', (tester) async {
      server.delays['andheri'] = const Duration(seconds: 2);
      await open(tester, const MaidRegistrationScreen());
      await tester.enterText(
        find.widgetWithText(TextFormField, 'e.g. Mumbai, Andheri...'),
        'andheri',
      );
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 10));

      expect(tester.takeException(), isNull);
    });
  });
}
