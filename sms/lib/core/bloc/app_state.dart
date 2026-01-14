import 'package:sms/core/model/compaings_model.dart';
import 'package:sms/view/components/Compagnes.dart';

import '../model/user_model.dart';

class AppState {
  final bool isInProgress;
  final bool isFailure;
  final bool isSuccess;
  final List<Campaign>? data;

  const AppState({
    required this.isInProgress,
    required this.isFailure,
    required this.isSuccess,
    this.data,
  });

  AppState.loading()
      : this(
          isFailure: false,
          isInProgress: true,
          isSuccess: false,
          data: null,
        );
  AppState.success({List<Campaign>? data})
      : this(
          isFailure: false,
          isInProgress: false,
          isSuccess: true,
          data: data,
        );
  AppState.failed()
      : this(
          isFailure: true,
          isInProgress: false,
          isSuccess: false,
          data: null,
        );

  AppState.unknown()
      : this(
          isFailure: false,
          isInProgress: true,
          isSuccess: false,
          data: null,
        );
}
