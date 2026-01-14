// ignore_for_file: unused_import

import 'dart:math';

import 'package:followup/app/modules/Languages/view/language_screen.dart';
import 'package:followup/app/modules/home/controllers/home_controller.dart';
import 'package:followup/app/modules/home/views/home_view.dart';
import 'package:followup/app/modules/home/views/scaningPage.dart';
import 'package:followup/app/modules/operation/views/operation_view.dart';
import 'package:followup/app/modules/operation/views/stockInfoPage.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:followup/app/modules/profile/EditProfileScreen.dart';

import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';

import '../../Values/AppTheme.dart';
import '../../utils/assets.dart';
import '../../utils/colors.dart';
import '../../utils/textEditing.dart';
import '../../utils/utils.dart';

import '../../widgets/reusableButton.dart';

class HomeActivity extends GetView<HomeController> {
  int _currentIndex = 0;

  List<Widget> _screens = [];

  HomeActivity({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    PersistentTabController _controller;

    _controller = PersistentTabController(initialIndex: 0);
    _controller.addListener(() {
      controller.toggleIsScanPageActive(_controller.index == 2);
    });
    _screens = [
      HomeView(),
      StockInfoListScreen(),
      ScanningPageView(),
      StockTrackingScreen(),
      EditProfileScreen(),
    ];
    return PersistentTabView(
      context,
      controller: _controller,
      screens: _screens,
      items: _navBarsItems(_controller, homeController: controller),

      confineInSafeArea: true,
      backgroundColor: Theme.of(context).cardColor,
      // backgroundColor: Color.fromARGB(255, 233, 229, 229),
      handleAndroidBackButtonPress: true,
      resizeToAvoidBottomInset: true, stateManagement: true,
      hideNavigationBarWhenKeyboardShows: true, // Recommended to set 'resizeToAvoidBottomInset' as true while using this argument. Default is true.
      decoration: NavBarDecoration(
        borderRadius: BorderRadius.circular(10.0),
        colorBehindNavBar: Colors.white,
      ),
      popAllScreensOnTapOfSelectedTab: true,
      popActionScreens: PopActionScreensType.all,
      itemAnimationProperties: const ItemAnimationProperties(
        // Navigation Bar's items animation properties.
        duration: Duration(milliseconds: 200),
        curve: Curves.ease,
      ),
      screenTransitionAnimation: const ScreenTransitionAnimation(
        // Screen transition animation on change of selected tab.
        animateTabTransition: true,
        curve: Curves.ease,
        duration: Duration(milliseconds: 200),
      ),
      navBarStyle: NavBarStyle.style15, // Choose the nav bar style with this property.
    );
  }

  List<PersistentBottomNavBarItem> _navBarsItems(PersistentTabController controller, {required HomeController homeController}) {
    return [
      PersistentBottomNavBarItem(
        // onPressed: (p) {
        //   Get.log("Before => ${controller.index}");
        //   controller.jumpToTab(0);
        //   Get.log("after => ${controller.index}");
        //   homeController.toggleIsScanPageActive(false);
        // },
        icon: Image.asset(
          KHome,
          color: const Color.fromARGB(255, 21, 42, 174),
          width: 25,
        ),
        inactiveIcon: Image.asset(
          KHome,
          color: CupertinoColors.systemGrey,
          width: 25,
        ),
      ),
      PersistentBottomNavBarItem(
        // onPressed: (p) {
        //   controller.jumpToTab(1);
        //   homeController.toggleIsScanPageActive(false);
        // },
        icon: Icon(Icons.stacked_bar_chart),
        // inactiveIcon: Image.asset(
        //   Kcategories,
        //   color: CupertinoColors.systemGrey,
        activeColorPrimary: Color(0xFF152AAE),
        inactiveColorPrimary: CupertinoColors.systemGrey,
        //   width: 25,
        // ),
      ),
      PersistentBottomNavBarItem(
        // onPressed: (contexts) {
        //  Utils.showModalBottomSheetWidget(context,  CartScreen());
        //  },

        // onPressed: (p) {
        //   cartController.page.value = 1;
        //   cartController.getCartProducts(cartController.page.value);
        // },
        icon: Container(
          height: 50,
          alignment: Alignment.center,
          child: Obx(
            () {
              return homeController.isScanPageActive.value
                  ? GestureDetector(
                      onTap: () {
                        homeController.cameraController?.toggleTorch();
                      },
                      child: ValueListenableBuilder(
                        valueListenable: homeController.cameraController!.torchState,
                        builder: (context, state, child) {
                          switch (state as TorchState) {
                            case TorchState.off:
                              return const Icon(Icons.flash_off, color: Colors.white);
                            case TorchState.on:
                              return const Icon(Icons.flash_on, color: Colors.yellow);
                          }
                        },
                      ),
                    )
                  : const Icon(
                      Icons.qr_code_scanner_outlined,
                      color: Colors.white,
                    );
            },
          ),
        ),
        activeColorPrimary: const Color.fromARGB(255, 21, 42, 174),
        inactiveColorPrimary: CupertinoColors.systemGrey,
      ),
      PersistentBottomNavBarItem(
        // onPressed: (p) {
        //   controller.jumpToTab(3);
        //   homeController.toggleIsScanPageActive(false);
        // },
        icon: Image.asset(
          singleColis,
          color: const Color.fromARGB(255, 21, 42, 174),
          width: 25,
        ),
        inactiveIcon: Image.asset(
          singleColis,
          color: CupertinoColors.systemGrey,
          width: 25,
        ),
      ),
      PersistentBottomNavBarItem(
        // onPressed: (p) {
        //   controller.jumpToTab(4);
        //   homeController.toggleIsScanPageActive(false);
        // },
        icon: Image.asset(
          KUserPath,
          color: const Color.fromARGB(255, 21, 42, 174),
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
