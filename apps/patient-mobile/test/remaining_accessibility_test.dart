import 'package:a_health_patient/core/api.dart';
import 'package:a_health_patient/core/app_preferences.dart';
import 'package:a_health_patient/core/theme.dart';
import 'package:a_health_patient/features/account/account_kit.dart';
import 'package:a_health_patient/screens/checkins_screen.dart';
import 'package:a_health_patient/screens/education_screen.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('actionable article and check-in cards retain accessible names',
      (tester) async {
    FlutterSecureStorage.setMockInitialValues({});
    final semantics = tester.ensureSemantics();
    try {
      Api.connectivityProbeForTesting = () async => true;
      final dio = Dio();
      dio.interceptors.add(InterceptorsWrapper(onRequest: (request, handler) {
        final path = Uri.parse(request.path).path;
        handler
            .resolve(Response(requestOptions: request, statusCode: 200, data: {
          'data': path.endsWith('/education/articles')
              ? [
                  {
                    'slug': 'synthetic',
                    'title': 'Synthetic article title',
                    'summary': 'Synthetic summary'
                  }
                ]
              : path.endsWith('/check-ins')
                  ? [
                      {'id': 'synthetic-checkin', 'status': 'due'}
                    ]
                  : []
        }));
      }));
      Api.useDioForTesting(dio);
      addTearDown(() {
        Api.useDioForTesting(null);
        Api.connectivityProbeForTesting = null;
      });
      for (final entry in <(Widget, String)>[
        (const EducationScreen(), 'Synthetic article title'),
        (const CheckInsScreen(), 'Daktari anataka kujua hali yako'),
      ]) {
        await tester
            .pumpWidget(MaterialApp(theme: buildTheme(), home: entry.$1));
        await tester.pumpAndSettle();
        expect(find.bySemanticsLabel(entry.$2), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('opt-in accessible buttons use palette action roles',
      (tester) async {
    FlutterSecureStorage.setMockInitialValues({});
    for (final dark in [false, true]) {
      for (final mode in ColorVisionMode.values) {
        await AppPreferences.instance.setColorVision(mode);
        await AppPreferences.instance.setSolidSurfaces(true);
        await tester.pumpWidget(MaterialApp(
            theme: dark ? buildDarkTheme() : buildTheme(),
            home: AccountScaffold(
                paletteAware: true,
                appBar: AppBar(),
                body: AccountButton(
                    onPressed: () {}, child: const Text('Synthetic action')))));
        await tester.pumpAndSettle();
        final context = tester.element(find.byType(AccountButton));
        final palette = AppPalette.of(context);
        final button = tester.widget<FilledButton>(find.byType(FilledButton));
        expect(button.style!.foregroundColor!.resolve({}), palette.onAction);
        final surface = tester.widget<Container>(find
            .descendant(
                of: find.byType(AccountButton),
                matching: find.byType(Container))
            .first);
        final decoration = surface.decoration! as BoxDecoration;
        expect(decoration.color, palette.action);
        expect(decoration.gradient, isNull);
        expect(decoration.boxShadow, isNull);
      }
    }
    await AppPreferences.instance.setColorVision(ColorVisionMode.standard);
    await AppPreferences.instance.setSolidSurfaces(false);
  });
}
