import 'package:aircub3/models/Client/service_ready.dart';
import 'package:aircub3/models/Client/services.dart';
import 'package:aircub3/screens/Service_buy.dart';
import 'package:aircub3/screens/profile_prestataire.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';

class ServiceCard_prfile extends StatelessWidget {
  final Product product;

  ServiceCard_prfile({required this.product});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: () {
          ServiceReady demoProduct = ServiceReady(
            reviewCount: 10,
            productName: product.name,
            productPrice: product.price,
            quantity: 1,
            mainImage: product.imageUrl,
            subImages: [],
            rating: product.rating,
            id: product.id,
          );
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => ProductDetailsUI(product: demoProduct)),
          );
        },
        child: Container(
          width: 200.0,
          margin: EdgeInsets.all(5.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.0),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.5),
                spreadRadius: 2,
                blurRadius: 5,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Image Section (50% of the height)
                Container(
                  height: 100.0,
                  child: product.imageUrl != null
                      ? Image.network(
                          product.imageUrl,
                          fit: BoxFit.cover,
                        )
                      : Placeholder(), // You can replace Placeholder with your custom placeholder widget
                ),
                Container(
                  height: 80.0,
                  padding: EdgeInsets.only(left: 5, right: 5, top: 5),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(10.0),
                      bottomRight: Radius.circular(10.0),
                    ),
                    // You can also add a border if needed
                    // border: Border.all(color: Colors.grey, width: 1.0),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /*  Text(
                    product.name,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18.0,
                    ),
                  ),*/
                      SizedBox(height: 5.0),
                      /*  GestureDetector(
                    onTap: () {
                      // Navigate to the seller page when the row is tapped
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => ProfilePrestataire()),
                      );
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Container(
                          height: 30,
                          child: CircleAvatar(
                            backgroundImage:
                                NetworkImage(product.sellerAvatarUrl),
                          ),
                        ),
                        SizedBox(width: 8.0),
                        Text(product.sellerName),
                      ],
                    ),
                  ),
                  SizedBox(height: 8.0),*/
                      Container(
                        height: 30,
                        padding: EdgeInsets.only(left: 10.0),
                        child: Text(
                          "I will be your mobile app developer using java or kotlin ssssssss",
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Colors.black),
                        ),
                      ),
                      SizedBox(height: 8.0),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.star, color: Colors.yellow),
                              Text(' ${product.rating}'),
                            ],
                          ),
                          // Text('  ${product.numberOfReviews} avis  '),
                          Row(
                            children: [
                              Text('${product.price.toStringAsFixed(2)} Dh',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF005187),
                                  )),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ));
  }
}
