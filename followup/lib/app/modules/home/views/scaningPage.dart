import 'dart:typed_data';
import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:followup/utils/assets.dart';
import 'package:followup/utils/size.dart';

import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:followup/app/modules/home/widgets/appBar.dart';
import 'package:followup/app/modules/operation/controllers/operation_controller.dart';
import 'package:followup/app/routes/app_pages.dart';
import 'package:followup/widgets/spaces.dart';
// import 'package:qr_code_scanner/qr_code_scanner.dart';

import '../controllers/home_controller.dart';

class ScanningPageView extends GetView<HomeController> {
  ScanningPageView({Key? key}) : super(key: key);

  final OperationController operationController = Get.put(OperationController());

  void _onBarCodeFound(BarcodeCapture capture) {
    final List<Barcode> barcodes = capture.barcodes;
    // final Uint8List? image = capture.image;

    for (final barcode in barcodes) {
      Get.toNamed(Routes.OPERATION);
      controller.getColiesInfo(barcode.rawValue);

      debugPrint('Barcode found! ${barcode.rawValue}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        alignment: Alignment.center,
        height: double.infinity,
        width: double.infinity,
        color: Colors.white,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // const Spacer(),
            // Padding(
            //   padding: const EdgeInsets.symmetric(horizontal: 20.0),
            //   child: Row(
            //     mainAxisAlignment: MainAxisAlignment.end,
            //     children: [
            //       IconButton(
            //         color: Colors.white,
            //         icon: ValueListenableBuilder(
            //           valueListenable: controller.cameraController!.torchState,
            //           builder: (context, state, child) {
            //             switch (state as TorchState) {
            //               case TorchState.off:
            //                 return const Icon(Icons.flash_off, color: Colors.grey);
            //               case TorchState.on:
            //                 return const Icon(Icons.flash_on, color: Colors.yellow);
            //             }
            //           },
            //         ),
            //         iconSize: 32.0,
            //         onPressed: () => controller.cameraController!.toggleTorch(),
            //       ),
            //     ],
            //   ),
            // ),
            kSpaceVert50,
            Container(
              alignment: Alignment.center,
              margin: const EdgeInsets.only(top: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.qr_code_scanner_outlined,
                    size: 20,
                  ),
                  const SizedBox(width: 5.0),
                  Text(
                    "Scan".tr,
                    style: TextStyle(
                      fontSize: 20,
                      fontFamily: "Poppins",
                    ),
                  ),
                ],
              ),
            ),
            kSpaceVert25,
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      // color: Theme.of(context).primaryColor,
                      color: Colors.black,
                      width: 3.0,
                    ),
                    top: BorderSide(
                      // color: Theme.of(context).primaryColor,
                      color: Colors.black,
                      width: 3.0,
                    ),
                  ),
                ),
                child: Stack(
                  alignment: AlignmentDirectional.center,
                  children: [
                    Container(
                      alignment: Alignment.center,
                      child: MobileScanner(
                        controller: controller.cameraController,
                        errorBuilder: (p0, p1, p2) {
                          controller.cameraController!.stop();
                          controller.cameraController!.start();
                          return const Center(
                            child: Text("Can't open scanner now!"),
                          );
                        },
                        onDetect: _onBarCodeFound,
                      ),
                    ),
                    ClipPath(
                      clipper: const RectCenterClipper(),
                      child: Container(
                        width: width,
                        height: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.8),
                        ),
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
                          child: Text(
                            "Position QR code within the frame for scanning.".tr,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.grey, fontSize: 10),
                          ),
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.center,
                      child: Opacity(
                        opacity: 0.4,
                        child: Container(
                          margin: EdgeInsets.all((width * 0.1) + 10),
                          child: Stack(
                            alignment: AlignmentDirectional.center,
                            children: [
                              SvgPicture.asset(
                                "Assets/svgs/scan-outline.svg",
                              ),
                              const Icon(
                                Icons.qr_code_rounded,
                                color: Colors.white,
                                size: 50,
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ),

            // Container(
            //   child: Lottie.asset(
            //     "Assets/lotties/scan.json",
            //     fit: BoxFit.contain,
            //     animate: true,
            //     // controller: _controller,
            //     onLoaded: (composition) {
            //       // widget.controller!.duration = composition.duration;
            //     },
            //   ),
            // ),
            // Lottie.asset(
            //     // kScanLottie,
            //     "Assets/lotties/Animation - 1712245062833.json"
            //     // height: 100,
            //     // width: 200,
            //     // fit: BoxFit.contain,
            //     // animate: true,
            //     // repeat: false,
            //     // onLoaded: (composition) {
            //     //   // widget.controller!.duration = composition.duration;
            //     // },
            //     ),
            kSpaceVert50,
            // const Spacer()
          ],
        ),
      ),
    );
  }
}

class RectCenterClipper extends CustomClipper<Path> {
  const RectCenterClipper({
    this.holeRadiusRatio = 0.85,
  });

  final double holeRadiusRatio;

  @override
  Path getClip(Size size) {
    Path path = Path();
    path.fillType = PathFillType.evenOdd;
    path.addRect(Rect.fromLTWH(0, 0, size.width, size.height));

    final holeSize = math.min(size.width, size.height) * holeRadiusRatio;
    final double cornerRadius = 50;
    path.addRRect(
      RRect.fromRectAndCorners(
        Rect.fromCenter(
          center: Offset(size.width / 2, size.height / 2),
          width: holeSize,
          height: holeSize,
        ),
        topLeft: Radius.circular(cornerRadius),
        topRight: Radius.circular(cornerRadius),
        bottomLeft: Radius.circular(cornerRadius),
        bottomRight: Radius.circular(cornerRadius),
      ),
    );

    return path;
  }

  @override
  bool shouldReclip(covariant RectCenterClipper oldClipper) => oldClipper.holeRadiusRatio != holeRadiusRatio;
}
