import 'package:flutter_riverpod/flutter_riverpod.dart';

enum EspaceType { remplacement, cabinet, none }

class EspaceNotifier extends StateNotifier<EspaceType> {
  // initial state
  EspaceNotifier() : super(EspaceType.none);

  void changeType(EspaceType type) {
    state = type;
  }

  void changeToRemplacement() {
    state = EspaceType.remplacement;
  }

  void changeToCabinet() {
    state = EspaceType.cabinet;
  }

  void reset() {
    state = EspaceType.none;
  }
}

final espaceNotifierProvider =
    StateNotifierProvider<EspaceNotifier, EspaceType>(
        (ref) => EspaceNotifier());
