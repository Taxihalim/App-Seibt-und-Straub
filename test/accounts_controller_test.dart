import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:multilogin_hub/core/storage/account_store.dart';
import 'package:multilogin_hub/features/accounts/accounts_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  test('add and remove accounts', () async {
    final prefs = await SharedPreferences.getInstance();
    final store = AccountStore(prefs);
    final controller = AccountsController(store);

    await controller.addAccount('Geschäftlich');
    await controller.addAccount('Privat');

    expect(controller.state.length, 2);
    await controller.removeAccount(controller.state.first.id);
    expect(controller.state.length, 1);
  });

  test('set default account', () async {
    final prefs = await SharedPreferences.getInstance();
    final store = AccountStore(prefs);
    final controller = AccountsController(store);

    await controller.addAccount('A');
    await controller.addAccount('B');

    final secondId = controller.state.last.id;
    await controller.setDefault(secondId);

    expect(controller.state.first.isDefault, isFalse);
    expect(controller.state.last.isDefault, isTrue);
  });
}
