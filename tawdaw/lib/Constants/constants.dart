class Constants {
  //PROD
  //V1
  //static String baseUrlFinal = '15.237.100.230' V1;
  //V2
  //static String baseUrlFinal = '13.38.110.217';
  //V3
  static String baseUrlFinal = 'https://app.tawdaw.com';
  //DEV
  //static String baseUrlFinal = '15.236.19.160';
  //
  static String planId = "prod_LqVD3I7envnk6U";
  static String baseUrl = '61810fab8bfae60017adfde2.mockapi.io';
  static String baseUrlCar = '618bde50ded7fb0017bb928e.mockapi.io';
  //static String baseUrlFinal = '15.237.100.230';

  static String api = "/api";

  static String inscripBuyer = api + "/inscripBuyer";
  static String getCategoryWithSubCat = api + "/getCategoryWithSubCat";
  static String categories = api + '/Categories';
  static String categories2 = api + '/categories';
  static String getSubCategory = api + '/getSubCategory';
  static String allSubCategories = api + '/allSubCategories';
  static String getSubCategories = api + '/subCategories';
  static String subCategories = '/subCategories';

  //Products
  static String getAllConfirmedProducts = api + '/getAllConfirmedProducts';
  static String promotedProducts = api + '/promotedProducts';
  static String getAllConfirmedProductsByBrand =
      api + '/getAllConfirmedProductsByBrand';
  static String getPopularProducts = api + '/getPopularProducts';
  static String recentViewedProducts = api + '/getRecentViewedProducts';
  static String saveRecentViewedProducts = api + '/saveRecentViewedProducts';
  static String getAllConfirmedProductsBySubCategory =
      api + '/getAllConfirmedProductsBySubCategory';
  static String getFavoriteProducts = api + '/getFavoriteProducts';
  static String putFavoriteProducts = api + '/putFavorite';
  static String deleteFavoriteProducts = '/deleteFavoriteProduct';
  static String getAllConfirmedProductsByCategory =
      api + '/getAllConfirmedProductsByCategory';

  static String connectAccountInit =
      api + '/users/billing/connect-account/init';

  static String addAgency = api + '/agency-account/signup';
  static String zipCode = api + '/zipCode';
  //static String CGU = "https://stripe.com/connect-account/legal";
  // static String CGU = "https://api.rentex.fr/api/legal/privacy/";

  //DEV V2
  // static String baseUrlV2 = '618bde50ded7fb0017bb928e.mockapi.io';
  static String singleBrand = "/getConfimedBrandById";
  static String passCommand = api + "/passCommand";
  static String passDirectCommand = api + "/passDirectCommand";
  static String Command = api + "/getBuyerCommandsHistoryByCommandState";
  static String CommandState = api + "/getCommandDetailsById";
  static String delivery_mode_id = api + "/getDeliveryModes";
  static String payment_mode_id = api + "/getPaymentModes";
  static String addToCart = api + "/addToCart";
  static String changeQte = api + "/changeQte";
  static String CartProducts = api + "/CartProducts";
  static String deleteCartProducts = api + "/deleteProductFromCart";
  static String askForDevis = api + "/askForDevis";
  static String product = "/product";

  //user
  static String userInfo = api + "/me";
  static String logout = api + '/logout';
  static String login = api + '/login';

  //favorite Products
  static String addFavoriteProdcts = api + "/putFavorite";
  static String deleteFavoriteProduct = api + "/deleteFavoriteProduct";

  //Brands
  static String getConfirmedBrands = api + "/getConfirmedBrands";
  static String updateBrand = api + "/updateBrand";
  static String deleteBrand = api + "/deleteBrand";
  static String addBrandSeller = api + "/addBrandSeller";

  static String profile = "/profile";
  static String agency = "/agency";
  static String role = "/role";
  //Client
  static String customersList = api + "/customers";
  static String customers = "/customers";

  //profiles
  static String profiles = api + "/profiles";
  static String editProfile = api + "/updateProfile";
  //damages
  static String damages = api + "/damages";
  //maintenance
  static String maintenance = "/maintenance";
  static String maintenanceHistory = "/maintenance-history";
  static String damageReport = "/damage-report";
  //vehicles
  static String vehicles = "/vehicles";

  static List<String> carburant = [
    "Diesel",
    "Essence",
    "Electrique",
    "Hybride",
    "Autres"
  ];
  static List<String> transmission = ["Automatique", "Manuelle"];
  static List<String> tagsDisponibilite = [
    "Tous",
    "Disponible",
    "En location",
    "En maintenance",
    "Autre",
  ];

  static List<String> tagsPropreter = [
    "Tous",
    "Propre",
    "Non propre",
  ];

  /* static List<String> carburant = ["Diesel","Essence"];
  static List<String> transmission = ["automatic","manual"];*/
  static List<String> duree = ["Indeterminer", "Fixe"];

  //booking
  static String apiAgencies = api + "/agencies";
  static String bookings = "/bookings";
  static String confirm = "/confirm";
  static String close = "/close";
  static String price = "/price";

  //Plans
  static String apiPlans = api + "/plans";
  static String apiUserSubscribe = api + "/users/subscribe";
  static String additionalPayment = "/additional-payment";
  static String transactions = "/transactions";

  //stats
  static String apiStat = api + "/stat";

  //Keys
  static String stripeKey =
      "pk_test_51K586UGK448AdJhPt0MF6NiDGvz1gR9UAzyn54Xgu8E4VYMbDFRC9RHLaHwu92WpKHVT66sn6NNuk0LeLmWm7z7900L0r1hVVj";
  //DEV
  //static String stripeKey = "pk_live_51K586UGK448AdJhPOqI71yH8laPh678xE6lamlXZvw9BSxWQHab7TSwwY9kyFhzSgYQpU773Q1lCuZLYQ8jB2nTP00FGQkzp3F";
  static String mixpanelKey = "6cc6c209fc8cda18d9dfc6664b2c03ec";
  static String flurryAndroidKey = "WZDJGCBNB25B5QYQ38TJ";
  static String flurryIosKey = "PZ8J2B88MD4F4M5SVGFJ";
}
