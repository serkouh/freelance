import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tawdaw/screens/buyer/Categories/widget/choose_category.dart';
import '../../../../services/TranslationService.dart';
import '../../../../widgets/spaces.dart';
import '../../../../widgets/tawdawappbar.dart';
import '../../Home/controller/home_controller.dart';
import '../../Languages/controller/languages_controller.dart';
import '../controller/categories_controller.dart';
import '../widget/categories.dart';

class CategoriesScreen extends GetView<CategoriesController> {
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: GestureDetector(
            onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
            child: Container(
              width: double.infinity,
              height: double.infinity,
              color: Theme.of(context).backgroundColor,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Container(
                        padding:
                            const EdgeInsets.only(top: 20, left: 20, right: 20),
                        child: TawDawAppBar()),
                    kSpaceVert20,
                    Container(
                      margin: const EdgeInsets.only(top: 20, left: 20),
                      child: ChooseCategory(
                        title: "Choose category",
                      ),
                    ),
                    CategoriesWidget(),
                    kSpaceVert20,
                  ],
                ),
              ),
            )),
      ),
    );
  }
}
