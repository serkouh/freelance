import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../Provider/uploadimage_provider.dart';

class UploadImageRepository {
  late UploadImageApiProvider _uploadImageRepository;

  UploadImageRepository() {
    _uploadImageRepository = Get.find<UploadImageApiProvider>();
  }

  Future<String> uploadImageOffline(File imageFile) {
    return _uploadImageRepository.uploadImageOffline(imageFile);
  }

  Future uploadImage(File imageFile, ValueChanged<String> x) {
    return _uploadImageRepository.uploadImage(imageFile, (value) {});
  }
}
