import 'package:followup/Values/AppTheme.dart';
import 'package:followup/utils/colors.dart';
import 'package:followup/utils/size.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:followup/app/modules/home/widgets/appBar.dart';
import 'package:followup/app/modules/operation/controllers/operation_controller.dart';
import 'package:shimmer/shimmer.dart';
// import 'package:qr_code_scanner/qr_code_scanner.dart';

import '../controllers/home_controller.dart';

// class HomeView extends GetView<HomeController> {
class HomeView extends StatelessWidget {
  HomeView({Key? key}) : super(key: key);
  OperationController operationController = Get.put(OperationController());
  HomeController controller = Get.put(HomeController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Obx(
          () {
            return SingleChildScrollView(
              physics: controller.isLoading.value ? const NeverScrollableScrollPhysics() : null,
              child: Stack(
                children: [
                  Container(
                    height: 200,
                    decoration: const BoxDecoration(
                      color: Color.fromARGB(255, 6, 20, 91),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(40),
                        bottomRight: Radius.circular(40),
                      ),
                    ),
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppBarWidget(),
                      SizedBox(height: 50),
                      Container(
                        alignment: Alignment.center,
                        child: GridView.builder(
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 4.0,
                            mainAxisSpacing: 8.0,
                            childAspectRatio: 1.5,
                          ),
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: controller.isLoading.value ? 15 : controller.statisticList.length,
                          padding: const EdgeInsets.fromLTRB(10, 0, 10, 60),
                          itemBuilder: (BuildContext context, int index) {
                            return Center(
                              child: StatefulBuilder(builder: (context, setState) {
                                return Container(
                                  alignment: Alignment.center,
                                  margin: const EdgeInsets.only(left: 10, right: 10),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      controller.isLoading.value
                                          ? ClipRRect(
                                              borderRadius: const BorderRadius.all(Radius.circular(10)),
                                              child: Shimmer.fromColors(
                                                baseColor: const Color(0xFFF5F5F5),
                                                highlightColor: Colors.white,
                                                child: Container(
                                                  height: 100,
                                                  decoration: const BoxDecoration(
                                                    borderRadius: BorderRadius.all(Radius.circular(10)),
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                            )
                                          : Container(
                                              height: 100,
                                              width: double.infinity,
                                              alignment: Alignment.center,
                                              padding: const EdgeInsets.symmetric(horizontal: 5.0),
                                              decoration: const BoxDecoration(
                                                borderRadius: BorderRadius.all(Radius.circular(10)),
                                                color: Colors.white,
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Color.fromARGB(255, 179, 179, 179),
                                                    offset: Offset(0.0, 6.0),
                                                    blurRadius: 10.0,
                                                    spreadRadius: 0.0,
                                                  ), //BoxShadow
                                                ],
                                              ),
                                              child: Column(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                crossAxisAlignment: CrossAxisAlignment.center,
                                                children: [
                                                  Text(
                                                    controller.statisticList[index].name.toString(),
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                      fontFamily: AppTheme.fontPoppinsMedium,
                                                      fontSize: 14,
                                                      fontWeight: FontWeight.w600,
                                                      color: MyColors.darkBlue.withOpacity(0.8),
                                                    ),
                                                  ),
                                                  Text(
                                                    controller.statisticList[index].count.toString(),
                                                    style: TextStyle(
                                                      fontFamily: AppTheme.fontPoppinsMedium,
                                                      fontSize: 35,
                                                      fontWeight: FontWeight.w800,
                                                      color: MyColors.darkBlue,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                    ],
                                  ),
                                );
                              }),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class Statistics {
  String? name;
  String? count;

  Statistics({
    this.name,
    this.count,
  });
}
