import 'package:a_health_patient/core/theme.dart';
import 'package:a_health_patient/screens/profile_editor_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'fixtures/profile_fixture.dart';

void main() {
  for (final scale in [1.0, 1.3]) {
    for (final dark in [false, true]) {
      testWidgets('profile actions remain above keyboard $scale $dark',
          (tester) async {
        FlutterSecureStorage.setMockInitialValues({});
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1;
        tester.view.viewInsets = const FakeViewPadding(bottom: 260);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetViewInsets);
        for (final medical in [false, true]) {
          await tester.pumpWidget(MaterialApp(
              theme: dark ? buildDarkTheme() : buildTheme(),
              builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: TextScaler.linear(scale)),
                  child: child!),
              home: ProfileEditorScreen(
                  account: syntheticProfileAccount,
                  profile: syntheticPatientProfile,
                  repository: ProfileFixture(),
                  medical: medical)));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          final save = find.text('Hifadhi mabadiliko');
          expect(save, findsOneWidget);
          expect(tester.getRect(save).bottom, lessThanOrEqualTo(380));
          final field = find.byType(TextFormField).first;
          for (var i = 0;
              i < 12 && field.hitTestable().evaluate().isEmpty;
              i++) {
            await tester.drag(find.byType(ListView), const Offset(0, -60));
            await tester.pumpAndSettle();
          }
          expect(field.hitTestable(), findsOneWidget);
          await tester.tap(field.hitTestable());
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(tester.getRect(save).bottom, lessThanOrEqualTo(380));
          await tester.pumpWidget(const SizedBox.shrink());
        }
      });
    }
  }
}
