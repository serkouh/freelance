import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:followup/app/data/models/colie_data.dart';
import 'package:followup/app/data/models/stockInfo.dart';
import 'package:followup/app/routes/app_pages.dart';
import 'package:followup/utils/assets.dart';
import 'package:followup/widgets/spaces.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

class StockProductTileWidget extends StatelessWidget {
  const StockProductTileWidget({
    Key? key,
    required this.stockItem,
    required this.outputDate,
    this.givenMarg,
    this.fromSource,
  }) : super(key: key);

  final String? fromSource;
  final StockInfo stockItem;
  final EdgeInsetsGeometry? givenMarg;
  final String outputDate;

  @override
  Widget build(BuildContext context) {
    bool isLocaleSetToArabic = Directionality.of(context) == TextDirection.rtl;
    return Container(
      margin: givenMarg ?? const EdgeInsets.symmetric(vertical: 10.0, horizontal: 20),
      alignment: Alignment.center,
      // height: 65,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color.fromARGB(255, 145, 145, 145),
            offset: Offset(
              0.0,
              4.0,
            ),
            blurRadius: 8.0, // Adjust the blur radius for a softer or sharper shadow
            spreadRadius: 0.0, // Adjust the spread radius if needed
          ), //BoxShadow
        ],
        color: Colors.white,
      ),
      child: Material(
        borderRadius: BorderRadius.circular(20),
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            // categoriesController.SelectedSousCategory.value = index;
            // categoriesController.getAllProducts(categoriesController.SelectedSousCategory.value);
            Get.toNamed(Routes.SINGLE_PRODUCT, arguments: [stockItem, fromSource]);
          },
          child: Row(
            children: [
              Container(
                height: 65,
                padding: const EdgeInsets.fromLTRB(8.0, 5.0, 5.0, 5.0),
                decoration: BoxDecoration(
                  border: isLocaleSetToArabic
                      ? Border(
                          left: BorderSide(
                            color: Theme.of(context).primaryColor.withOpacity(0.2),
                            width: 1.0,
                          ),
                        )
                      : Border(
                          right: BorderSide(
                            color: Theme.of(context).primaryColor.withOpacity(0.2),
                            width: 1.0,
                          ),
                        ),
                  borderRadius: isLocaleSetToArabic
                      ? const BorderRadius.only(
                          topRight: Radius.circular(20),
                          bottomRight: Radius.circular(20),
                        )
                      : const BorderRadius.only(
                          topLeft: Radius.circular(20),
                          bottomLeft: Radius.circular(20),
                        ),
                  // color: Color(0xFFF8F8F8),
                  color: const Color(0xFFF5F5F5),
                ),
                child: Hero(
                  tag: "${stockItem.referenceColie!}-$fromSource",
                  child: Image.asset(coliIcon, width: 50),
                ),
              ),
              const SizedBox(width: 8.0),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(text: "Product".tr),
                                const TextSpan(text: ": "),
                                TextSpan(
                                  text: stockItem.referenceColie,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            textAlign: TextAlign.left,
                            style: TextStyle(
                              fontFamily: "Poppins",
                              color: Theme.of(context).iconTheme.color,
                              fontSize: 17.0,
                            ),
                          ),
                          SizedBox(height: 2.0),
                          Text(
                            outputDate,
                            textAlign: TextAlign.left,
                            style: const TextStyle(
                              fontFamily: "Poppins",
                              fontWeight: FontWeight.w800,
                              color: Colors.grey,
                              fontSize: 11.0,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      kSpaceVert10,
                      // Text(
                      //   "Designation".tr +
                      //       ' ${stockItem.designation}',
                      //   textAlign: TextAlign.left,
                      //   style: TextStyle(
                      //       fontFamily: "Poppins",
                      //       fontWeight: FontWeight.w800,
                      //       color: Theme.of(context)
                      //           .focusColor,
                      //       fontSize: 15.0),
                      // ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10.0, 10.0, 8.0, 10.0),
                child: Container(
                  height: 45,
                  width: 45,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.green, width: 2.0),
                    color: Colors.green[50], //Theme.of(context).primaryColor,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${stockItem.quantiteDisponible}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: "Poppins",
                      // fontWeight: FontWeight.w800,
                      color: Colors.green,
                      // color: Colors.white,
                      fontSize: 15.0,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
