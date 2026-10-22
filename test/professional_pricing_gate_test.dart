import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/json/professional/pricing_json.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Web: components/cards/pricing_card/index.js hard-codes the button to
  // "Coming Soon" for every plan when user_role is professional.
  test('professional pricing keeps checkout closed, like the web', () async {
    final data = await PricingJson.load();
    expect(data.isCheckoutOpen, isFalse);
    expect(data.plans.map((p) => p.title), ['Basic', 'Premium', 'Platinum']);
  });
}
