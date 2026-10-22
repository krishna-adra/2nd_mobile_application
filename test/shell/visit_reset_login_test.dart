import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:second_careers/app/auth/login_screen.dart';
import 'package:second_careers/app/common/app_providers.dart';
import 'package:second_careers/app/common/app_routes.dart';
import 'package:second_careers/json/common/auth_json.dart';
import 'package:second_careers/json/professional/tour_json.dart';
import 'package:second_careers/store/common/signup_store.dart';

import '../support/memory_role_storage.dart';
import '../support/memory_token_storage.dart';
import '../support/recording_client.dart';

Widget _backPage(BuildContext context) => Scaffold(
  body: TextButton(
    onPressed: () => Navigator.pop(context),
    child: const Text('Back'),
  ),
);

void main() {
  late AuthJson authData;
  late TourJson tourData;
  late SignupStore signup;

  setUpAll(() async {
    authData = await AuthJson.load();
    tourData = await TourJson.load();
  });

  Future<void> pumpLogin(
    WidgetTester tester, {
    bool dirtySignup = false,
  }) async {
    tester.view.physicalSize = const Size(1125, 2436);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final providers = buildAppProviders(
      api: RecordingBackend().api,
      tokens: MemoryTokenStorage(),
      authData: authData,
      tourData: tourData,
      hasToken: false,
      roleStorage: MemoryRoleStorage(),
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: providers,
        child: MaterialApp(
          home: dirtySignup
              ? Builder(
                  builder: (context) => TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => const LoginScreen(),
                      ),
                    ),
                    child: const Text('Open login'),
                  ),
                )
              : const LoginScreen(),
          routes: const {
            AppRoutes.pathway: _backPage,
            AppRoutes.forgotPassword: _backPage,
          },
        ),
      ),
    );
    await tester.pump();
    signup = Provider.of<SignupStore>(
      tester.element(find.byType(MaterialApp)),
      listen: false,
    );
    if (!dirtySignup) return;
    signup.resumeFrom('old@example.com', authData.professionalSteps.first);
    await tester.tap(find.text('Open login'));
    await tester.pumpAndSettle();
  }

  List<String> fieldTexts(WidgetTester tester) => [
    for (final f in tester.widgetList<TextField>(find.byType(TextField)))
      f.controller?.text ?? '',
  ];

  testWidgets(
    'typed email and password are gone after visiting Sign up and coming back',
    (tester) async {
      await pumpLogin(tester);
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'someone@example.com');
      await tester.enterText(fields.at(1), 'secret-123');
      expect(fieldTexts(tester), ['someone@example.com', 'secret-123']);

      await tester.tap(find.text('Sign up'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Back'));
      await tester.pumpAndSettle();

      expect(fieldTexts(tester), ['', '']);
    },
  );

  testWidgets(
    'validation errors are cleared after the forgot password round trip',
    (tester) async {
      await pumpLogin(tester);
      await tester.tap(find.text('Sign in securely'));
      await tester.pump();
      final errored = tester.widgetList<Text>(find.byType(Text)).length;

      await tester.tap(find.text('Forgot password?'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Back'));
      await tester.pumpAndSettle();
      expect(
        tester.widgetList<Text>(find.byType(Text)).length,
        lessThan(errored),
      );
    },
  );

  testWidgets('a signup left in the store is cleared when Login opens', (
    tester,
  ) async {
    await pumpLogin(tester, dirtySignup: true);
    expect(signup.email, isEmpty);
    expect(signup.completed, isEmpty);
  });
}
