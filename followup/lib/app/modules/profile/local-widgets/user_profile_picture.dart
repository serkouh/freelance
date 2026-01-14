import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:followup/app/Constants/constants.dart';
import 'package:followup/app/modules/auth/controllers/auth_controller.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shimmer/shimmer.dart';

class UserProfilePicture extends StatefulWidget {
  final String? profilePictureUrl;
  final GlobalKey<ScaffoldMessengerState> scaffoldKey;
  const UserProfilePicture({
    Key? key,
    this.profilePictureUrl,
    required this.scaffoldKey,
  }) : super(key: key);

  @override
  _UserProfilePictureState createState() => _UserProfilePictureState();
}

class _UserProfilePictureState extends State<UserProfilePicture> {
  late String _profilePictureUrl;
  // bool _isPickingImage = false;

  @override
  void initState() {
    super.initState();
    _profilePictureUrl = widget.profilePictureUrl ?? Constants.profilePicturePlaceholderImageUrl;
  }

  Future<void> _pickImage() async {
    // setState(() {
    //   _isPickingImage = true;
    // });
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      SnackBar? snackBar;
      // upload image to server
      File imageFile = File(pickedFile.path);
      List<int> imageBytes = await imageFile.readAsBytes();
      String base64Image = base64Encode(imageBytes);
      final res = await Get.find<AuthController>().uploadImageToServer(base64Image);
      if (res["isSuccess"]) {
        setState(() {
          _profilePictureUrl = res["imageUrl"];
        });
        snackBar = SnackBar(
          backgroundColor: Colors.green,
          content: Text(res["message"].toString()),
        );
      } else {
        snackBar = SnackBar(
          backgroundColor: Colors.red,
          content: Text(res["message"].toString()),
        );
        widget.scaffoldKey.currentState!.showSnackBar(snackBar);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: const Color.fromARGB(255, 21, 42, 174),
            width: 2,
          ),
        ),
        child: CircleAvatar(
          radius: 60,
          backgroundColor: const Color(0xFFE4E6E7),
          backgroundImage: (_profilePictureUrl.startsWith('http')
              ? NetworkImage(_profilePictureUrl)
              : FileImage(
                  File(_profilePictureUrl),
                )) as ImageProvider,
          // child: _isPickingImage
          //     ? Shimmer.fromColors(
          //         baseColor: const Color(0xFFF5F5F5),
          //         highlightColor: Colors.white,
          //         child: Container(
          //           width: 120,
          //           height: 120,
          //           decoration: const BoxDecoration(
          //             shape: BoxShape.circle,
          //             color: Colors.white,
          //           ),
          //         ),
          //       )
          // : null,
        ),
      ),
    );
  }
}
