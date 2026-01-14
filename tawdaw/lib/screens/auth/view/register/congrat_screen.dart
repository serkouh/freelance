import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:lottie/lottie.dart';
import 'package:tawdaw/screens/auth/view/login/login_card.dart';
import '../../../../../../utils/colors.dart';
import '../../../../../../utils/size.dart';
import '../../../../../../widgets/spaces.dart';
import '../../../../routes/app_routes.dart';
import '../../../../utils/assets.dart';
import '../../widgets/auth_appbar.dart';
import '../../widgets/custom_button.dart';

class CongratsScreen extends StatefulWidget {
  static CongratsScreen id = const CongratsScreen();
  const CongratsScreen({key});

  @override
  State<CongratsScreen> createState() => _CongratsScreenState();
}

class _CongratsScreenState extends State<CongratsScreen>
    with TickerProviderStateMixin {
  AnimationController? _controller;
  final formKey = GlobalKey<FormState>();
  bool loading = false;

  TextEditingController controllerRequirement = TextEditingController();

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Form(
      key: formKey,
      child: SingleChildScrollView(
        child: Container(
          color: Theme.of(context).primaryColor,
          height: height,
          child: Stack(
            children: [
              AuthAppBar(
                title: "Registration",
                back: false,
              ),
              Container(
                // height: height,
                alignment: Alignment.center,
                margin: EdgeInsets.only(top: height / 6),
                decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    )),
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Image.asset(logo, width: 120),
                      kSpaceVert20,
                      kSpaceVert20,
                      Container(
                        child: Lottie.asset(
                          "$Ksucesslottie",
                          height: 100,
                          width: 200,
                          fit: BoxFit.contain,
                          animate: true,
                          repeat: false,
                          controller: _controller,
                          onLoaded: (composition) {
                            // widget.controller!.duration = composition.duration;
                          },
                        ),
                      ),
                      kSpaceVert20,
                      Container(
                        margin: EdgeInsets.symmetric(horizontal: 26),
                        child: Text(
                          'Successful registration we will contact you'.tr,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: "Poppins",
                            fontWeight: FontWeight.w500,
                            fontSize: 12.0,
                            color: Theme.of(context).iconTheme.color,
                          ),
                        ),
                      ),
                      kSpaceVert20,
                      loading
                          ? Center(
                              child: LoadingAnimationWidget.flickr(
                                leftDotColor:
                                    const Color.fromARGB(255, 20, 168, 194),
                                rightDotColor: MyColors.whitePink,
                                size: height * 0.05,
                              ),
                            )
                          : Container(
                              margin:
                                  const EdgeInsets.symmetric(horizontal: 100),
                              child: CustomButton(
                                  fontSize: 17,
                                  value: "Back to Login".tr,
                                  color: const Color.fromARGB(255, 237, 81, 7),
                                  height: 50,
                                  onclick: () {
                                    Get.toNamed(Routes.LOGIN);
                                  }),
                            ),
                    ]),
              ),
            ],
          ),
        ),
      ),
    ));
  }
}
