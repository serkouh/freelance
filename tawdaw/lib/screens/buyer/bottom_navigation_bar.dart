// ignore_for_file: unused_import

import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:tawdaw/screens/auth/widgets/custom_auth_input.dart';
import 'package:tawdaw/widgets/model_bottom_sheet.dart';
import 'package:tawdaw/widgets/spaces.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';

import '../../Routes/app_routes.dart';
import '../../Values/AppTheme.dart';
import '../../services/auth_service.dart';
import '../../utils/assets.dart';
import '../../utils/colors.dart';
import '../../utils/textEditing.dart';
import '../../utils/utils.dart';
import 'Home/controller/home_controller.dart';
import 'Languages/controller/languages_controller.dart';
import 'cart/controller/cart_controller.dart';
import 'cart/view/cart_Screen.dart';
import 'cart/widgets/quantityCart.dart';
import '../../widgets/reusableButton.dart';
import 'Categories/view/categories_screen.dart';
import 'Compte/view/CompteScreen.dart';
import 'Home/home_screen.dart';
import 'Languages/view/language_screen.dart';
import 'Messages/view/messages_screen.dart';
import 'Search/search_screen.dart';
import 'Compte/view/profile/profile_screen.dart';
import 'package:badges/badges.dart' as badges;

class CustomBottomNavigationBar extends GetView<HomeController> {
  var cartController = Get.put(CartController());

  int _currentIndex = 0;

  List<Widget> _screens = [];

  @override
  Widget build(BuildContext context) {
    PersistentTabController _controller;
    final LanguageController languageController = Get.put(LanguageController());

    _controller = PersistentTabController(initialIndex: 0);
    _screens = [
      HomeScreen(),
      CategoriesScreen(),
      CartScreen(),
      LanguagesScreen(),
      CompteScreen()

      // DocumentType(),
      // Overview.id,
      // NotificationsScreen.id,
      // ChatsScreen.id,
      // ProfileScreen(

      // )
    ];

    return PersistentTabView(
      context,
      controller: _controller,
      screens: _screens,
      items: _navBarsItems(_controller),
      confineInSafeArea: true,
      backgroundColor: Theme.of(context).cardColor,
      handleAndroidBackButtonPress: true,
      resizeToAvoidBottomInset: true,
      stateManagement: true,
      hideNavigationBarWhenKeyboardShows: true,
      decoration: NavBarDecoration(
        borderRadius: BorderRadius.circular(10.0),
        colorBehindNavBar: Colors.white,
      ),
      popAllScreensOnTapOfSelectedTab: true,
      popActionScreens: PopActionScreensType.all,
      itemAnimationProperties: const ItemAnimationProperties(
        duration: Duration(milliseconds: 200),
        curve: Curves.ease,
      ),
      screenTransitionAnimation: const ScreenTransitionAnimation(
        animateTabTransition: true,
        curve: Curves.ease,
        duration: Duration(milliseconds: 200),
      ),
      navBarStyle: NavBarStyle.style15,
    );
  }
  //"hna"

  List<PersistentBottomNavBarItem> _navBarsItems(
      PersistentTabController controller) {
    return [
      PersistentBottomNavBarItem(
        icon: Image.asset(
          KHome,
          color: Theme.of(Get.context!).focusColor,
          width: 25,
        ),
        inactiveIcon: Image.asset(
          KHome,
          color: CupertinoColors.systemGrey,
          width: 25,
        ),
      ),
      PersistentBottomNavBarItem(
        icon: Image.asset(
          Kcategories,
          color: Theme.of(Get.context!).focusColor,
          width: 25,
        ),
        inactiveIcon: Image.asset(
          Kcategories,
          color: CupertinoColors.systemGrey,
          width: 25,
        ),
      ),
      if (Get.find<AuthService>().user.value.token.toString() == "null")
        PersistentBottomNavBarItem(
          onPressed: (BuildContext? context) {
            showDialog(
              context: context ?? Get.context!,
              builder: (BuildContext context) {
                return AlertDialog(
                  title: Text(
                    'Vous n\'êtes pas authentifié',
                    style: TextStyle(
                        color: Colors.black,
                        fontSize: 16), // Taille de police plus petite
                  ),
                  content: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () {
                          Get.offNamed(Routes.LOGIN);
                        },
                        icon:
                            Icon(Icons.login), // Icône pour le bouton 'Connect'
                        label: Text('Login'.tr), // Texte du bouton 'Connect'
                        style: ElevatedButton.styleFrom(
                          primary:
                              Colors.blue[900], // Couleur de fond du bouton
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(10), // Bord arrondi
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 20,
                      ),
                      ElevatedButton.icon(
                        onPressed: () {
                          Get.offNamed(Routes.REGISTER);
                        },
                        icon: Icon(Icons
                            .person_add), // Icône pour le bouton 'Create an Account'
                        label: Text('Register'
                            .tr), // Texte du bouton 'Create an Account'
                        style: ElevatedButton.styleFrom(
                          primary:
                              Colors.green[900], // Couleur de fond du bouton
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(10), // Bord arrondi
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
          icon: Container(
            height: 50,
            child: Obx(() {
              var cartProduct = cartController.cartProducts.value;
              return badges.Badge(
                badgeContent: Text(
                  cartProduct.length.toString(),
                  style: TextStyle(
                      fontSize: 15,
                      color: Colors.white,
                      fontFamily: AppTheme.fontPoppinsMedium),
                ),
                child: Container(
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.shopping_cart,
                    color: Colors.white,
                  ),
                ),
              );
            }),
          ),
          activeColorPrimary: Color.fromARGB(255, 247, 121, 18),
          inactiveColorPrimary: CupertinoColors.systemGrey,
        ),
      if (Get.find<AuthService>().user.value.token.toString() != "null")
        PersistentBottomNavBarItem(
          icon: Container(
            height: 50,
            child: Obx(() {
              var cartProduct = cartController.cartProducts.value;
              return badges.Badge(
                badgeContent: Text(
                  cartProduct.length.toString(),
                  style: TextStyle(
                      fontSize: 15,
                      color: Colors.white,
                      fontFamily: AppTheme.fontPoppinsMedium),
                ),
                child: Container(
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.shopping_cart,
                    color: Colors.white,
                  ),
                ),
              );
            }),
          ),
          activeColorPrimary: Color.fromARGB(255, 247, 121, 18),
          inactiveColorPrimary: CupertinoColors.systemGrey,
        ),
      PersistentBottomNavBarItem(
        icon: Image.asset(
          "Phone".tr == "الهاتف" ? arabLogo : frenchLogo,
          //  color: Theme.of(Get.context!).focusColor,
          width: 25,
        ),
        inactiveIcon: Image.asset(
          "Phone".tr == "الهاتف" ? arabLogo : frenchLogo,
          //  color: CupertinoColors.systemGrey,
          width: 25,
        ),
      ),
      if (Get.find<AuthService>().user.value.token.toString() == "null")
        PersistentBottomNavBarItem(
          onPressed: (context) {
            showDialog(
              context: context ?? Get.context!,
              builder: (BuildContext context) {
                return AlertDialog(
                  title: Text(
                    'Vous n\'êtes pas authentifié',
                    style: TextStyle(
                        color: Colors.black,
                        fontSize: 16), // Taille de police plus petite
                  ),
                  content: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () {
                          Get.offNamed(Routes.LOGIN);
                        },
                        icon:
                            Icon(Icons.login), // Icône pour le bouton 'Connect'
                        label: Text('Login'.tr), // Texte du bouton 'Connect'
                        style: ElevatedButton.styleFrom(
                          primary:
                              Colors.blue[900], // Couleur de fond du bouton
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(10), // Bord arrondi
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 20,
                      ),
                      ElevatedButton.icon(
                        onPressed: () {
                          Get.offNamed(Routes.REGISTER);
                        },
                        icon: Icon(Icons
                            .person_add), // Icône pour le bouton 'Create an Account'
                        label: Text('Register'
                            .tr), // Texte du bouton 'Create an Account'
                        style: ElevatedButton.styleFrom(
                          primary:
                              Colors.green[900], // Couleur de fond du bouton
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(10), // Bord arrondi
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
          icon: Image.asset(
            KUserPath,
            color: Theme.of(Get.context!).focusColor,
            width: 25,
          ),
          inactiveIcon: Image.asset(
            KUserPath,
            color: CupertinoColors.systemGrey,
            width: 25,
          ),
        ),
      if (Get.find<AuthService>().user.value.token.toString() != "null")
        PersistentBottomNavBarItem(
          icon: Image.asset(
            KUserPath,
            color: Theme.of(Get.context!).focusColor,
            width: 25,
          ),
          inactiveIcon: Image.asset(
            KUserPath,
            color: CupertinoColors.systemGrey,
            width: 25,
          ),
        ),
    ];
  }
}
