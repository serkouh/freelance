import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import 'package:tawdaw/screens/auth/widgets/custom_auth_input.dart';
import 'package:tawdaw/widgets/model_bottom_sheet.dart';
import 'package:tawdaw/widgets/spaces.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';

import '../../utils/assets.dart';
import '../../utils/colors.dart';
import '../../utils/textEditing.dart';
import '../../utils/utils.dart';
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

class SplashScreen extends StatelessWidget {
  const SplashScreen({key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset("assets/images/logo.jpg", width: 250),
          kSpaceVert20,
          Center(
              child: CircularProgressIndicator(
                  color: Colors.white, strokeWidth: 2))
        ],
      ),
    );
  }
}
