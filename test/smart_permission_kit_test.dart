import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_permission_kit/smart_permission_kit.dart';

void main() {
  group('SmartPermissionController & Rationale/Recovery flows', () {
    testWidgets(
        'shows Bangla rationale before OS prompt and grants cleanly on Continue',
        (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final gateway = FakePermissionGateway();
      final controller = SmartPermissionController(gateway: gateway);
      await controller.init();

      bool? grantedResult;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  grantedResult = await controller.ensureGranted(
                    context,
                    SmartPermissionType.camera,
                    isBangla: true,
                  );
                },
                child: const Text('Scan'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Scan'));
      await tester.pumpAndSettle();

      // Bangla rationale sheet appears first
      expect(find.text('ক্যামেরা'), findsOneWidget);
      await tester.tap(find.text('এগিয়ে যান'));
      await tester.pumpAndSettle();

      expect(grantedResult, isTrue);
      expect(controller.statusOf(SmartPermissionType.camera).isGranted, isTrue);
    });

    testWidgets('opens App Settings recovery sheet when permanently denied',
        (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final gateway = FakePermissionGateway(
        initialStatuses: <SmartPermissionType, SmartPermissionStatus>{
          SmartPermissionType.microphone:
              SmartPermissionStatus.permanentlyDenied,
        },
      );
      final controller = SmartPermissionController(gateway: gateway);
      await controller.init(
        preload: <SmartPermissionType>[SmartPermissionType.microphone],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PermissionSettingsTile(
              controller: controller,
              type: SmartPermissionType.microphone,
              isBangla: true,
            ),
          ),
        ),
      );

      expect(find.text('বন্ধ আছে'), findsOneWidget);

      await tester.tap(find.byType(PermissionSettingsTile));
      await tester.pumpAndSettle();

      expect(find.textContaining('পারমিশন বন্ধ রয়েছে'), findsOneWidget);
      // Simulate user granting permission while in system settings
      gateway.setStatus(
        SmartPermissionType.microphone,
        SmartPermissionStatus.granted,
      );
      await tester.tap(find.text('অ্যাপ সেটিংস খুলুন'));
      await tester.pumpAndSettle();

      expect(gateway.openSettingsCallCount, 1);
      expect(find.text('অনুমোদিত'), findsOneWidget);
    });
  });
}
