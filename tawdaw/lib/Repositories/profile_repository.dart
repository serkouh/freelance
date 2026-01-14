import 'package:get/get.dart';
import 'package:http/src/response.dart' as res;

import '../Provider/Profile_provider.dart';

class ProfileRepository {
  late ProfileApiProvider _profileApiProvider;

  ProfileRepository() {
    _profileApiProvider = Get.find<ProfileApiProvider>();
  }
  // Future<res.Response> resetPassword(String oldPassword, String password) {
  //   return _profileApiProvider.resetPassword(oldPassword, password);
  // }

  Future<int> editProfile(Object body) {
    return editProfile(body);
  }
}
