import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:followup/app/data/models/colie_data.dart';
import 'package:followup/utils/assets.dart';
import 'package:followup/utils/size.dart';
import 'package:followup/widgets/spaces.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

class SingleMovementScreen extends StatelessWidget {
  const SingleMovementScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final ColieData? colieData = (Get.arguments as List).first;
    final String fromSource = (Get.arguments as List).last;

    final iscolieDataAvailable = colieData != null;
    final double upperSectionHeight = height * 0.3;

    if (!iscolieDataAvailable) {
      return Container();
    }

    var outputFormat = DateFormat('dd/MM/yyyy hh:mm', Intl.getCurrentLocale());
    var formattedDate = outputFormat.format(colieData!.createdAt ?? DateTime.now());

    return Scaffold(
      body: SingleChildScrollView(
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
                            //   colieData?.referenceColie ?? "Unavailable",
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
            Align(
              alignment: Alignment.topCenter,
              // top: upperSectionHeight - 50,
              // left: 0,
              // right: 0,
              // bottom: 0,
              child: Padding(
                padding: EdgeInsets.fromLTRB(15, upperSectionHeight - 50, 15, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Hero(
                          tag: "${colieData.referenceColie!}-$fromSource",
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
                    kSpaceVert10,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.all(Radius.circular(10.0)),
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
                                    colieData.referenceColie ?? "Indisponible",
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
                    kSpaceVert30,
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Product's information".tr,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: const Color.fromARGB(255, 21, 42, 174),
                            ),
                      ),
                    ),
                    kSpaceVert10,
                    // GridView.builder(
                    //   shrinkWrap: true,
                    //   physics: const NeverScrollableScrollPhysics(),
                    //   gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    //     crossAxisCount: 2,
                    //     crossAxisSpacing: 15,
                    //     mainAxisSpacing: 15,
                    //     childAspectRatio: 5 / 4,
                    //   ),
                    //   itemCount: 3,
                    //   padding: EdgeInsets.zero,
                    //   itemBuilder: (context, index) {
                    //     final items = [
                    //       _buildInfoContent(
                    //         title: "",
                    //         subTitle: "",
                    //         child: Column(
                    //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    //           crossAxisAlignment: CrossAxisAlignment.start,
                    //           children: [
                    //             Text(
                    //               "Quantity".tr,
                    //               style: const TextStyle(
                    //                 fontFamily: "Poppins",
                    //                 fontWeight: FontWeight.bold,
                    //                 fontSize: 13.0,
                    //                 color: Colors.black,
                    //               ),
                    //             ),
                    //             const SizedBox(height: 5),
                    //             ListTile(
                    //               minLeadingWidth: 0.0,
                    //               contentPadding: EdgeInsets.zero,
                    //               title: const Text(
                    //                 "Before Treatment",
                    //                 style: TextStyle(
                    //                   fontFamily: "Poppins",
                    //                   fontWeight: FontWeight.w500,
                    //                   fontSize: 12,
                    //                   color: Color.fromARGB(255, 21, 42, 174),
                    //                 ),
                    //               ),
                    //               subtitle: Text(
                    //                 "${colieData.quantiteAvantTraitement.toString()} UNIT",
                    //                 // style: const TextStyle(
                    //                 //   fontFamily: "Poppins",
                    //                 //   fontWeight: FontWeight.w500,
                    //                 //   fontSize: 20.0,
                    //                 //   color: Color.fromARGB(255, 21, 42, 174),
                    //                 // ),
                    //               ),
                    //             ),
                    //             ListTile(
                    //               minLeadingWidth: 0.0,
                    //               contentPadding: EdgeInsets.zero,
                    //               title: const Text(
                    //                 "After Treatment",
                    //                 style: TextStyle(
                    //                   fontFamily: "Poppins",
                    //                   fontWeight: FontWeight.w500,
                    //                   fontSize: 12,
                    //                   color: Color.fromARGB(255, 21, 42, 174),
                    //                 ),
                    //               ),
                    //               subtitle: Text(
                    //                 colieData.quantiteApresTraitement != null ? "${colieData.quantiteApresTraitement.toString()} UNIT" : "Unavailable".tr,
                    //                 // style: const TextStyle(
                    //                 //   fontFamily: "Poppins",
                    //                 //   fontWeight: FontWeight.w500,
                    //                 //   fontSize: 20.0,
                    //                 //   color: Color.fromARGB(255, 21, 42, 174),
                    //                 // ),
                    //               ),
                    //             ),
                    //           ],
                    //         ),
                    //       ),
                    //       _buildInfoContent(
                    //         title: "Available quantity".tr,
                    //         subTitle: "${colieData.quantiteAvantTraitement.toString()} UNIT",
                    //       ),
                    //       _buildInfoContent(
                    //         title: "Date added".tr,
                    //         subTitle: formattedDate,
                    //       ),
                    //     ];
                    //     return items[index];
                    //   },
                    // ),
                    StaggeredGrid.count(
                      crossAxisCount: 2,
                      mainAxisSpacing: 15,
                      crossAxisSpacing: 15,
                      children: [
                        StaggeredGridTile.fit(
                          crossAxisCellCount: 1,
                          child: _buildInfoContent(
                            title: "",
                            subTitle: "",
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Quantity".tr,
                                  style: const TextStyle(
                                    fontFamily: "Poppins",
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12.0,
                                    color: Colors.black,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                ListTile(
                                  minLeadingWidth: 0.0,
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(
                                    "Before Treatment".tr,
                                    style: const TextStyle(
                                      fontFamily: "Poppins",
                                      fontWeight: FontWeight.w500,
                                      color: Colors.black87,
                                      fontSize: 12,
                                    ),
                                  ),
                                  subtitle: Text(
                                    "${colieData.quantiteAvantTraitement.toString()} UNIT",
                                    style: const TextStyle(
                                      color: Color.fromARGB(255, 21, 42, 174),
                                    ),
                                  ),
                                ),
                                ListTile(
                                  minLeadingWidth: 0.0,
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(
                                    "After Treatment".tr,
                                    style: const TextStyle(
                                      fontFamily: "Poppins",
                                      fontWeight: FontWeight.w500,
                                      fontSize: 12,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  subtitle: Text(
                                    colieData.quantiteApresTraitement != null ? "${colieData.quantiteApresTraitement.toString()} UNIT" : "Unavailable".tr,
                                    style: const TextStyle(
                                      color: Color.fromARGB(255, 21, 42, 174),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        StaggeredGridTile.fit(
                          crossAxisCellCount: 1,
                          child: _buildInfoContent(
                            title: "Date added".tr,
                            subTitle: formattedDate,
                          ),
                        ),
                        StaggeredGridTile.fit(
                          crossAxisCellCount: 1,
                          child: _buildInfoContent(
                            title: "Price".tr,
                            subTitle: colieData.prix != null ? "${(colieData.prix! ~/ 1).toString()} MAD" : "Unavailable",
                          ),
                        ),
                        if (colieData.motif != null)
                          StaggeredGridTile.fit(
                            crossAxisCellCount: 1,
                            child: _buildInfoContent(
                              title: "Motive".tr,
                              subTitle: colieData.motif!,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 40),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Supplier's information".tr,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: const Color.fromARGB(255, 21, 42, 174),
                            ),
                      ),
                    ),
                    SizedBox(
                      width: double.infinity,
                      child: DataTable(
                        headingRowHeight: 15.0,
                        horizontalMargin: 0.0,
                        checkboxHorizontalMargin: 0,
                        columnSpacing: 30,
                        dataTextStyle: const TextStyle(
                          overflow: TextOverflow.ellipsis,
                        ),
                        columns: const [
                          DataColumn(label: Text('')),
                          DataColumn(label: Text('')),
                        ],
                        rows: [
                          DataRow(
                            cells: [
                              DataCell(Text('Name'.tr)),
                              DataCell(
                                Text(
                                  colieData.fournisseur!.name,
                                  style: const TextStyle(
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          DataRow(cells: [
                            DataCell(Text('Email'.tr)),
                            DataCell(
                              Text(colieData.fournisseur!.email!),
                            ),
                          ]),
                          DataRow(
                            cells: [
                              DataCell(Text('Phone'.tr)),
                              DataCell(
                                Text(colieData.fournisseur!.telephone!),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    kSpaceVert30,
                    if (colieData.etat == 'In')
                      const SizedBox.shrink()
                    else
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Recipient's information".tr,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: const Color.fromARGB(255, 21, 42, 174),
                              ),
                        ),
                      ),
                    colieData.etat == 'In'
                        ? const SizedBox.shrink()
                        : colieData.destinataire != null
                            ? SizedBox(
                                width: double.infinity,
                                child: DataTable(
                                  headingRowHeight: 15.0,
                                  horizontalMargin: 0.0,
                                  checkboxHorizontalMargin: 0,
                                  columnSpacing: 30,
                                  dataTextStyle: const TextStyle(
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  columns: const [
                                    DataColumn(label: Text('')),
                                    DataColumn(label: Text('')),
                                  ],
                                  rows: [
                                    DataRow(
                                      cells: [
                                        DataCell(Text('Name'.tr)),
                                        DataCell(
                                          Text(
                                            colieData.destinataire!.name!,
                                          ),
                                        ),
                                      ],
                                    ),
                                    DataRow(cells: [
                                      DataCell(Text('Email'.tr)),
                                      DataCell(
                                        Text(colieData.destinataire!.email!),
                                      ),
                                    ]),
                                    DataRow(cells: [
                                      DataCell(Text('Phone'.tr)),
                                      DataCell(
                                        Text(colieData.destinataire!.telephone!),
                                      ),
                                    ]),
                                  ],
                                ),
                              )
                            : Container(
                                width: double.infinity,
                                padding: EdgeInsets.symmetric(vertical: 30, horizontal: 40),
                                margin: EdgeInsets.only(top: 10.0),
                                alignment: Alignment.center,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFF5F5F5),
                                ),
                                child: Text(
                                  "There is no recipient associated with this product.".tr,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 12.0,
                                    color: Colors.black54,
                                  ),
                                ),
                              ),
                    kSpaceVert25,
                  ],
                ),
              ),
            ),
            // Text(colieData.quantiteDisponible?.toString() ?? ""),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoContent({required String title, required String subTitle, Widget? child}) {
    return Card(
      color: const Color.fromARGB(255, 255, 255, 255),
      shadowColor: Colors.grey.withOpacity(0.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
      margin: EdgeInsets.zero,
      child: Container(
        // width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 15.0),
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
        child: child ??
            Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: "Poppins",
                    fontWeight: FontWeight.bold,
                    fontSize: 12.0,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  subTitle,
                  style: const TextStyle(
                    fontFamily: "Poppins",
                    fontWeight: FontWeight.w500,
                    fontSize: 13.0,
                    color: Color.fromARGB(255, 21, 42, 174),
                  ),
                ),
              ],
            ),
      ),
    );
  }
}
