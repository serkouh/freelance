import 'package:followup/app/data/models/colie_data.dart';
import 'package:followup/app/modules/operation/controllers/operation_controller.dart';
import 'package:followup/app/modules/operation/views/local-widgets/product_tile.dart';
import 'package:followup/app/routes/app_pages.dart';
import 'package:followup/utils/assets.dart';
import 'package:followup/utils/size.dart';
import 'package:followup/widgets/spaces.dart';
import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';

import '../../../data/models/stockInfo.dart';

enum ColieType { In, Out, Retour }

class StockInfoListScreen extends GetView<OperationController> {
  StockInfoListScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).backgroundColor,
      appBar: AppBar(
        centerTitle: true,
        elevation: 0,
        title: Text(
          "Traceability tracking".tr,
          textAlign: TextAlign.left,
          style: const TextStyle(
            color: Colors.black,
            fontFamily: "Poppins",
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: DefaultTabController(
        length: 3,
        child: Scaffold(
          // backgroundColor: const Color(0xFFF5F5F5),
          appBar: PreferredSize(
            preferredSize: const Size.fromHeight(50),
            child: AppBar(
              bottom: TabBar(
                tabs: [
                  Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.arrow_upward),
                        SizedBox(width: 5),
                        Text('In'.tr),
                      ],
                    ),
                  ),
                  Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.arrow_downward),
                        SizedBox(width: 5),
                        Text('Out'.tr),
                      ],
                    ),
                  ),
                  Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.loop),
                        SizedBox(width: 5),
                        Text('Returned'.tr),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          body: TabBarView(
            children: [
              buildTabContent(context, colieType: ColieType.In),
              buildTabContent(context, colieType: ColieType.Out),
              buildTabContent(context, colieType: ColieType.Retour),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildTabContent(BuildContext context, {ColieType colieType = ColieType.In}) {
    // final OperationController controller = Get.find();

    List<ColieData> getColies() {
      if (controller.isLoading.value) {
        return <ColieData>[];
      }
      late List<ColieData> colies;
      switch (colieType) {
        case ColieType.In:
          colies = controller.coliesDataList.where((data) => data.etat == "In").toList();
          break;

        case ColieType.Out:
          colies = controller.coliesDataList.where((data) => data.etat == "Out").toList();
          break;

        case ColieType.Retour:
          colies = controller.coliesDataList.where((data) => data.etat == "Retour").toList();
          break;
        default:
          colies = [];
      }
      return colies;
    }

    return SingleChildScrollView(
      child: Container(
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Obx(() {
              if (controller.isLoading.value) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 200, horizontal: 20),
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                );
              }
              if (getColies().isEmpty) {
                return Container(
                  alignment: Alignment.center,
                  margin: const EdgeInsets.symmetric(vertical: 200, horizontal: 20),
                  child: Column(
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 50,
                        color: Theme.of(context).iconTheme.color,
                      ),
                      kSpaceVert5,
                      Text(
                        "There is no items on stock".tr,
                        style: TextStyle(
                          fontFamily: "Poppins",
                          fontWeight: FontWeight.w500,
                          fontSize: 18.0,
                          color: Theme.of(context).iconTheme.color,
                          //  fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                );
              }
              final colies = getColies();
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  kSpaceVert20,
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          "${colies.length} ${'Products'.tr}",
                          textAlign: TextAlign.left,
                          style: const TextStyle(
                            fontFamily: "Poppins",
                            fontWeight: FontWeight.w700,
                            color: Color.fromARGB(255, 129, 129, 129),
                            fontSize: 20.0,
                          ),
                        ),
                        const Spacer(),
                        SizedBox(
                          height: 30,
                          width: 30,
                          child: IconButton(
                            tooltip: "refresh".tr,
                            onPressed: () async {
                              await controller.getAllColieData();
                            },
                            iconSize: 18,
                            padding: EdgeInsets.zero,
                            style: ButtonStyle(
                              backgroundColor: MaterialStateProperty.resolveWith(
                                (states) {
                                  if (states.contains(MaterialState.pressed)) {
                                    return const Color(0xFF152AAE);
                                  }
                                  return const Color(0xAA152AAE);
                                },
                              ),
                            ),
                            icon: const Icon(
                              Icons.refresh_rounded,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        kSpaceHor10,
                        SizedBox(
                          height: 30,
                          width: 30,
                          child: IconButton(
                            tooltip: "sort".tr,
                            onPressed: () async {
                              controller.sortDataList();
                            },
                            iconSize: 18,
                            padding: EdgeInsets.zero,
                            style: ButtonStyle(
                              backgroundColor: MaterialStateProperty.resolveWith(
                                (states) {
                                  if (states.contains(MaterialState.pressed)) {
                                    return const Color(0xFF152AAE);
                                  }
                                  return const Color(0xAA152AAE);
                                },
                              ),
                            ),
                            icon: Icon(
                              controller.sortAsc.value ? Icons.arrow_drop_down_sharp : Icons.arrow_drop_up_sharp,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  kSpaceVert20,
                  ListView.builder(
                    reverse: true,
                    itemCount: colies.length,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    itemBuilder: (ctx, index) {
                      ColieData colieDataItem = colies[index];
                      var outputFormat = DateFormat('dd MMMM, yyyy (hh:mm)', Intl.getCurrentLocale());
                      var outputDate = outputFormat.format(colieDataItem.createdAt ?? DateTime.now());
                      return ProductTileWidget(
                        fromSource: "suiviv-de-tracabiliti",
                        colieDataItem: colieDataItem,
                        outputDate: outputDate,
                      );
                    },
                  ),
                  kSpaceVert50,
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}


// Widget OrderWidget(BuildContext context, String title, {required color}) {
//   return Row(
//     children: [
//       kSpaceHor20,
//       Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           Text(
//             "$title",
//             style: TextStyle(
//               fontFamily: "Poppins",
//               fontSize: 20,
//               color: color,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//         ],
//       )
//     ],
//   );
// }
