import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:followup/app/data/models/stockInfo.dart';
import 'package:followup/app/modules/home/widgets/appBar.dart';
import 'package:followup/utils/assets.dart';
import 'package:followup/utils/size.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class SingleProductScreen extends StatelessWidget {
  const SingleProductScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final StockInfo? stockInfoData = (Get.arguments as List).first;
    final String fromSource = (Get.arguments as List).last;

    final isStockInfoDataAvailable = stockInfoData != null;
    final double upperSectionHeight = height * 0.3;

    if (!isStockInfoDataAvailable) {
      return Container();
    }

    var outputFormat = DateFormat('dd/MM/yyyy hh:mm', Intl.getCurrentLocale());
    var formattedDate = outputFormat.format(DateTime.parse(stockInfoData!.createdat.toString()));

    return Scaffold(
      body: SafeArea(
        top: false,
        child: GestureDetector(
          onVerticalDragDown: (details) {
            Future.delayed(const Duration(milliseconds: 300), () => Get.back());
            // if (details.! > 0) {
            //   Future.delayed(const Duration(milliseconds: 300), () => Get.back());
            // }
          },
          child: Stack(
            children: [
              Align(
                alignment: Alignment.topCenter,
                child: Stack(
                  children: [
                    Image.asset(
                      invontoryBgImage,
                      fit: BoxFit.cover,
                      height: upperSectionHeight,
                      width: width,
                    ),
                    Container(
                      height: upperSectionHeight,
                      decoration: BoxDecoration(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        backgroundBlendMode: BlendMode.dstIn,
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      child: SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              SizedBox(
                                height: 45,
                                width: 45,
                                child: IconButton(
                                  iconSize: 25,
                                  onPressed: () {
                                    Get.back();
                                  },
                                  style: ButtonStyle(
                                    alignment: Alignment.center,
                                    backgroundColor: MaterialStateProperty.resolveWith<Color>((states) {
                                      if (states.contains(MaterialState.focused)) {
                                        return Theme.of(context).primaryColorDark;
                                      } else {
                                        return Theme.of(context).primaryColor;
                                      }
                                    }),
                                  ),
                                  icon: const Icon(
                                    Icons.arrow_back_ios_rounded,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              // Text(
                              //   stockInfoData?.referenceColie ?? "Unavailable",
                              //   textAlign: TextAlign.center,
                              //   style: const TextStyle(
                              //     fontFamily: "Poppins",
                              //     fontWeight: FontWeight.w500,
                              //     fontSize: 25.0,
                              //     color: Color.fromARGB(255, 255, 255, 255),
                              //   ),
                              // ),
                              const SizedBox(width: 45)
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: upperSectionHeight - 50,
                left: 0,
                right: 0,
                bottom: 0,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Hero(
                            tag: "${stockInfoData.referenceColie!}-$fromSource",
                            child: Container(
                              width: width * 0.4,
                              padding: const EdgeInsets.all(25.0),
                              decoration: BoxDecoration(
                                color: Theme.of(context).scaffoldBackgroundColor,
                                shape: BoxShape.circle,
                              ),
                              child: Image.asset(
                                coliIcon,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.all(Radius.circular(10.0)),
                            child: Container(
                              alignment: Alignment.center,
                              decoration: const BoxDecoration(
                                color: Color(0xFFF5F5F5),
                                borderRadius: BorderRadius.all(Radius.circular(10.0)),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 5.0),
                                    decoration: const BoxDecoration(
                                      color: Color.fromARGB(255, 21, 42, 174),
                                    ),
                                    child: const Text(
                                      "Ref",
                                      style: TextStyle(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 26.0,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
                                    child: SelectableText(
                                      stockInfoData.referenceColie ?? "Indisponible",
                                      maxLines: 1,
                                      style: const TextStyle(
                                        fontFamily: "Poppins",
                                        fontWeight: FontWeight.w500,
                                        fontSize: 26.0,
                                        color: Color.fromARGB(255, 21, 42, 174),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        ],
                      ),
                      const Spacer(),
                      const SizedBox(height: 40.0),
                      _buildInfoContent(
                        title: "Available quantity".tr,
                        subTitle: "${stockInfoData.quantiteDisponible.toString()} UNIT",
                      ),
                      const SizedBox(height: 40.0),
                      _buildInfoContent(
                        title: "Date added".tr,
                        subTitle: formattedDate,
                      ),
                      const Spacer(flex: 2),
                    ],
                  ),
                ),
              ),
              // Text(stockInfoData.quantiteDisponible?.toString() ?? ""),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoContent({required String title, required String subTitle}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 25.0),
      margin: const EdgeInsets.symmetric(horizontal: 25.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.0),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.5),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: "Poppins",
              fontWeight: FontWeight.bold,
              fontSize: 20.0,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subTitle,
            style: const TextStyle(
              fontFamily: "Poppins",
              fontWeight: FontWeight.w500,
              fontSize: 18.0,
              color: Color.fromARGB(255, 21, 42, 174),
            ),
          ),
        ],
      ),
    );
  }
}
