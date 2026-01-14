import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:tawdaw/models/Products.dart';
import 'package:tawdaw/screens/buyer/Categories/controller/categories_controller.dart';

import '../../../../Provider/products_provider.dart';
import '../../../../models/cartProduct.dart';
import '../../../../utils/utils.dart';
import '../../../../widgets/CachedNetworkImage.dart';
import '../../cart/controller/cart_controller.dart';

class ProductsController extends GetxController {
  var filled = false.obs;

  final CategoriesController categoriesController = Get.find();
  @override
  void onInit() {
    getPopularProducts(page.value);
    getRecentViewedProducts();
    getPromotedProducts();
    allProductBySubCatescrollListener();
    favoriteProductscrollListener();
    allCategoryProductscrollListener();
    allProductScrollListener();
    super.onInit();
  }

  @override
  void onClose() {
    allProductBySubCatescrollController
        .removeListener(allProductBySubCatescrollListener);
    favoriteProductscrollController
        .removeListener(favoriteProductscrollListener);
    allCategoryProductscrollController
        .removeListener(allCategoryProductscrollListener);
    allProductScrollController.removeListener(allProductScrollListener);
  }

  ProductsController() {
    productsApiProvider = ProductsApiProvider();
  }
  var isLoading = false.obs;
  var selectedMenu = 'Latest'.obs;
  var categoryId = 0.obs;
  // var qte = 1.obs;
  var product = CartProduct().obs;
  // var qte = 1.obs;
  ScrollController allProductScrollController = ScrollController();
  ScrollController allCategoryProductscrollController = ScrollController();
  ScrollController favoriteProductscrollController = ScrollController();
  ScrollController allProductBySubCatescrollController = ScrollController();

// ScrollController scrollController = ScrollController();
  ProductsApiProvider? productsApiProvider;
  var productsImages = <CachedNetImage>[].obs;
  var allConfirmedProducts = [].obs;
  var popularProducts = [].obs;
  var allConfirmedProductsByBrand = [].obs;
  var allConfirmedProductsBySubCategory = [].obs;
  var allConfirmedProductsByCategory = [].obs;
  var favoriteProducts = [].obs;
  var recentViewedProducts = [].obs;
  var bestPromotedProducts = [].obs;
  var productImageIndex = 0.obs;
  var page = 1.obs;

  void getAllConfirmedProducts(pageNum) async {
    // allConfirmedProducts.clear();
    try {
      // isLoading(true);

      var fechedProductsList =
          await productsApiProvider!.getAllConfirmedProducts(pageNum);
      // allConfirmedProducts.addAll(fechedProductsList);

      // allConfirmedProducts.value = fechedProductsList;
      if (pageNum == 1) {
        allConfirmedProducts.value = fechedProductsList;
        page.value++;
      }
      if (pageNum != 1) {
        if (!allConfirmedProducts.contains(fechedProductsList)) {
          allConfirmedProducts.addAll(fechedProductsList);
          page.value++;
        }
      }

      if (fechedProductsList.isEmpty) {
        page.value--;
      }
    } finally {
      // isLoading(false);
    }
  }

  void getPopularProducts(pageNum) async {
    try {
      var fechedProductsList =
          await productsApiProvider!.getPopularProducts(pageNum);
      popularProducts.addAll(fechedProductsList);

      if (pageNum == 1) {
        popularProducts.value = fechedProductsList;
        page.value++;
      }
      if (pageNum != 1) {
        if (!popularProducts.contains(fechedProductsList)) {
          popularProducts.addAll(fechedProductsList);
          page.value++;
        }
      }

      if (fechedProductsList.isEmpty) {
        page.value--;
      }
    } catch (e) {
      // Get.showSnackbar(Utils.ErrorSnackBar(message: e.toString()));
    } finally {}
  }

  void getPromotedProducts() async {
    isLoading(true);

    try {
      var fechedProductsList = await productsApiProvider!.getPromotedProducts();

      bestPromotedProducts.value = fechedProductsList;

      //  if (pageNum == 1) {
      //     bestPromotedProducts.value = fechedProductsList;
      //     page.value++;
      //   }
      //   if (pageNum != 1) {
      //     if (!bestPromotedProducts.contains(fechedProductsList)) {
      //       bestPromotedProducts.addAll(fechedProductsList);
      //       page.value++;
      //     }
      //   }

      //   if (fechedProductsList.isEmpty) {
      //     page.value--;
      //   }

      // popularProducts.add(Product(
      //   id: 1,
      //   referenceTawdaw: "TAWDAW-358630",
      //   referenceProduct: "HB-4562",
      //   nameProduct: "PERSSEUSE",
      //   description: "PERSSEUSE 12V",
      //   typePrice: "priced",
      //   qteStock: 120,
      //   qteMinVente: 120,
      // ));
    } catch (e) {
      // Get.showSnackbar(Utils.ErrorSnackBar(message: e.toString()));
    } finally {
      isLoading(false);
    }
  }

  void getRecentViewedProducts() async {
    isLoading(true);

    try {
      if (productsApiProvider == null) {
      } else {
        var fechedProductsList =
            await productsApiProvider!.recentViewedProducts();

        recentViewedProducts.value = fechedProductsList;
      }
    } finally {
      isLoading(false);
    }
  }

  void getAllConfirmedProductsByBrand(id, pageName) async {
    // isLoading(true);

    try {
      var fechedProductsList = await productsApiProvider!
          .getAllConfirmedProductsByBrand(id, pageName);
      if (pageName == 1) {
        allConfirmedProductsByBrand.value = fechedProductsList;
      }
      if (pageName != 1) {
        if (!allConfirmedProductsByBrand.contains(fechedProductsList)) {
          allConfirmedProductsByBrand.addAll(fechedProductsList);
        }
      }
      page.value++;
      if (fechedProductsList.isEmpty) {
        page.value--;
      }
    } finally {
      // isLoading(false);
    }
  }

  void getAllConfirmedProductsBySubCategory(id, pageName) async {
    try {
      var fechedProductsList = await productsApiProvider!
          .getAllConfirmedProductsBySubCategory(id, pageName);
      if (pageName == 1) {
        allConfirmedProductsBySubCategory.value = fechedProductsList;
      }
      if (pageName != 1) {
        if (!allConfirmedProductsBySubCategory.contains(fechedProductsList)) {
          allConfirmedProductsBySubCategory.addAll(fechedProductsList);
        }
      }
      page.value++;
      if (fechedProductsList.isEmpty) {
        page.value--;
      }
    }

    //  catch (e) {
    //   Get.showSnackbar(Utils.ErrorSnackBar(message: e.toString()));
    // }

     finally {}
  }

  void getAllCategoryProducts(id, pageName) async {
    // isLoading(true);
    // allConfirmedProductsByCategory.clear();

    try {
      List<Product> fechedProductsList = await productsApiProvider!
          .getAllConfirmedProductsByCategory(id, pageName);

      // allConfirmedProductsByCategory.value = fechedProductsList;

      // var fechedProductsList =
      //     await productsApiProvider!.getAllConfirmedProducts(pageName);
      // allConfirmedProducts.addAll(fechedProductsList);

      // allConfirmedProducts.value = fechedProductsList;
      if (pageName == 1) {
        allConfirmedProductsByCategory.value = fechedProductsList;

        categoryId.value = id;
        page.value++;
      }
      if (pageName != 1) {
        if (!allConfirmedProductsByCategory.contains(fechedProductsList)) {
          allConfirmedProductsByCategory.addAll(fechedProductsList);
          categoryId.value = id;

          page.value++;
        }
      }

      if (fechedProductsList.isEmpty) {
        categoryId.value = id;

        page.value--;
      }
    } finally {
      // isLoading(false);
    }
  }

  void getFavoriteProducts(pageName) async {
    isLoading(true);

    try {
      var fechedProductsList =
          await productsApiProvider!.getFavoriteProducts(pageName);
      favoriteProducts.addAll(fechedProductsList);
      if (pageName == 1) {
        favoriteProducts.value = fechedProductsList;
      }
      if (pageName != 1) {
        if (!favoriteProducts.contains(fechedProductsList)) {
          favoriteProducts.addAll(fechedProductsList);
        }
      }
      page.value++;
      if (fechedProductsList.isEmpty) {
        page.value--;
      }
    } finally {
      isLoading(false);
    }
  }

  addFavoriteProducts(
    Product likedProduct,
  ) async {
    isLoading(true);

    try {
      var fechedProductsList =
          await productsApiProvider!.putFavoriteProducts(likedProduct);

      if (fechedProductsList == 200) {
        final snackBar = SnackBar(
          backgroundColor: Colors.green,
          content: Text(
            'Product added to favorite products'.tr,
            style: TextStyle(
                fontFamily: "Poppins",
                fontWeight: FontWeight.w600,
                fontSize: 15.0),
          ),
          action: SnackBarAction(
            label: "Cancel".tr,
            onPressed: () {
              // Some code to undo the change.
            },
          ),
        );
        ScaffoldMessenger.of(Get.context!).showSnackBar(snackBar);
        page.value = 1;

        getFavoriteProducts(page.value);
      }
      if (fechedProductsList == 224) {
        final snackBar = SnackBar(
          backgroundColor: Colors.green,
          content: Text(
            'You already added this product to favorites'.tr,
            style: TextStyle(
                fontFamily: "Poppins",
                fontWeight: FontWeight.w600,
                fontSize: 15.0),
          ),
          action: SnackBarAction(
            label: "Cancel".tr,
            onPressed: () {
              // Some code to undo the change.
            },
          ),
        );
        ScaffoldMessenger.of(Get.context!).showSnackBar(snackBar);
      }
    } catch (e) {
      // Get.showSnackbar(Utils.ErrorSnackBar(message: "${e.toString()}"));
    } finally {
      isLoading(false);
    }
  }

  saveRecentProducts(
    Product recentProducts,
  ) async {
    try {
      var fechedProductsList =
          await productsApiProvider!.saveRecentProducts(recentProducts);

      if (fechedProductsList == 200) {
        page.value = 1;
        getRecentViewedProducts();
      }
    } catch (e) {
      // Get.showSnackbar(Utils.ErrorSnackBar(message: "${e.toString()}"));
    } finally {}
  }

  removeFavoriteProducts(Product likedProduct, page) async {
    isLoading(true);

    try {
      var fechedProductsList =
          await productsApiProvider!.deleteFavoriteProducts(likedProduct);

      if (fechedProductsList == 200) {
        final snackBar = SnackBar(
          backgroundColor: Colors.green,
          content: Text(
            'Product removed successfully'.tr,
            style: TextStyle(
                fontFamily: "Poppins",
                fontWeight: FontWeight.w600,
                fontSize: 15.0),
          ),
          action: SnackBarAction(
            label: "Cancel".tr,
            onPressed: () {
              // Some code to undo the change.
            },
          ),
        );
        ScaffoldMessenger.of(Get.context!).showSnackBar(snackBar);
        getFavoriteProducts(page);
      } else {
        update();
      }
    } catch (e) {
      // Get.showSnackbar(Utils.ErrorSnackBar(message: e.toString()));
    } finally {
      isLoading(false);
    }
  }

  askForDevis(Product product) async {
    isLoading(true);
    Get.log(product.id.toString());
    try {
      var fechedProductsList = await productsApiProvider!.askForDevis(product);

      if (fechedProductsList == 200) {
        final snackBar = SnackBar(
            backgroundColor: Colors.green,
            content: Text(
              'The estimate request has been sent'.tr,
              style: TextStyle(
                  fontFamily: "Poppins",
                  fontWeight: FontWeight.w600,
                  fontSize: 15.0),
            ),
            action: SnackBarAction(
              label: "Cancel".tr,
              onPressed: () {
                // Some code to undo the change.
              },
            ));

        ScaffoldMessenger.of(Get.context!).showSnackBar(snackBar);
      }
      if (fechedProductsList == 224) {
        print(fechedProductsList);
        final snackBar = SnackBar(
            backgroundColor: Color.fromARGB(255, 204, 196, 42),
            content: Text(
              'You already asked for this product devis'.tr,
              style: TextStyle(
                  fontFamily: "Poppins",
                  fontWeight: FontWeight.w600,
                  fontSize: 15.0),
            ),
            action: SnackBarAction(
              label: "Cancel".tr,
              onPressed: () {
                // Some code to undo the change.
              },
            ));

        ScaffoldMessenger.of(Get.context!).showSnackBar(snackBar);
      }
    } finally {
      isLoading(false);
    }
  }

  void allProductScrollListener() {
    allProductScrollController.addListener(() async {
      if (allProductScrollController.position.pixels ==
          allProductScrollController.position.maxScrollExtent) {
        getAllConfirmedProducts(page.value);
      }
    });
  }

  void allCategoryProductscrollListener() {
    allCategoryProductscrollController.addListener(() async {
      if (allCategoryProductscrollController.position.pixels ==
          allCategoryProductscrollController.position.maxScrollExtent) {
        getAllCategoryProducts(
            categoriesController.SelectedCategory.value, page.value);
      }
    });
  }

  void favoriteProductscrollListener() {
    favoriteProductscrollController.addListener(() async {
      if (favoriteProductscrollController.position.pixels ==
          favoriteProductscrollController.position.maxScrollExtent) {
        getFavoriteProducts(page.value);
      }
    });
  }

  void allProductBySubCatescrollListener() {
    allProductBySubCatescrollController.addListener(() async {
      if (allProductBySubCatescrollController.position.pixels ==
          allProductBySubCatescrollController.position.maxScrollExtent) {
        getAllConfirmedProductsBySubCategory(
            categoriesController.SelectedSousCategory.value, page.value);
      }
    });
  }
}
