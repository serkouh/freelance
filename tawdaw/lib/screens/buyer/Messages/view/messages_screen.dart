import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:tawdaw/screens/buyer/Messages/view/requests_screen.dart';
import 'package:tawdaw/widgets/tawdawappbar.dart';

import '../../../../routes/app_routes.dart';
import '../../../../widgets/CachedNetworkImage.dart';
import '../../../../widgets/app_bar.dart';
import '../../../../widgets/spaces.dart';
import 'message_detail.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: GestureDetector(
            onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
            child: Container(
              width: double.infinity,
              height: double.infinity,
              color: Theme.of(context).backgroundColor,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    kSpaceVert20,
                    Container(
                        margin: EdgeInsets.symmetric(vertical: 10),
                        child: TawDawAppBar(
                          leading: true,
                        )),
                    MessagesAndRequest(
                      type: "Demande (3)",
                    ),
                    kSpaceVert20,
                    MessagesBuilder(
                      type: "unread",
                    ),
                  ],
                ),
              ),
            )),
      ),
    );
  }
}

class MessagesAndRequest extends StatelessWidget {
  MessagesAndRequest({key, this.type});

  String? type;
  @override
  Widget build(BuildContext context) {
    return Container(
        alignment: Alignment.centerLeft,
        width: MediaQuery.of(context).size.width,
        margin: const EdgeInsets.only(top: 20, left: 20, right: 20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              alignment: Alignment.topLeft,
              child: Text(
                "Messages",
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
            InkWell(
              onTap: () {
                // Get.toNamed(Routes.REQUEST_CHAT);
              },
              child: Container(
                alignment: Alignment.topLeft,
                child: Text(
                  "$type",
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    fontFamily: "Poppins",
                    fontWeight: FontWeight.w500,
                    fontSize: 15.0,
                    color: Theme.of(context).focusColor,
                    //  fontSize: 15,
                  ),
                ),
              ),
            ),
          ],
        ));
  }
}

class MessagesBuilder extends StatefulWidget {
  MessagesBuilder({key, this.type});
  String? type;

  @override
  State<MessagesBuilder> createState() => _MessagesBuilderState();
}

class _MessagesBuilderState extends State<MessagesBuilder> {
  @override
  Widget build(BuildContext context) {
    List<dynamic> data = [
      {
        "company_name": "Omar Belaid",
        "company_image":
            "https://images.pexels.com/photos/220453/pexels-photo-220453.jpeg?auto=compress&cs=tinysrgb&dpr=1&w=500",
        "total_sales": "200",
        "public": "Fitness",
        "product": "200"
      },
      {
        "company_name": "Pagie portal",
        "company_image":
            "https://t4.ftcdn.net/jpg/03/64/21/11/360_F_364211147_1qgLVxv1Tcq0Ohz3FawUfrtONzz8nq3e.jpg",
        "total_sales": "20",
        "public": "Make up and skin care",
        "product": "300"
      },
      {
        "company_name": "anas brada",
        "company_image":
            "https://media.istockphoto.com/id/1406197730/photo/portrait-of-a-young-handsome-indian-man.jpg?b=1&s=170667a&w=0&k=20&c=KtmKHyOE6MJV0w2DiGX8P4399KHNbZ3p8lCjTEabGcY=",
        "total_sales": "100",
        "public": "Fitness",
        "product": "100"
      },
    ];

    return ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        itemCount: data.length,
        itemBuilder: (context, index) {
          return InkWell(
            onTap: () {
              Get.to(() => MessagesDetail(
                    title: "Omar Belaid",
                  ));
            },
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 10),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            borderRadius:
                                const BorderRadius.all(Radius.circular(10)),
                            //  color: Color.fromARGB(255, 217, 230, 250),
                            color: Theme.of(context).cardColor,
                            boxShadow: [
                              BoxShadow(
                                color: Theme.of(context).shadowColor,
                                offset: const Offset(
                                  0.0,
                                  6.0,
                                ),
                                blurRadius: 10.0,
                                spreadRadius: 0.0,
                              ), //BoxShadow
                            ],
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 1,
                                child: SaledProductImage(
                                    productImage:
                                        '${data[index]["product_image"]}',
                                    buyerImage:
                                        '${data[index]["company_image"]}'),
                              ),
                              Expanded(
                                flex: 3,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Omar belaid',
                                          style: TextStyle(
                                            fontFamily: "Poppins",
                                            fontWeight: FontWeight.w600,
                                            fontSize: 16.0,
                                            color: Theme.of(context)
                                                .iconTheme
                                                .color,
                                          ),
                                        ),
                                        Text(
                                          'Jan 12 at 12:02',
                                          style: TextStyle(
                                              fontFamily: "Poppins",
                                              fontWeight: FontWeight.w500,
                                              fontSize: 10.0,
                                              color: Theme.of(context)
                                                  .textTheme
                                                  .headline1!
                                                  .color),
                                        )
                                      ],
                                    ),
                                    kSpaceVert10,
                                    Row(
                                      children: [
                                        Expanded(
                                          flex: 8,
                                          child: Text(
                                            'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Vivamus luctus bibendum maximus. Maecenas mauris diam, vulputate eu nibh in, molestie dignissim metus. Curabitur...',
                                            maxLines: 2,
                                            style: TextStyle(
                                              fontFamily: "Poppins",
                                              fontWeight: FontWeight.w600,
                                              fontSize: 12.0,
                                              color: Theme.of(context)
                                                  .textTheme
                                                  .headline3!
                                                  .color,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                            flex: 1,
                                            child: Container(
                                              alignment: Alignment.topCenter,
                                              decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: Color.fromARGB(
                                                      255, 3, 155, 61)),
                                              child: Text(
                                                "1",
                                                style: TextStyle(
                                                    fontFamily: "Poppins",
                                                    fontWeight: FontWeight.w600,
                                                    fontSize: 12.0,
                                                    color: Color.fromARGB(
                                                        255, 255, 255, 255)),
                                              ),
                                            ))
                                      ],
                                    ),
                                    kSpaceVert10,
                                  ],
                                ),
                              ),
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

class SaledProductImage extends StatelessWidget {
  SaledProductImage(
      {key, required this.productImage, required this.buyerImage});
  String? productImage;
  String? buyerImage;
  @override
  Widget build(BuildContext context) {
    return Container(
        alignment: Alignment.topLeft,
        child: CachedNetImage(
          url: "$buyerImage",
          height: 70,
          width: 70,
          borderRadius: BorderRadius.circular(50),
          fit: BoxFit.cover,
        ));
  }
}
