import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tawdaw/screens/buyer/Home/widgets/home_categories.dart';
import 'package:tawdaw/screens/buyer/Home/widgets/popular%20products/popularproducts_widget.dart';
import 'package:tawdaw/screens/buyer/Home/widgets/popular%20products/popularproducts_widget.dart';
import 'package:tawdaw/screens/buyer/Categories/widget/categories.dart';
import '../../../services/TranslationService.dart';
import '../../../services/auth_service.dart';
import '../Products/controller/Product_controller.dart';
import '/widgets/spaces.dart';
import 'controller/home_controller.dart';
import 'widgets/bestPromoted/bestPromoted.dart';
import 'widgets/carouselslider_widget.dart';
import 'widgets/marks/ourMarks.dart';
import 'widgets/recentViewed/recentViewed.dart';
import 'widgets/welcome_widget.dart';

class HomeScreen extends GetView<HomeController> {
  HomeScreen({key});
  ProductsController productsController = Get.put(ProductsController());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        height: double.infinity,
        width: double.infinity,
        color: Theme.of(context).backgroundColor,
        child: RefreshIndicator(
          onRefresh: () {
            productsController
                .getPopularProducts(productsController.page.value);
            productsController.getRecentViewedProducts();
            productsController.getPromotedProducts();
            return Future.value(true);
          },
          child: SingleChildScrollView(
            child: Column(
              children: [
                WelcomeWidget(),
                CarouselSliderWidget(),
                Container(
                  margin: const EdgeInsets.only(top: 20),
                  child: Column(
                    children: [
                      BestPromotedProductsList(),

                      HomeCategories(),
                      kSpaceVert20,

                      OurMarksList(),
                      kSpaceVert20,
                      RecentViewedProductsList(),
                      kSpaceVert20,

                      ProductsList(),

                      kSpaceVert20,

                      // RecentActivity(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
