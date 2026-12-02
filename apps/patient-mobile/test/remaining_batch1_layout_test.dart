import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:a_health_patient/core/app_preferences.dart';
import 'package:a_health_patient/core/patient_care.dart';
import 'package:a_health_patient/core/theme.dart';
import 'package:a_health_patient/screens/front_desk_screen.dart';
import 'package:a_health_patient/screens/care_continuity_screen.dart';
import 'package:a_health_patient/screens/appointment_reschedule_screen.dart';
import 'package:a_health_patient/screens/referrals_screen.dart';
import 'front_desk_test.dart' as desk;
import 'care_continuity_test.dart' as care;
import 'appointment_reschedule_test.dart' as slots;
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final size in [const Size(360,640), const Size(430,932)]) {
    for (final scale in [1.0,1.3]) {
      testWidgets('remaining batch 1 layout $size $scale', (tester) async {
        FlutterSecureStorage.setMockInitialValues({});
        await desk.syntheticLogin('patient-a');
        tester.view.physicalSize=size; tester.view.devicePixelRatio=1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        for (final dark in [false,true]) {
          for (final plain in [false,true]) {
            await AppPreferences.instance.setSolidSurfaces(plain);
            await AppPreferences.instance.setReduceMotion(plain);
            await AppPreferences.instance.setColorVision(plain ? ColorVisionMode.highContrast : ColorVisionMode.standard);
            final screens=<Widget>[
              FrontDeskScreen(repository: desk.repository()),
              CareContinuityScreen(repository: care.FakeCare(care.payload(populated:true))),
              AppointmentRescheduleScreen(appointmentId:'appointment-1', repository:PatientCareRepository(get:(path,{query})async=>slots.options())),
              ReferralsScreen(loadReferrals:()async=>[{'id':'synthetic-reference','status':'accepted','destination':{'facility':{'name':'Synthetic receiving facility with a long name'}}}]),
            ];
            for(final screen in screens) {
              await tester.pumpWidget(MaterialApp(theme:dark ? buildDarkTheme() : buildTheme(),
                builder:(context,child)=>MediaQuery(data:MediaQuery.of(context).copyWith(textScaler:TextScaler.linear(scale),highContrast:plain),child:child!),home:screen));
              await tester.pumpAndSettle();
              expect(tester.takeException(),isNull,reason:'$screen $dark $plain');
              await tester.drag(find.byType(ListView).first,const Offset(0,-400));
              await tester.pumpAndSettle();
              expect(tester.takeException(),isNull);
              await tester.pumpWidget(const SizedBox.shrink());
            }
          }
        }
        await AppPreferences.instance.setSolidSurfaces(false);
        await AppPreferences.instance.setReduceMotion(false);
        await AppPreferences.instance.setColorVision(ColorVisionMode.standard);
      });
    }
  }
}
