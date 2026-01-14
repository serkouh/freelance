import 'package:followup/app/modules/auth/views/register/widget/auth_appbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:lottie/lottie.dart';
import '../../../../../../utils/colors.dart';
import '../../../../../../utils/size.dart';
import '../../../../../../widgets/spaces.dart';
import '../../../../../utils/assets.dart';
import '../../../../routes/app_pages.dart';
import '../../widgets/custom_button.dart';

class CongratsScreen extends StatefulWidget {
  const CongratsScreen({Key? key}) : super(key: key);

  @override
  State<CongratsScreen> createState() => _CongratsScreenState();
}

class _CongratsScreenState extends State<CongratsScreen> with TickerProviderStateMixin {
  AnimationController? _controller;
  final formKey = GlobalKey<FormState>();
  bool loading = false;

  TextEditingController controllerRequirement = TextEditingController();

  @override
  void dispose() {
    controllerRequirement.dispose();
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
                title: "Registration".tr,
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
                    Text(
                      'Successful registration we will contact you'.tr,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: "Poppins",
                        fontWeight: FontWeight.w500,
                        fontSize: 12.0,
                        color: Theme.of(context).iconTheme.color,
                      ),
                    ),
                    kSpaceVert20,
                    loading
                        ? Center(
                            child: LoadingAnimationWidget.flickr(
                              leftDotColor: const Color.fromARGB(255, 20, 168, 194),
                              rightDotColor: MyColors.whitePink,
                              size: height * 0.05,
                            ),
                          )
                        : Container(
                            margin: const EdgeInsets.symmetric(horizontal: 100),
                            child: CustomButton(
                              fontSize: 17,
                              value: "Back to Login".tr,
                              color: const Color.fromARGB(255, 6, 20, 91),
                              height: 50,
                              onclick: () {
                                Get.toNamed(Routes.AUTH);
                              },
                            ),
                          ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ));
  }
}
