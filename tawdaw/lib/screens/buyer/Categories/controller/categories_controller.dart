import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tawdaw/models/Categories.dart';
import 'package:tawdaw/models/Products.dart';
import 'package:tawdaw/utils/assets.dart';

import '../../../../Provider/Category_provider.dart';
import '../../../../Repositories/category_repository.dart';
import '../../../../models/SubCategories.dart';
import '../../../../models/cart.dart';
import '../../../../models/marks.dart';
import '../../../../models/souCategories.dart';
import '../../../../utils/size.dart';
import '../../../../utils/utils.dart';

class CategoriesController extends GetxController {
  @override
  void onInit() {
    getAllCategories();
    // categoriesController.allCategoryProducts
    //     .addAll(categoriesController.popularProductsList);
    super.onInit();
  }

  CategoriesController() {
    categoryRepository = CategoryRepository();
  }

  CategoryRepository? categoryRepository;
// final CategoriesController categoriesController = Get.find();
  final scrollController = ScrollController();
  var isLoadingMore = false.obs;

  var SelectedCategory = 0.obs;
  var SelectedSousCategory = 0.obs;
  var isLoading = false.obs;
  var page = 1.obs;
  var allCategories = [].obs;
  var allSousCategories = [].obs;
  List<Categories> fetchedCategories = [];
  List<Subcategories> fetchedSousCategories = [];

  void getAllCategories() async {
    try {
      allCategories.clear();
      isLoading(true);
      allCategories.add(
        Categories(
          nameCatFr: 'Tous les produits',
          nameCatAr: "جميع المنتجات",
          imageUrl:
              "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRhsvO6968hQDcOZjkNUK44Z8AVYropqzc8F-en7C3n_eKxDikv4cXz9qDdmsCTZZca28E&usqp=CAU",
        ),
      );
      var fechedCategriesList =
          await CategoryApiProvider().getAllCategories(page.value);
      allCategories.addAll(fechedCategriesList);
    } catch (e) {
      Get.showSnackbar(Utils.ErrorSnackBar(message: "$e".toString()));
    } finally {
      isLoading(false);
    }
  }

  void getAllSousCategoriesById(categoryid) async {
    try {
      allSousCategories.clear();
      isLoading(true);

      var fechedSousCategriesList = await CategoryApiProvider()
          .getAllSousCategories(categoryid, page.value);
      allSousCategories.add(
        Subcategories(
          nameScatFr: 'Tous les produits de la categorie',
          nameScatAr: 'جميع المنتجات في الفئة',
          imageUrl:
              "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRhsvO6968hQDcOZjkNUK44Z8AVYropqzc8F-en7C3n_eKxDikv4cXz9qDdmsCTZZca28E&usqp=CAU",
        ),
      );
      allSousCategories.addAll(fechedSousCategriesList);
    } catch (e) {
      Get.showSnackbar(Utils.ErrorSnackBar(message: "$e".toString()));
    } finally {
      isLoading(false);
    }
  }

  void scrollToIndex(int index) {
    // Calculate the scroll offset based on the index and item height
    double offset = index * height;

    scrollController.animateTo(
      offset,
      duration: Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  Future<void> refreshData() {
    if (scrollController.position.pixels ==
        scrollController.position.maxScrollExtent) {
      try {
        isLoadingMore.value = true;
        Future.delayed(
          Duration(seconds: 0, milliseconds: 2000),
          () {},
        );

        print("Added");
      } finally {
        isLoadingMore.value = false;
      }
    }
    return Future.value(true);
  }
}
