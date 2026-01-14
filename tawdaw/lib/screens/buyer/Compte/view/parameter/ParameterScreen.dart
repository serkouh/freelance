import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter/src/widgets/placeholder.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:page_transition/page_transition.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:settings_ui/settings_ui.dart';

import '../../../../../routes/app_routes.dart';
import '../../../../../utils/colors.dart';
import '../../../../../utils/styles.dart';
import '../../../../../utils/utils.dart';
import '../../../../auth/controller/auth_controller.dart';
import '../../../Favorite/Favorite.dart';
import '../../../Messages/view/messages_screen.dart';
import '../../../Products/controller/Product_controller.dart';
import '../../../cart/view/cart_Screen.dart';
import '../../controller/command_controller.dart';
import '../Command/widget/commandsList.dart';

class ParameterScreen extends GetView<CommandController> {
  final ProductsController productsController = Get.find();

  ParameterScreen({
    key,
  });

  var authController = Get.put(AuthController());
  @override
  Widget build(BuildContext context) {
    var positive = ThemeService().isSavedDarkMode().obs;

    return SettingsList(
      lightTheme: SettingsThemeData(
        settingsListBackground: Theme.of(context).backgroundColor,
      ),
      sections: [
        SettingsSection(
          tiles: <SettingsTile>[
            SettingsTile.navigation(
              onPressed: (context) {
                controller.getBuyerHistoryCommands();

                // Get.toNamed(Routes.COMMAND_HISTORY,) ;
                Navigator.push(
                    context,
                    PageTransition(
                        type: PageTransitionType.leftToRight,
                        duration: Duration(milliseconds: 1000),
                        child: CommandsListScreen(
                          cmdType: 2,
                          commandsList: controller.allBuyerCommandsHistory,
                        )));
              },
              leading: Icon(
                Icons.history,
                color: Theme.of(context).iconTheme.color,
              ),
              title: Text(
                'Order history'.tr,
                style: TextStyle(
                    fontFamily: "Poppins",
                    fontWeight: FontWeight.w500,
                    fontSize: 15.0,
                    color: Theme.of(context).iconTheme.color),
              ),
            ),
            // SettingsTile.navigation(
            //   onPressed: (context) {
            //     Get.toNamed(Routes.CHAT);
            //   },
            //   leading: Icon(
            //     Icons.mark_email_unread,
            //     color: Theme.of(context).iconTheme.color,
            //   ),
            //   title: Text(
            //     'Boîte de réception',
            //     style: TextStyle(
            //         fontFamily: "Poppins",
            //         fontWeight: FontWeight.w500,
            //         fontSize: 15.0,
            //         color: Theme.of(context).iconTheme.color),
            //   ),
            // ),
            SettingsTile.navigation(
              onPressed: (context) {
                productsController.page.value = 1;
                productsController
                    .getFavoriteProducts(productsController.page.value);
                Navigator.push(
                    context,
                    PageTransition(
                        type: PageTransitionType.leftToRight,
                        duration: Duration(milliseconds: 1000),
                        child: FavouriteProductsScreen()));
              },
              leading: Icon(
                CupertinoIcons.heart_fill,
                color: Theme.of(context).iconTheme.color,
              ),
              title: Text(
                'Favorite products'.tr,
                style: TextStyle(
                    fontFamily: "Poppins",
                    fontWeight: FontWeight.w500,
                    fontSize: 15.0,
                    color: Theme.of(context).iconTheme.color),
              ),
            ),
            // SettingsTile.navigation(
            //   leading: Icon(
            //     Icons.question_answer_outlined,
            //     color: Theme.of(context).iconTheme.color,
            //   ),
            //   title: Text(
            //     'Questions fréquemment posées',
            //     style: TextStyle(
            //         fontFamily: "Poppins",
            //         fontWeight: FontWeight.w500,
            //         fontSize: 15.0,
            //         color: Theme.of(context).iconTheme.color),
            //   ),
            // ),
            SettingsTile.navigation(
              leading: Icon(
                Icons.star_rate,
                color: Theme.of(context).iconTheme.color,
              ),
              title: Text(
                'Rate our app'.tr,
                style: TextStyle(
                    fontFamily: "Poppins",
                    fontWeight: FontWeight.w500,
                    fontSize: 15.0,
                    color: Theme.of(context).iconTheme.color),
              ),
            ),
            // SettingsTile.navigation(
            //   leading: Icon(
            //     Icons.security,
            //     color: Theme.of(context).iconTheme.color,
            //   ),
            //   title: Text(
            //     'politique de confidentialité',
            //     style: TextStyle(
            //         fontFamily: "Poppins",
            //         fontWeight: FontWeight.w500,
            //         fontSize: 15.0,
            //         color: Theme.of(context).iconTheme.color),
            //   ),
            // ),

            SettingsTile.navigation(
              onPressed: (context) {
                authController.logout();
              },
              leading: Icon(
                Icons.logout,
                color: Theme.of(context).iconTheme.color,
              ),
              title: Text(
                'Sign out'.tr,
                style: TextStyle(
                    fontFamily: "Poppins",
                    fontWeight: FontWeight.w500,
                    fontSize: 15.0,
                    color: Theme.of(context).iconTheme.color),
              ),
            ),

            // SettingsTile.navigation(
            //   trailing: Container(
            //     child: Obx(() {
            //       var positive = ThemeService().isSavedDarkMode().obs;

            //       return SizedBox(
            //         width: 50,
            //         height: 40,
            //         child: FittedBox(
            //           fit: BoxFit.fill,
            //           child: Switch(
            //               inactiveTrackColor:
            //                   ThemeService().darkTheme.primaryColor,
            //               activeTrackColor:
            //                   ThemeService().lightTheme.primaryColor,
            //               activeColor: Colors.white,
            //               value: positive.value,
            //               onChanged: (value) {
            //                 setState(() {
            //                   positive.value = value;
            //                 });
            //                 ThemeService().changeTheme();
            //               }),
            //         ),
            //       );
            //     }),
            //   ),
            //   title: Text(
            //     'Theme',
            //     style: TextStyle(
            //         fontFamily: "Poppins",
            //         fontWeight: FontWeight.w500,
            //         fontSize: 15.0,
            //         color: Theme.of(context).iconTheme.color),
            //   ),
            //   leading: Icon(
            //     CupertinoIcons.moon_stars,
            //     color: Theme.of(context).iconTheme.color,
            //     size: 30,
            //   ),
            // ),
          ],
        ),
      ],
    );
  }
}
