import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tawdaw/screens/buyer/Products/controller/Product_controller.dart';
import 'package:tawdaw/screens/buyer/Search/seachController.dart';

import '../../../Constants/constants.dart';
import '../../../Provider/dio_client.dart';
import '../../../models/Products.dart';
import '../../../services/auth_service.dart';
import '../../../utils/utils.dart';
import '../../../widgets/CachedNetworkImage.dart';
import '../../../widgets/app_bar.dart';
import '../../../widgets/spaces.dart';
import 'dart:convert';

import 'package:dio/dio.dart' as dioPack;
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:tawdaw/models/Products.dart';
import 'package:tawdaw/models/promotedProducts.dart' as promotedProducts;
import 'package:tawdaw/Provider/products_provider.dart';
import '../../../Provider/command_provider.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: MyAppBar(
          title: "Recherche",
          leading: false,
        ),
        body: GestureDetector(
            onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
            child: Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                  color: Theme.of(context).backgroundColor,
                  borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20))),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    SearchWidget(),
                    LatestResearsh(
                      type: "Dernières recherches",
                    ),
                    kSpaceVert20,
                    const SearchBuilder()
                    // SearchBuilder(
                    //   type: "unread",
                    // ),
                  ],
                ),
              ),
            )),
      ),
    );
  }
}

class SearchWidget extends GetWidget<SearchController> {
  SearchWidget({Key? key});
  final FocusNode _focusNode = FocusNode();

  final DioClient? _httpClient = DioClient(Constants.baseUrl, Dio());

  TextEditingController controllerSearch = TextEditingController();

  void getAllConfirmedProducts(int pageNum) async {
    print("3afak please");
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
          controller.setAllConfirmedProducts(allConfirmedProducts);
        } else {
          Get.snackbar('Error', map["message"].toString());
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch products');
    }
  }

  @override
  void initState() {
    getAllConfirmedProducts(1);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      height: 90,
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              alignment: Alignment.center,
              height: 50,
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: const BorderRadius.all(Radius.circular(50)),
              ),
              child: TextFormField(
                controller: controllerSearch,
                onChanged: ((value) {
                  getAllConfirmedProducts(1);
                }),
                style: TextStyle(
                  fontFamily: "Poppins",
                  fontWeight: FontWeight.w400,
                  color: Theme.of(context).iconTheme.color,
                  fontSize: 12,
                ),
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: Theme.of(context).textTheme.headline1!.color!,
                    ),
                  ),
                  hintText: "Qu'est-ce que tu cherches?",
                  hintStyle: TextStyle(
                    fontFamily: "Poppins",
                    fontWeight: FontWeight.w400,
                    color: const Color.fromARGB(255, 155, 155, 154),
                    fontSize: 12,
                  ),
                  enabledBorder: const OutlineInputBorder(
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: const BorderRadius.all(Radius.circular(50.0)),
                    borderSide: BorderSide(
                      color: Theme.of(context).textTheme.headline1!.color!,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class LatestResearsh extends StatelessWidget {
  LatestResearsh({key, this.type});

  String? type;
  @override
  Widget build(BuildContext context) {
    return Container(
        alignment: Alignment.centerLeft,
        width: MediaQuery.of(context).size.width,
        margin: const EdgeInsets.only(left: 20, right: 20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              alignment: Alignment.topLeft,
              child: Text(
                "$type",
                textAlign: TextAlign.left,
                style: TextStyle(
                  fontFamily: "Poppins",
                  fontWeight: FontWeight.w500,
                  fontSize: 15.0,
                  color: Theme.of(context).textTheme.headline1!.color,
                  //  fontSize: 15,
                ),
              ),
            ),
            Container(
              alignment: Alignment.topLeft,
              child: Text(
                "tout effacer",
                textAlign: TextAlign.left,
                style: TextStyle(
                  fontFamily: "Poppins",
                  fontWeight: FontWeight.w500,
                  fontSize: 12.0,
                  color: Theme.of(context).textTheme.headline1!.color,
                  //  fontSize: 15,
                ),
              ),
            ),
          ],
        ));
  }
}

class SearchBuilder extends StatefulWidget {
  const SearchBuilder({
    key,
  });

  @override
  State<SearchBuilder> createState() => _SearchBuilderState();
}

class _SearchBuilderState extends State<SearchBuilder> {
  @override
  Widget build(BuildContext context) {
    List<dynamic> searchQuery = [
      {
        "name": "Omar Belaid",
        "image":
            "https://images.pexels.com/photos/220453/pexels-photo-220453.jpeg?auto=compress&cs=tinysrgb&dpr=1&w=500",
      },
      {
        "name": "Pagie Portal",
        "image":
            "https://t4.ftcdn.net/jpg/03/64/21/11/360_F_364211147_1qgLVxv1Tcq0Ohz3FawUfrtONzz8nq3e.jpg",
      },
      {
        "name": "Badr Harri",
        "image":
            "https://pbs.twimg.com/profile_images/1485050791488483328/UNJ05AV8_400x400.jpg",
      },
      {
        "name": "Hamza riffi",
        "image":
            "https://media.istockphoto.com/id/1406197730/photo/portrait-of-a-young-handsome-indian-man.jpg?b=1&s=170667a&w=0&k=20&c=KtmKHyOE6MJV0w2DiGX8P4399KHNbZ3p8lCjTEabGcY=",
      },
    ];
    return ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        itemCount: 4,
        itemBuilder: (context, index) {
          return InkWell(
            onTap: () {},
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 10),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Container(
                          decoration: const BoxDecoration(

                              //  color: Color.fromARGB(255, 217, 230, 250),

                              ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Expanded(
                                      flex: 1,
                                      child: Container(
                                        alignment: Alignment.topCenter,
                                        child: CachedNetImage(
                                          url: "${searchQuery[index]["image"]}",
                                          height: 40,
                                          width: 40,
                                          borderRadius:
                                              BorderRadius.circular(50),
                                          fit: BoxFit.cover,
                                        ),
                                      )),
                                  kSpaceHor20,
                                  Expanded(
                                    flex: 8,
                                    child: Text(
                                      '${searchQuery[index]["name"]}',
                                      style: TextStyle(
                                        fontFamily: "Poppins",
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13.0,
                                        color:
                                            Theme.of(context).iconTheme.color,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              kSpaceVert10,
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  kSpaceVert10,
                ],
              ),
            ),
          );
        });
  }
}
