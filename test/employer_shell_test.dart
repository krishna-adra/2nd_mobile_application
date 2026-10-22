import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:second_careers/app/employer/shell/employer_shell.dart';
import 'package:second_careers/services/api/api_client.dart';
import 'package:second_careers/services/employer/employer_home_service.dart';
import 'package:second_careers/services/employer/employer_pool_service.dart';
import 'package:second_careers/services/employer/employer_profile_service.dart';
import 'package:second_careers/services/professional/chatbot_service.dart';
import 'package:second_careers/services/professional/user_service.dart';
import 'package:second_careers/store/common/user_store.dart';
import 'package:second_careers/store/employer/employer_home_store.dart';
import 'package:second_careers/store/employer/employer_nav_store.dart';
import 'package:second_careers/store/employer/employer_pool_store.dart';
import 'package:second_careers/store/employer/employer_profile_store.dart';
import 'package:second_careers/store/professional/chatbot_store.dart';

import 'support/memory_token_storage.dart';

const List<String> _fontFiles = ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold'];

void main() {
  late EmployerNavStore nav;

  /// Tests draw with a block font unless the app font is loaded; labels such as
  /// "Applicants" only fit the nav item in the real one.
  setUpAll(() async {
    final loader = FontLoader('Manrope');
    for (final weight in _fontFiles) {
      loader.addFont(rootBundle.load('assets/fonts/Manrope/Manrope-$weight.ttf'));
    }
    await loader.load();
  });

  Future<void> pumpShell(WidgetTester tester) async {
    final api = ApiClient(
      tokens: MemoryTokenStorage(),
      client: MockClient((_) async => http.Response('{"error_code":0,"message":"ok","data":{}}', 200)),
    );
    nav = EmployerNavStore();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => UserStore(UserService(api))),
          ChangeNotifierProvider.value(value: nav),
          ChangeNotifierProvider(create: (_) => ChatbotStore(ChatbotService(api))),
          ChangeNotifierProvider(create: (_) => EmployerHomeStore(EmployerHomeService(api))),
          ChangeNotifierProvider(create: (_) => EmployerPoolStore(EmployerPoolService(api))),
          ChangeNotifierProvider(create: (_) => EmployerProfileStore(EmployerProfileService(api))),
        ],
        child: const MaterialApp(home: EmployerShell()),
      ),
    );
    await tester.pump();
  }

  testWidgets('shows the four employer tabs and the Navi button', (tester) async {
    await pumpShell(tester);
    expect(find.text('Job posts'), findsOneWidget);
    for (final label in ['Applicants', 'Pool', 'Me']) {
      expect(find.text(label), findsWidgets);
    }
    expect(find.bySemanticsLabel('Chat with Navi'), findsOneWidget);
  });

  testWidgets('tapping a bottom tab selects it', (tester) async {
    await pumpShell(tester);
    await tester.tap(find.text('Pool').last);
    await tester.pump();
    expect(nav.tab, EmployerTab.pool);
  });
}
