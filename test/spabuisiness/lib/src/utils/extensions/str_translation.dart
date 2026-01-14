import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:spabuisiness/src/state/providers/settings/selected_lang_provider.dart';

extension StringTranslate on String {
  String tr(BuildContext context, {bool listen = true}) {
    if (listen)
      return context.watch<SelectedLangProvider>().translate(this);
    else
      return context.read<SelectedLangProvider>().translate(this);
  }
}
