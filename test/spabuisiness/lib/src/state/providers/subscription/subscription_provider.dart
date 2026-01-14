import 'package:flutter/material.dart';
import 'package:spabuisiness/src/models/subscription_pack.dart';
import 'package:spabuisiness/src/services/api/statistics_service.dart';
import 'package:spabuisiness/src/services/db/prefs.dart';
import 'package:spabuisiness/src/utils/logger.dart';

/// [SubscriptionProvider] is a ChangeNotifier that manages the subscription
/// details and the counts of created resources (salons, services, staff).
/// It initializes its data from shared preferences and a statistics service.
class SubscriptionProvider extends ChangeNotifier {
  /// The current subscription package of the user.
  SubscriptionPack? _currentSubscription;

  /// Count of created salons.
  late int _salonCreationsCount;

  /// Count of created services.
  late int _serviceCreationsCount;

  /// Count of created staff members.
  late int _staffCreationsCount;

  /// Constructor that calls the [init] method to load initial data.
  SubscriptionProvider() {
    init();
  }

  /// Initializes the subscription data and resource creation counts.
  Future<void> init() async {
    // Load the current subscription from shared preferences.
    _currentSubscription = Prefs.loadSubscriptionPack();
    // Initialize the counts of created resources.
    await initResourcesCreationsCount();
    // Log the current state for debugging purposes.
    DevLogger.log("CURRENT SUBSCRIPTION: ${currentSubscription.toString()}",
        cause: "Subscription Provider");
    DevLogger.log("CURRENT SERVICES COUNT: ${serviceCreationsCount.toString()}",
        cause: "Subscription Provider");
    DevLogger.log("CURRENT STAFF COUNT: ${staffCreationsCount.toString()}",
        cause: "Subscription Provider");
    DevLogger.log("CURRENT SALONS COUNT: ${salonCreationsCount.toString()}",
        cause: "Subscription Provider");
    // Notify listeners about the changes.
    notifyListeners();
  }

  /// Returns the current subscription package.
  SubscriptionPack get currentSubscription => _currentSubscription!;

  /// Sets the current subscription package and notifies listeners.
  set currentSubscription(SubscriptionPack val) {
    _currentSubscription = val;
    notifyListeners();
  }

  /// Returns the count of created salons.
  int get salonCreationsCount => _salonCreationsCount;

  /// Returns true if more salons can be created based on the subscription limit.
  bool get canCreateSalon => salonCreationsCount < currentSubscription.maxSalon;

  /// Sets the count of created salons and notifies listeners.
  set salonCreationsCount(int count) {
    _salonCreationsCount = count;
    notifyListeners();
  }

  /// Returns the count of created services.
  int get serviceCreationsCount => _serviceCreationsCount;

  /// Returns true if more services can be created based on the subscription limit.
  bool get canCreateService =>
      serviceCreationsCount < currentSubscription.maxService;

  /// Sets the count of created services and notifies listeners.
  set serviceCreationsCount(int count) {
    _serviceCreationsCount = count;
    notifyListeners();
  }

  /// Returns the count of created staff members.
  int get staffCreationsCount => _staffCreationsCount;

  /// Returns true if more staff members can be created based on the subscription limit.
  bool get canCreateStaff => staffCreationsCount < currentSubscription.maxStaff;

  /// Sets the count of created staff members and notifies listeners.
  set staffCreationsCount(int count) {
    _staffCreationsCount = count;
    notifyListeners();
  }

  /// Increments the count of created staff members if the limit is not reached.
  /// Returns true if the increment was successful, otherwise false.
  bool incrementStaffCreationsCount() {
    if (canCreateStaff) {
      _staffCreationsCount++;
      notifyListeners();
      DevLogger.log("CURRENT STAFF COUNT: ${staffCreationsCount.toString()}",
          cause: "Subscription Provider");
      return true;
    }
    return false;
  }

  /// Increments the count of created services if the limit is not reached.
  /// Returns true if the increment was successful, otherwise false.
  bool incrementServiceCreationsCount() {
    if (canCreateService) {
      _serviceCreationsCount++;
      notifyListeners();
      return true;
    }
    return false;
  }

  /// Increments the count of created salons if the limit is not reached.
  /// Returns true if the increment was successful, otherwise false.
  bool incrementSalonCreationsCount() {
    if (canCreateSalon) {
      _salonCreationsCount++;
      notifyListeners();
      return true;
    }
    return false;
  }

  /// Initializes the counts of created resources by fetching data from the
  /// statistics service.
  initResourcesCreationsCount() async {
    final data = await StatisticsService().getResourcesStatisticsData();
    _salonCreationsCount = data['salonCountAll'];
    _serviceCreationsCount = data['serviceCountAll'];
    _staffCreationsCount = data['staffCountAll'];
  }
}
