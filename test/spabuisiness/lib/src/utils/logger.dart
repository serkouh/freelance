import 'dart:developer' as dev;
import 'package:flutter/foundation.dart';

class DevLogger {
  static log(dynamic message, {String? cause}) {
    if (kDebugMode) {
      dev.log(message.toString(), name: cause ?? "[Zakaria Alph Layla w Layla]");
    }
  }
}
