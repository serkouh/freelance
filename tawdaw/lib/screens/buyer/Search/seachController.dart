import 'package:get/get_rx/get_rx.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:tawdaw/models/Products.dart';

class SearchController extends GetxController {
  var allConfirmedProducts = <Product>[].obs;

  void setAllConfirmedProducts(List<Product> products) {
    allConfirmedProducts.assignAll(products);
  }
}
