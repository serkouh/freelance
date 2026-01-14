import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AccountType { medical, manipulateur, secretaire, none }

class AccountTypeNotifier extends StateNotifier<AccountType> {
  // initial state
  AccountTypeNotifier() : super(AccountType.none);

  void changeType(AccountType type) {
    state = type;
  }

  void changeToMedical() {
    state = AccountType.medical;
  }

  void changeToManipulateur() {
    state = AccountType.manipulateur;
  }

  void changeToSecretaire() {
    state = AccountType.secretaire;
  }

  void reset() {
    state = AccountType.none;
  }
}

final accountTypeNotifierProvider =
    StateNotifierProvider<AccountTypeNotifier, AccountType>(
        (ref) => AccountTypeNotifier());
