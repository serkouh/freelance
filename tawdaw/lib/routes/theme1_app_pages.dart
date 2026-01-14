/*
 * File name: theme1_app_pages.dart
 * Last modified: 2022.10.16 at 12:23:15
 * Author: SmarterVision - https://codecanyon.net/user/smartervision
 * Copyright (c) 2022
 */

import 'package:get/get.dart';
import 'package:tawdaw/screens/auth/view/register/register_card.dart';
import 'package:tawdaw/screens/buyer/Home/home_screen.dart';
import 'package:tawdaw/screens/buyer/Languages/view/language_screen.dart';
import 'package:tawdaw/screens/buyer/bottom_navigation_bar.dart';

import '../screens/auth/binding/auth_binding.dart';
import '../screens/auth/binding/language_binding.dart';
import '../screens/auth/view/LangueScreen.dart';
import '../screens/auth/view/login/login_card.dart';
import '../screens/auth/view/register/congrat_screen.dart';
import '../screens/buyer/Categories/binding/categories_binding.dart';
import '../screens/buyer/Categories/sous_category/sous_category.dart';
import '../screens/buyer/Categories/widget/all_categoryProducts.dart';
import '../screens/buyer/Categories/widget/category_products.dart';
import '../screens/buyer/Compte/binding/command_binding.dart';
import '../screens/buyer/Compte/binding/compt_binding.dart';
import '../screens/buyer/Compte/view/Command/CommandScreen.dart';
import '../screens/buyer/Compte/view/Command/OrderScreen.dart';
import '../screens/buyer/Compte/view/Command/widget/commandsList.dart';
import '../screens/buyer/Compte/view/CompteScreen.dart';
import '../screens/buyer/Compte/view/parameter/ParameterScreen.dart';
import '../screens/buyer/Compte/view/profile/EditProfileScreen.dart';
import '../screens/buyer/Favorite/Favorite.dart';
import '../screens/buyer/Home/binding/binding.dart';
import '../screens/buyer/Home/widgets/home_categories.dart';
import '../screens/buyer/Home/widgets/marks/brand_products.dart';
import '../screens/buyer/Messages/view/messages_screen.dart';
import '../screens/buyer/Messages/view/requests_screen.dart';
import '../screens/buyer/Products/binding/product_binding.dart';
import '../screens/buyer/Products/view/all_product.dart';
import '../screens/buyer/spalshScreen.dart';
import 'app_routes.dart';

class Theme1AppPages {
  static final INITIAL = Routes.SPLASH;

  static final routes = [
    GetPage(
        name: Routes.LANGUAGE,
        page: () => LangueScreen(),
        binding: LanguageBinding(),
        transition: Transition.downToUp,
        transitionDuration: const Duration(milliseconds: 600)),
    GetPage(
        name: Routes.LOGIN,
        page: () => LoginScreen(),
        transition: Transition.leftToRight,
        transitionDuration: const Duration(milliseconds: 600),
        binding: AuthBinding()),

    GetPage(
      name: Routes.SPLASH,
      page: () => SplashScreen(),
    ),
    GetPage(
        name: Routes.REGISTER,
        page: () => RegisterScreen(),
        transition: Transition.leftToRight,
        transitionDuration: const Duration(milliseconds: 600),
        binding: AuthBinding()),
    GetPage(
        name: Routes.CONGRATE,
        page: () => const CongratsScreen(),
        transition: Transition.leftToRight,
        transitionDuration: const Duration(milliseconds: 600)
        // binding: AuthBinding()
        ),
    GetPage(
        name: Routes.HOME,
        page: () => CustomBottomNavigationBar(),
        transition: Transition.fadeIn,
        transitionDuration: const Duration(milliseconds: 600),
        binding: HomeBinding()),
    GetPage(
        name: Routes.E_PROFILE,
        page: () => EditProfileScreen(),
        binding: ComptBinding()),
    GetPage(
      name: Routes.FAVOURITE_PRODUCTS,
      page: () => FavouriteProductsScreen(),
      // binding: AuthBinding()
    ),
    GetPage(
        name: Routes.ORDER_SCREEN,
        page: () => OrderScreen(),
        binding: CommandBinding()),
    GetPage(
        name: Routes.COMMAND_HISTORY,
        page: () => CommandsListScreen(),
        binding: ComptBinding()),
    GetPage(
        name: Routes.COMMAND_SCREEN,
        page: () => CommandScreen(),
        binding: ComptBinding()),
    GetPage(
      name: Routes.CHAT,
      page: () => const MessagesScreen(),
      // binding: AuthBinding()
    ),
    GetPage(
        name: Routes.SOUS_CATEGORY,
        page: () => SousCategoriesScreen(),
        binding: CategoryBinding()),
    GetPage(
      name: Routes.REQUEST_CHAT,
      page: () => RequestsScreen(),
      // binding: AuthBinding()
    ),
    GetPage(
      name: Routes.ALL_PRODUCTS,
      page: () => AllProducts(),
      binding: ProductBinding(),
      transition: Transition.downToUp,
    ),
    GetPage(
        name: Routes.ALL_CATEGORYPRODUCTS,
        page: () => AllCategoryProducts(),
        binding: ProductBinding()),
    GetPage(
        name: Routes.BrandProducts,
        page: () => BrandProducts(),
        binding: HomeBinding()),

    GetPage(
        name: Routes.CATEGORY_PRODUCTS,
        page: () => CategoryProducts(),
        binding: CategoryBinding()),
    GetPage(
        name: Routes.COMPTE,
        page: () => CompteScreen(),
        binding: ComptBinding()),
    GetPage(
        name: Routes.PARAMETRE,
        page: () => ParameterScreen(),
        binding: ComptBinding()),
    GetPage(
        name: Routes.HOME_SCREEN,
        page: () => HomeScreen(),
        binding: HomeBinding()),

//     GetPage(
//         name: Routes.PHONE_VERIFICATION,
//         page: () => PhoneVerificationView(),
//         binding: AuthBinding()),
//     GetPage(
//         name: Routes.E_SERVICE,
//         page: () => EServiceView(),
//         binding: EServicesBinding(),
//         transition: Transition.downToUp,
//         middlewares: [AuthMiddleware()]),
//     GetPage(
//         name: Routes.E_SERVICE_FORM,
//         page: () => EServiceFormView(),
//         binding: EServicesBinding(),
//         middlewares: [AuthMiddleware()]),
//     GetPage(
//         name: Routes.OPTIONS_FORM,
//         page: () => OptionsFormView(),
//         binding: EServicesBinding(),
//         middlewares: [AuthMiddleware()]),
//     GetPage(
//         name: Routes.E_SERVICES,
//         page: () => EServicesView(),
//         binding: EServicesBinding(),
//         middlewares: [AuthMiddleware()]),
//     GetPage(
//         name: Routes.SEARCH,
//         page: () => SearchView(),
//         binding: RootBinding(),
//         transition: Transition.downToUp),
//     GetPage(
//         name: Routes.NOTIFICATIONS,
//         page: () => NotificationsView(),
//         binding: NotificationsBinding()),
//     GetPage(
//         name: Routes.PRIVACY,
//         page: () => PrivacyView(),
//         binding: HelpPrivacyBinding()),
//     GetPage(
//         name: Routes.HELP,
//         page: () => HelpView(),
//         binding: HelpPrivacyBinding()),
//     GetPage(
//         name: Routes.CUSTOM_PAGES,
//         page: () => CustomPagesView(),
//         binding: CustomPagesBinding()),
//     GetPage(
//         name: Routes.REVIEW,
//         page: () => ReviewView(),
//         binding: RootBinding(),
//         middlewares: [AuthMiddleware(), SalonOwnerMiddleware()]),
//     GetPage(
//         name: Routes.BOOKING,
//         page: () => BookingView(),
//         binding: RootBinding(),
//         middlewares: [AuthMiddleware(), SalonOwnerMiddleware()]),
//     GetPage(
//         name: Routes.GALLERY,
//         page: () => GalleryView(),
//         binding: GalleryBinding(),
//         transition: Transition.fadeIn),
//     // Salons
//     GetPage(
//         name: Routes.SALON,
//         page: () => SalonView(),
//         binding: SalonBinding(),
//         middlewares: [AuthMiddleware()]),
//     GetPage(
//         name: Routes.SALON_E_SERVICES,
//         page: () => SalonEServicesView(),
//         binding: SalonBinding(),
//         middlewares: [AuthMiddleware()]),
//     GetPage(
//         name: Routes.SALONS,
//         page: () => SalonsView(),
//         binding: SalonsBinding(),
//         middlewares: [AuthMiddleware()]),
//     GetPage(
//         name: Routes.SALON_FORM,
//         page: () => SalonFormView(),
//         binding: SalonBinding(),
//         middlewares: [AuthMiddleware()]),
//     GetPage(
//         name: Routes.SALON_ADDRESSES_FORM,
//         page: () => SalonAddressesFormView(),
//         binding: SalonBinding(),
//         middlewares: [AuthMiddleware()]),
//     GetPage(
//         name: Routes.SALON_ADDRESS_PICKER,
//         page: () => AddressPickerView(),
//         binding: SalonBinding(),
//         middlewares: [AuthMiddleware()]),
//     GetPage(
//         name: Routes.SALON_AVAILABILITY_FORM,
//         page: () => SalonAvailabilityFormView(),
//         binding: SalonBinding(),
//         middlewares: [AuthMiddleware()]),
// /*    GetPage(name: Routes.AWARD_FORM, page: () => AwardFormView(), binding: SalonBinding(),middlewares: [AuthMiddleware()]),
//     GetPage(name: Routes.EXPERIENCE_FORM, page: () => ExperienceFormView(), binding: SalonBinding(),middlewares: [AuthMiddleware()]),

//     */
//     // Subscription Module
//     GetPage(
//         name: Routes.PACKAGES,
//         page: () => PackagesView(),
//         binding: SubscriptionBinding()),
//     GetPage(
//         name: Routes.SUBSCRIPTIONS,
//         page: () => SubscriptionsView(),
//         binding: SubscriptionBinding()),
//     GetPage(
//         name: Routes.CHECKOUT,
//         page: () => CheckoutView(),
//         binding: CheckoutBinding()),
//     GetPage(
//         name: Routes.CONFIRMATION,
//         page: () => ConfirmationView(),
//         binding: CheckoutBinding()),
//     GetPage(
//         name: Routes.PAYPAL,
//         page: () => PayPalViewWidget(),
//         binding: CheckoutBinding()),
//     GetPage(
//         name: Routes.RAZORPAY,
//         page: () => RazorPayViewWidget(),
//         binding: CheckoutBinding()),
//     GetPage(
//         name: Routes.STRIPE,
//         page: () => StripeViewWidget(),
//         binding: CheckoutBinding()),
//     GetPage(
//         name: Routes.STRIPE_FPX,
//         page: () => StripeFPXViewWidget(),
//         binding: CheckoutBinding()),
//     GetPage(
//         name: Routes.PAYSTACK,
//         page: () => PayStackViewWidget(),
//         binding: CheckoutBinding()),
//     GetPage(
//         name: Routes.PAYMONGO,
//         page: () => PayMongoViewWidget(),
//         binding: CheckoutBinding()),
//     GetPage(
//         name: Routes.FLUTTERWAVE,
//         page: () => FlutterWaveViewWidget(),
//         binding: CheckoutBinding()),
//     GetPage(
//         name: Routes.CASH,
//         page: () => CashViewWidget(),
//         binding: CheckoutBinding()),
//     GetPage(
//         name: Routes.WALLET,
//         page: () => WalletViewWidget(),
//         binding: CheckoutBinding()),
//     GetPage(
//         name: Routes.WALLETS,
//         page: () => WalletsView(),
//         binding: WalletsBinding()),
//     GetPage(
//         name: Routes.WALLET_FORM,
//         page: () => WalletFormView(),
//         binding: WalletsBinding()),
  ];
}
