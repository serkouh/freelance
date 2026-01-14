/*import 'package:aircub3/models/new_client/offers_UI.dart';
import 'package:aircub3/models/new_client/service_model.dart';
import 'package:flutter/material.dart';

class OfferListWidget extends StatelessWidget {
  final List<Offer> offers;
  String image;
  String titre;
  String date;
  String nbr;
  OfferListWidget(
      {Key? key,
      required this.offers,
      required this.image,
      required this.titre,
      required this.date,
      required this.nbr})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
            ),
            Padding(
              padding: EdgeInsets.all(10),
              child: Text(
                'Vos offres',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
            ListView.builder(
              shrinkWrap: true,
              itemCount: offers.length,
              itemBuilder: (context, index) {
                return OfferItem(
                  heur: '5',
                  offer: offers[index],
                  date: date,
                  image: image,
                  nbr: nbr,
                  titre: titre,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
*/