import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:page_transition/page_transition.dart';
import 'package:tawdaw/screens/buyer/Categories/widget/CategoriesTabsView.dart';
import 'package:tawdaw/screens/buyer/Categories/widget/categories.dart';
import 'package:tawdaw/screens/buyer/Categories/widget/category_products.dart';
import 'package:tawdaw/screens/buyer/Messages/view/requests_screen.dart';

import '../controller/categories_controller.dart';
import '../../../../widgets/spaces.dart';
import '../../../../widgets/tawdawappbar.dart';
import '../../Home/widgets/bestPromoted/ListBestPromotionProduct.dart';
import '../../Home/widgets/bestPromoted/bestPromoted.dart';
import '../widget/choose_category.dart';
import '../widget/sous_category_widget.dart';

class SousCategoriesScreen extends GetView<CategoriesController> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: GestureDetector(
            onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
            child: SingleChildScrollView(
              child: Container(
                color: Theme.of(context).backgroundColor,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                        padding:
                            const EdgeInsets.only(top: 20, left: 20, right: 20),
                        child: TawDawAppBar()),
                    kSpaceVert20,
                    CategoriesTabsView(),
                    SousCategoriesWidget(),
                    kSpaceVert15,
                    CategoryProducts(),
                  ],
                ),
              ),
            )),
      ),
    );
  }
}
