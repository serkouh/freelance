import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:page_transition/page_transition.dart';
import 'package:tawdaw/screens/buyer/Home/widgets/marks/brand_products.dart';

import '../../../../../models/marks.dart';
import '../../../../../routes/app_routes.dart';
import '../../../../../utils/assets.dart';
import '../../../../../widgets/CachedNetworkImage.dart';
import '../../../../../widgets/spaces.dart';
import '../../../Products/controller/Product_controller.dart';
import '../../controller/brand_controller.dart';

class OurMarksList extends GetView<BrandController> {
  var productsController = Get.find<ProductsController>();
  @override
  Widget build(BuildContext context) {
    Widget buildProducts(
      BuildContext context,
      int index,
    ) {
      Brands brand = controller.allBrandListByPage[index];
      return GestureDetector(
        onTap: () {
          productsController.page.value = 1;
          productsController.getAllConfirmedProductsByBrand(
              brand.id, productsController.page.value);
          Navigator.push(
              context,
              PageTransition(
                  type: PageTransitionType.leftToRight,
                  duration: Duration(milliseconds: 1000),
                  child: BrandProducts()));
          // Get.toNamed(Routes.BrandProducts);
        },
        child: Container(
            margin: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 10),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context).shadowColor,
                  offset: const Offset(
                    0.0,
                    6.0,
                  ),
                  blurRadius: 10.0,
                  spreadRadius: 0.0,
                ), //BoxShadow
              ],
              borderRadius: const BorderRadius.all(Radius.circular(20)),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          '${brand.brandName}',
                          textAlign: TextAlign.left,
                          style: TextStyle(
                              fontFamily: "Poppins",
                              fontWeight: FontWeight.w800,
                              color: Theme.of(context).iconTheme.color,
                              fontSize: 15.0),
                        ),
                      ],
                    ),
                  ),
                  kSpaceVert20,
                  Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(shape: BoxShape.circle),
                      child: brand.imageUrl != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(50.0),
                              child: Image.network(
                                brand.imageUrl!,
                                width: 100,
                                fit: BoxFit.cover,
                              ),
                            )
                          : Image.asset(
                              KbrandImagePlaceHolder,
                              width: 100,
                              fit: BoxFit.cover,
                            )),
                ],
              ),
            )),
      );
    }
    // For example wrap with fade transition

    return Obx(() {
      if (controller.allBrandListByPage.isEmpty) {
        return Container();
      }
      return Column(
        children: [
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20.0),
            width: double.infinity,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  child: Container(
                    child: Text("Our brands".tr,
                        style: Theme.of(context).textTheme.headline2),
                  ),
                ),
                // Container(
                //   child: Text(
                //     "Voir tout",
                //     style: Theme.of(context).textTheme.headline1,
                //   ),
                // ),
              ],
            ),
          ),
          SingleChildScrollView(
            controller: controller.scrollController,
            physics: BouncingScrollPhysics(),
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Container(
                  height: 150,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    shrinkWrap: true,
                    itemCount: controller.allBrandListByPage.length,
                    itemBuilder: buildProducts,
                  ),
                ),
                controller.isLoading.value
                    ? const CircularProgressIndicator()
                    : Container(),
                Container()
              ],
            ),
          ),
        ],
      );
    });
  }
}

class CollaborationsImage extends StatelessWidget {
  CollaborationsImage(
      {key, required this.productImage, required this.buyerImage});
  String? productImage;
  String? buyerImage;
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
            decoration: const BoxDecoration(
                borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              bottomLeft: Radius.circular(20),
            )),
            child: CachedNetImage(
              url: "$productImage",
              height: 100,
              width: 100,
              borderRadius: BorderRadius.circular(50),
            )),
        Container(
            alignment: Alignment.bottomRight,
            width: MediaQuery.of(context).size.width,
            margin: const EdgeInsets.only(top: 60, right: 10),
            child: CachedNetImage(
              url: "$buyerImage",
              height: 40,
              width: 40,
              borderRadius: BorderRadius.circular(50),
              fit: BoxFit.cover,
            )),
      ],
    );
  }
}
