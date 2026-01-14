import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter/src/widgets/placeholder.dart';
import 'package:get/get.dart';
import 'package:keyboard_visibility/keyboard_visibility.dart';
import 'package:page_transition/page_transition.dart';
import 'package:tawdaw/screens/buyer/Products/view/products_screen.dart';

import '../../../../Constants/constants.dart';
import '../../../../Provider/dio_client.dart';
import '../../../../models/Products.dart';
import '../../../../services/auth_service.dart';

class SearchBarWidget extends StatefulWidget {
  const SearchBarWidget({Key? key}) : super(key: key);

  @override
  _SearchBarWidgetState createState() => _SearchBarWidgetState();
}

class _SearchBarWidgetState extends State<SearchBarWidget> {
  TextEditingController controllerSearch = TextEditingController();
  final DioClient? _httpClient = DioClient(Constants.baseUrl, Dio());
  List<Product> all_product = [];
  List<Product> filtred = [];
  late OverlayEntry _overlayEntry;
  bool _isKeyboardVisible = false;

  void getAllConfirmedProducts(int pageNum) async {
    try {
      String? token = Get.find<AuthService>().user.value.token;

      var response = await _httpClient!.get(
        Constants.baseUrlFinal + Constants.getAllConfirmedProducts,
        options: Options(headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        }),
        queryParameters: {
          "page": pageNum,
        },
      ).timeout(Duration(seconds: 60));

      if (response.statusCode == 402) {
        getAllConfirmedProducts(pageNum);
      }
      if (response.statusCode == 200) {
        var map = response.data;
        if (map["code"] == 200) {
          List<Product> allConfirmedProducts = [];

          map["data"]["data"].forEach((element) {
            allConfirmedProducts.add(Product.fromJson(element));
          });
          setState(() {
            all_product = allConfirmedProducts;
            filtred = allConfirmedProducts;
          });
        } else {
          Get.snackbar('Error', map["message"].toString());
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch products');
    }
  }

  bool _isOverlayVisible = false;

  void _showOverlay() {
    _removeOverlay();

    Overlay.of(context)?.insert(_overlayEntry);
    setState(() {
      _isOverlayVisible = true;
    });
  }

  void _removeOverlay() {
    if (_isOverlayVisible && _overlayEntry != null) {
      _overlayEntry.remove();
      setState(() {
        _isOverlayVisible = false;
      });
    }
  }

  late FocusNode _searchFocusNode;

  @override
  void initState() {
    super.initState();
    _searchFocusNode = FocusNode();
    KeyboardVisibilityNotification().addNewListener(
      onChange: (bool visible) {
        setState(() {
          _isKeyboardVisible = visible;
          if (!visible) {
            _removeOverlay();
          }
        });
      },
    );
    _searchFocusNode.addListener(() {
      if (!_searchFocusNode.hasFocus) {
        _removeOverlay();
      }
    });
    getAllConfirmedProducts(1);

    _overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: 60,
        left: 10,
        width: MediaQuery.of(context).size.width - 20,
        child: Material(
          color: Colors.transparent,
          child: Container(
            color: Colors.transparent,
            width: MediaQuery.of(context).size.width - 20,
            child: ListView.builder(
              shrinkWrap: true,
              itemExtent: null,
              itemCount: min(6, filtred.length),
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () {
                    controllerSearch.clear();
                    print("name: " + filtred[index].nameProduct.toString());
                    Navigator.push(
                      context,
                      PageTransition(
                        type: PageTransitionType.bottomToTop,
                        duration: const Duration(milliseconds: 600),
                        child: ProductScreen(
                          product: filtred[index],
                        ),
                      ),
                    );
                  },
                  child: Card(
                    margin: EdgeInsets.all(0),
                    elevation: 2.0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundImage: NetworkImage(
                          filtred[index].media != null
                              ? filtred[index].media![0].originalUrl!
                              : "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTVe1vIqxeOWyIxvMZ9Ndcj2-wstLthoqtQCw&usqp=CAU",
                        ),
                      ),
                      title: Text(
                        filtred[index].nameProduct.toString(),
                        style: TextStyle(color: Colors.black),
                      ),
                      subtitle: Text(
                        // Assuming your Product model has a property for price
                        'Prix: ${filtred[index].productsWithPrice!.reelPrice.toString()} Dh',
                        style: TextStyle(color: Colors.black),
                      ),
                      // Add more details as needed
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Column(
          children: [
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 10),
              alignment: Alignment.center,
              height: 50,
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: const BorderRadius.all(Radius.circular(50)),
              ),
              child: TextFormField(
                controller: controllerSearch,
                onChanged: ((value) {
                  // Filter products based on the search query
                  setState(() {
                    filtred = all_product
                        .where((product) => product.nameProduct
                            .toString()
                            .toLowerCase()
                            .contains(value.toLowerCase()))
                        .toList();
                  });
                  if (value.isNotEmpty) {
                    _showOverlay();
                  } else {
                    _removeOverlay();
                  }
                }),
                style: TextStyle(
                  fontFamily: "Poppins",
                  fontWeight: FontWeight.w400,
                  color: Theme.of(context).iconTheme.color,
                  fontSize: 12,
                ),
                focusNode: _searchFocusNode, // Use the focus node here

                decoration: InputDecoration(
                  prefixIcon: Icon(
                    Icons.search, // Replace with the loop icon you want to use
                    color: Theme.of(context).iconTheme.color,
                  ),
                  border: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: Theme.of(context).textTheme.headline1!.color!,
                    ),
                  ),
                  hintText: "What are you looking for ?".tr,
                  hintStyle: TextStyle(
                    fontFamily: "Poppins",
                    fontWeight: FontWeight.w400,
                    color: const Color.fromARGB(255, 155, 155, 154),
                    fontSize: 12,
                  ),
                  enabledBorder:
                      const OutlineInputBorder(borderSide: BorderSide.none),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: const BorderRadius.all(Radius.circular(50.0)),
                    borderSide: BorderSide(
                      color: Theme.of(context).textTheme.headline1!.color!,
                    ),
                  ),
                ),
              ),
            ),
            // Your existing content
          ],
        ),
      ],
    );
  }

  @override
  void dispose() {
    _searchFocusNode.dispose();
    _removeOverlay();
    super.dispose();
  }
}
