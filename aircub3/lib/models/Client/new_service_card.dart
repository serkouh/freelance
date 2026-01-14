import 'package:aircub3/models/Client/service_ready.dart';
import 'package:aircub3/models/Client/services.dart';
import 'package:aircub3/screens/Service_buy.dart';
import 'package:aircub3/screens/profile_prestataire.dart';
import 'package:aircub3/transition/drawer_tr.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flip_card/flip_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NewServiceCard extends StatefulWidget {
  final Product product;

  NewServiceCard({required this.product});

  @override
  _NewServiceCardState createState() => _NewServiceCardState();
}

class _NewServiceCardState extends State<NewServiceCard> {
  bool isFlipped = false;
  late SharedPreferences _prefs;
  String selectedLanguage = '';
  Future<void> _loadLanguage() async {
    _prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';

      ;
    });
  }

  Future<void> _saveLanguage(String language) async {
    setState(() {
      selectedLanguage = language;
    });
    await _prefs.setString('selectedLanguage', language);
  }

  String translate(
      String key, Map<String, String> Arabic, Map<String, String> Eglish) {
    if (selectedLanguage == "English") {
      return Eglish[key] ?? key;
    } else if (selectedLanguage == "Arabic") {
      return Arabic[key] ?? key;
    } else {
      return key;
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadLanguage();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 140.0,
      width: 200.0,
      margin: EdgeInsets.all(5.0),
      child: FlipCard(
        direction: FlipDirection.HORIZONTAL,
        front: _buildFrontSide(),
        back: _buildBackSide(),
      ),
    );
  }

  Widget _buildFrontSide() {
    return Container(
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
              child: widget.product.imageUrl != null
                  ? Image.network(
                      widget.product.imageUrl,
                      fit: BoxFit.cover,
                    )
                  : Placeholder(),
            ),
            Container(
              height: 500,
              padding: EdgeInsets.only(left: 5, right: 5, top: 5),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(10.0),
                  bottomRight: Radius.circular(10.0),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                                NetworkImage(widget.product.sellerAvatarUrl),
                          ),
                        ),
                        SizedBox(width: 8.0),
                        Text(widget.product.sellerName),
                      ],
                    ),
                  ),
                  SizedBox(height: 8.0),*/
                  Container(
                    padding: EdgeInsets.only(left: 10.0),
                    child: Text(
                      widget.product.description,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.black, fontSize: 13),
                    ),
                  ),
                  SizedBox(height: 8.0),
                  /*  Row(
                        children: [
                          Icon(Icons.star, color: Colors.yellow),
                          Text(' ${widget.product.rating}'),
                        ],
                      ),
                      Text('  ${widget.product.numberOfReviews} avis  '),*/
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                          '${translate("start from ", AllArabic, AllEnglish)} ${widget.product.price.toStringAsFixed(2)} Dh',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF005187),
                          )),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackSide() {
    return Container(
      height: 500.0,
      padding: EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.0),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.5),
            spreadRadius: 2,
            blurRadius: 5,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () {
              // Navigate to the seller page when the row is tapped
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => ProfilePrestataire(
                          userId: widget.product.sellerName,
                        )),
              );
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Container(
                  height: 30,
                  child: CircleAvatar(
                    backgroundImage:
                        NetworkImage(widget.product.sellerAvatarUrl),
                  ),
                ),
                SizedBox(width: 8.0),
                Container(
                    width: MediaQuery.of(context).size.width *
                        0.2, // Set width to 0.2 times the screen width
                    child: Text(
                      widget.product.sellerName,
                      maxLines: 2,
                      style: TextStyle(color: Colors.black, fontSize: 15),
                    )),
              ],
            ),
          ),
          SizedBox(height: 5.0),
          Row(
            children: [
              Icon(Icons.star, color: Colors.yellow),
              Text(
                  ' ${widget.product.rating} (${widget.product.numberOfReviews})'),
            ],
          ),
          SizedBox(height: 5.0),
          Text(
            widget.product.description,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Colors.black, fontSize: 13),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              /*   Text('${widget.product.price} Dh',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF005187),
                  )),*/
              TextButton(
                onPressed: () {
                  ServiceReady demoProduct = ServiceReady(
                    reviewCount: 10,
                    productName: widget.product.name,
                    productPrice: widget.product.price,
                    quantity: 1,
                    mainImage: widget.product.imageUrl,
                    subImages: [],
                    rating: widget.product.rating,
                    id: widget.product.id,
                  );
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) =>
                            ProductDetailsUI(product: demoProduct)),
                  );
                },
                style: TextButton.styleFrom(
                  primary: Theme.of(context).primaryColor, // Change text color
                  padding: EdgeInsets.zero, // Set padding to zero
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Add some space between icon and text
                    Text(
                      translate('voir plus ', AllArabic, AllEnglish),
                      style: TextStyle(
                        fontSize: 16,
                        color: Color(0xFF005187),
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(
                      Icons.info, // Add your desired icon
                      size: 18,
                      color: Color(0xFF005187), // Set icon color
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
