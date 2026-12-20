class DemoAccounts {
  DemoAccounts._();

  static final Map<String, String> accounts = {};

  static bool isValidRegistration(String value) {
    return RegExp(r'^RS-\d{4}$').hasMatch(value.trim().toUpperCase());
  }

  static bool activate(String registration, String password) {
    final reg = registration.trim().toUpperCase();

    if (!isValidRegistration(reg)) return false;
    if (accounts.containsKey(reg)) return false;

    accounts[reg] = password;
    return true;
  }

  static bool login(String registration, String password) {
    final reg = registration.trim().toUpperCase();
    return accounts[reg] == password;
  }
}
