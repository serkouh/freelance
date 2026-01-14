import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:url_launcher/url_launcher.dart';

import '../Values/AppTheme.dart';
import '../models/Products.dart';
import '../widgets/model_bottom_sheet.dart';

class Utils {
  static Future<File> saveImageLocally(String imageUrl) async {
    final response = await Dio()
        .get(imageUrl, options: Options(responseType: ResponseType.bytes));

    final directory = await Uri.directory("");
    final file = File('${directory.path}/image.jpg');
    await file.writeAsBytes(response.data);

    return file;
  }

  static void sendPictureToWhatsApp(
      BuildContext context, Product product) async {
    // Replace 'your_message_here' with your desired message
    final imageUrl =
        '${product.media!.isEmpty ? "" : product.media![0].originalUrl!}';
    final Productname =
        '${product.nameProduct!.isEmpty ? "" : product.nameProduct!}';

    // Replace 'your_image_url_here' with the URL of the image you want to send
    // String imageUrl =
    //  product.media!.isEmpty ? "" :   product.media![0].originalUrl!;

    String phoneNumber = '+212660104665';
// final String encodedImageUrl = Uri.encodeComponent(imageUrl);
//  final imageUrl = Uri.encodeFull("https://example.com/your-image-url.jpg");
    final text =
        Uri.encodeFull("Combien ce produit: \n $Productname \n $imageUrl");
    // final imageUrl = Uri.encodeComponent("${product.media!.isEmpty ? "" :   product.media![0].originalUrl!}");
    final whatsappUrl =
        "whatsapp://send?phone=$phoneNumber&text=$text&image=${imageUrl}";

    // Construct the WhatsApp share URL
    // String url =
    //    "whatsapp://send?phone=$phoneNumber&text=$message%20$encodedImageUrl";

    //  'whatsapp://send?phone=$phoneNumber&text=$message&mediaUrl=$imageUrl';

    // Check if the WhatsApp app is installed
    try {
      await launchUrl(Uri.parse(whatsappUrl));
    } catch (r) {
      print(r);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("WhatsApp n'est pas installé sur votre appareil.".tr),
        ),
      );
    }
  }

  static String addTreePoints(String category) {
    if (category.length > 7) {
      return category.substring(0, 7) + "...";
    } else {
      return category;
    }
  }

  static void showModalBottomSheetWidget(BuildContext context, Widget widget) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).backgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(25.0),
        ),
      ),
      builder: (context) => DraggableScrollableSheet(
          initialChildSize: 0.85,
          maxChildSize: 0.85,
          minChildSize: 0.85,
          expand: false,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              child: BottomSheetWidget(scrollController,
                  title: "Cart", widget: widget),
            );
          }),
    );
  }

  static GetSnackBar ErrorSnackBar(
      {String title = 'Error',
      String? message,
      SnackPosition snackPosition = SnackPosition.BOTTOM}) {
    Get.log("[$title] $message", isError: true);
    return GetSnackBar(
      titleText: Text(title.tr,
          style:
              Get.textTheme.titleLarge!.merge(TextStyle(color: Colors.white))),
      messageText: Text(message!,
          style:
              Get.textTheme.bodySmall!.merge(TextStyle(color: Colors.white))),
      snackPosition: snackPosition,
      margin: EdgeInsets.all(20),
      backgroundColor: Colors.redAccent,
      icon: Icon(Icons.remove_circle_outline, size: 32, color: Colors.white),
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      borderRadius: 8,
      duration: Duration(seconds: 5),
    );
  }

  static Widget showAnimatedLoading() {
    return LoadingAnimationWidget.twistingDots(
      leftDotColor: const Color(0xFF1A1A3F),
      rightDotColor: AppTheme.blue,
      size: 50,
    );
  }

  static void showAlert(
      BuildContext context, String message, String buttonTitle) {
    if (Platform.isIOS) {
      showDialog(
          context: context,
          builder: (context) {
            return CupertinoAlertDialog(
              content: Text(message),
              actions: <Widget>[
                CupertinoDialogAction(
                  child: Text(buttonTitle),
                  isDefaultAction: true,
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                )
              ],
            );
          });
    } else {
      showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              content: Text(message),
              actions: <Widget>[
                TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: Text(buttonTitle))
              ],
            );
          });
    }
  }

  static void showAlertWithActionCancel(
      BuildContext context, String message, VoidCallback action) {
    if (Platform.isIOS) {
      showDialog(
          context: context,
          builder: (context) {
            return CupertinoAlertDialog(
              content: Text(message),
              actions: <Widget>[
                CupertinoDialogAction(
                  child: const Text('Cancel'),
                  isDestructiveAction: true,
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
                CupertinoDialogAction(
                  child: const Text('OK'),
                  isDefaultAction: true,
                  onPressed: action,
                )
              ],
            );
          });
    } else {
      showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              content: Text(message),
              actions: <Widget>[
                TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: const Text('Cancel')),
                TextButton(onPressed: action, child: const Text('OK'))
              ],
            );
          });
    }
  }

  static void showAlertWithAction(
      BuildContext context, String message, VoidCallback action) {
    if (Platform.isIOS) {
      showDialog(
          context: context,
          builder: (context) {
            return CupertinoAlertDialog(
              content: Text(message),
              actions: <Widget>[
                CupertinoDialogAction(
                  child: const Text('OK'),
                  isDefaultAction: true,
                  onPressed: action,
                )
              ],
            );
          });
    } else {
      showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              content: Text(message),
              actions: <Widget>[
                TextButton(onPressed: action, child: const Text('OK'))
              ],
            );
          });
    }
  }

  static launchCaller(String phoneNum) async {
    final url = "tel:" + phoneNum;
    try {
      await launchUrl(Uri.parse(phoneNum));
    } catch (r) {
      print(r);
    }
  }

  static launchMail(String mail) async {
    final url = "mailto:" + mail;
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      throw 'Could not launch $url';
    }
  }

  static void showBottomSheet(
      BuildContext context,
      String cameraTitle,
      String libraryTitle,
      String cancelTitle,
      VoidCallback cameraAction,
      VoidCallback libraryAction) {
    if (Platform.isIOS) {
      showCupertinoModalPopup(
          context: context,
          builder: (BuildContext context) {
            return CupertinoActionSheet(
              title: const Text('Prendre une photo'),
              message: Text('Choisissez'.tr),
              actions: <Widget>[
                CupertinoActionSheetAction(
                    onPressed: cameraAction, child: Text(cameraTitle)),
                CupertinoActionSheetAction(
                  onPressed: libraryAction,
                  child: Text(libraryTitle),
                )
              ],
              cancelButton: CupertinoActionSheetAction(
                  onPressed: () {
                    Navigator.of(context).pop(cancelTitle);
                  },
                  child: Text(cancelTitle)),
            );
          });
    } else {
      showModalBottomSheet<void>(
          context: context,
          builder: (BuildContext context) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                ListTile(
                    leading: const Icon(Icons.camera),
                    title: Text(cameraTitle),
                    onTap: cameraAction),
                ListTile(
                  leading: const Icon(Icons.photo_album),
                  title: Text(libraryTitle),
                  onTap: libraryAction,
                ),
                ListTile(
                  leading: const Icon(Icons.cancel),
                  title: Text(cancelTitle),
                  onTap: () {
                    Navigator.of(context).pop(cancelTitle);
                  },
                ),
              ],
            );
          });
    }
  }

  static String? convertUrlToId(String url, {bool trimWhitespaces = true}) {
    assert(url.isNotEmpty, 'Url cannot be empty');
    if (!url.contains("http") && (url.length == 11)) return url;
    if (trimWhitespaces) url = url.trim();

    for (var exp in [
      RegExp(
          r"^https:\/\/(?:www\.|m\.)?youtube\.com\/watch\?v=([_\-a-zA-Z0-9]{11}).*$"),
      RegExp(
          r"^https:\/\/(?:www\.|m\.)?youtube(?:-nocookie)?\.com\/embed\/([_\-a-zA-Z0-9]{11}).*$"),
      RegExp(r"^https:\/\/youtu\.be\/([_\-a-zA-Z0-9]{11}).*$")
    ]) {
      Match match = exp.firstMatch(url)!;
      if (match.groupCount >= 1) return match.group(1);
    }

    return null;
  }

  static bool isValidEmail(String mail) {
    Pattern pattern =
        r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$';
    RegExp regex = RegExp(pattern as String);

    return regex.hasMatch(mail);
  }

/* static void updatePushToServer(VoidCallback callBack) async {
    var status = await OneSignal.shared.getDeviceState();
    if (status!.pushToken != null) {
      Map<String,String> header = {'Content-Type':'application/json','Authorization':'Bearer ${ConnectedUser().connectedUser.token}'};
      print("oneSignalId : "+status.userId!);
      print('registrationId : ' + status.pushToken!);
      final body = jsonEncode({
        "oneSignalId": status.userId!,
        'registrationId': status.pushToken!,
        'osType': Platform.isIOS ? "ios" : "android"
      });
      var request = Uri.https("${Constants.baseUrl}", '${Constants.updateUser}${ConnectedUser().connectedUser.id}');

      var response = await http.patch(request, headers: header,body: body);
      print(response.body);
      if (response.statusCode == 204) {
        //var user = ConnectedUser().connectedUser;
        //Utils.updateConnectedUser(user);
      }
    }
    callBack();
  }

  static Future uploadImage(File imageFile, ValueChanged<String> x) async {
    var stream =
    new http.ByteStream(DelegatingStream.typed(imageFile.openRead()));
    var length = await imageFile.length();
    print(length);

    var uri = Uri.parse(Constants.uploadImageUrl);

    var request = new http.MultipartRequest("POST", uri);
    var multipartFile = new http.MultipartFile('file', stream, length,
        filename: basename(imageFile.path),
        contentType: MediaType('image', 'png'));
    //contentType: new MediaType('image', 'png'));

    request.files.add(multipartFile);
    try {
      var response = await request.send();
      print(response.statusCode);
      String avatar;
      if (response.statusCode == 200) {
        response.stream.transform(utf8.decoder).listen((value) {
          print(value);
          Map<String, dynamic> map = json.decode(value);
          avatar = map['files'][0]['originalname'];
          avatar != null ? x(avatar) : x(null);
        });
        return avatar;
      } else {
        response.stream.handleError((error, stack, sink) {
          print(error.toString());
        });
        return null;
      }
    } catch (e) {
      print('Henda : ${e.toString()}');
      return null;
    }
  }*/
}
