import 'package:get/get.dart';

import '../Provider/Notification_provider.dart';
import '../models/notification_model.dart';

class NotificationRepository {
  late NotificationApiProvider _notificationApiProvider;

  NotificationRepository() {
    _notificationApiProvider = Get.find<NotificationApiProvider>();
  }

  // Future<List<NotificationModel>> getNotificationList() {
  //   return _notificationApiProvider.getNotificationList();
  // }
}
