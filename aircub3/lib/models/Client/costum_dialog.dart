import 'package:aircub3/models/Client/card.dart';
import 'package:aircub3/models/Client/categories.dart';
import 'package:aircub3/screens/service_wtih)sub.dart';
import 'package:aircub3/transition/drawer_tr.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class YourDialog extends StatefulWidget {
  final Category cardData;

  YourDialog({required this.cardData});
  @override
  _YourDialogState createState() => _YourDialogState();
}

class _YourDialogState extends State<YourDialog>
    with SingleTickerProviderStateMixin {
  List<Category> cardDataList = [];
  late AnimationController _controller;
  late Animation<double> _animation;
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
    super.initState();
    generateCardDataList();
    _loadLanguage();

    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 300), // Adjust the duration as needed
    );

    // Define the animation
    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    // Start the animation
    _controller.forward();
  }

  void generateCardDataList() {
    /* List<String> urls = [
      "https://upload.wikimedia.org/wikipedia/commons/thumb/4/42/Shaqi_jrvej.jpg/800px-Shaqi_jrvej.jpg",
      "https://damoclesjournal.files.wordpress.com/2022/02/0x0.jpg",
      "https://boxlifemagazine.com/wp-content/uploads/2023/05/Untitled-design-2023-05-29T133640.941-1.png",
      "https://mcgrathelectricaldata.com.au/wp-content/uploads/2022/01/Electrician-Inspecting-An-Electrical-Cabinet.jpg",
      "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRRkJtdisZKAeSyXbqAMIWPZuWCr9EAt3TUQw&usqp=CAU",
      "https://www.weizmann.ac.il/WeizmannCompass/sites/WeizmannCompass/files/styles/main_image/public/compass_water_952x460px.jpg?itok=yyYkx34J",
      "https://www.helpguide.org/wp-content/uploads/2023/02/Sleep-in-Older-Adults.jpeg",
      "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQqghb-s6u8f-imqlo3C1IY85_zeIM7rDYJng&usqp=CAU",
      "https://image.cnbcfm.com/api/v1/image/107178740-1673644452489-gettyimages-1388419349-img_5093.jpeg?v=1673649280",
      "https://imageio.forbes.com/specials-images/imageserve/65072bc1a50c29d7592250c0/Healthy-food--Healthy-eating-background--Fruit--vegetable--berry---Vegetarian-eating-/960x0.jpg?format=jpg&width=960",
      "https://img.freepik.com/free-photo/painting-mountain-lake-with-mountain-background_188544-9126.jpg?size=626&ext=jpg&ga=GA1.1.1788614524.1703376000&semt=sph",
      "https://upload.wikimedia.org/wikipedia/commons/thumb/4/42/Shaqi_jrvej.jpg/800px-Shaqi_jrvej.jpg",
      "https://damoclesjournal.files.wordpress.com/2022/02/0x0.jpg",
      "https://boxlifemagazine.com/wp-content/uploads/2023/05/Untitled-design-2023-05-29T133640.941-1.png",
      "https://mcgrathelectricaldata.com.au/wp-content/uploads/2022/01/Electrician-Inspecting-An-Electrical-Cabinet.jpg",
      "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRRkJtdisZKAeSyXbqAMIWPZuWCr9EAt3TUQw&usqp=CAU",
      "https://www.weizmann.ac.il/WeizmannCompass/sites/WeizmannCompass/files/styles/main_image/public/compass_water_952x460px.jpg?itok=yyYkx34J",
      "https://www.helpguide.org/wp-content/uploads/2023/02/Sleep-in-Older-Adults.jpeg",
      "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQqghb-s6u8f-imqlo3C1IY85_zeIM7rDYJng&usqp=CAU",
      "https://image.cnbcfm.com/api/v1/image/107178740-1673644452489-gettyimages-1388419349-img_5093.jpeg?v=1673649280",
      "https://imageio.forbes.com/specials-images/imageserve/65072bc1a50c29d7592250c0/Healthy-food--Healthy-eating-background--Fruit--vegetable--berry---Vegetarian-eating-/960x0.jpg?format=jpg&width=960",
      "https://img.freepik.com/free-photo/painting-mountain-lake-with-mountain-background_188544-9126.jpg?size=626&ext=jpg&ga=GA1.1.1788614524.1703376000&semt=sph",
    ];
    urls.shuffle();
    for (int i = 0; i < 3; i++) {
      cardDataList.add(
        Category(
          selected: false,
          id: i + 1,
          label: "Card ${i + 1}",
          // text: "This is the content of Card ${i + 1}.",
          img: urls[i],
        ),
      );
    }*/
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.scale(
          scale: _animation.value,
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                    child: Text(
                  translate("Catégorie parent", AllArabic, AllEnglish),
                  style: TextStyle(
                    color: Color(0xFF005187),
                    fontSize: 18.0,
                    fontWeight: FontWeight.bold,
                    fontFamily:
                        'YourCustomFont', // Replace with your custom font
                  ),
                )),
                Container(
                    width: MediaQuery.of(context).size.width * 0.8,
                    height: MediaQuery.of(context).size.height * 0.2,
                    margin: EdgeInsets.symmetric(vertical: 8),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: HoverCard(
                        cardData: widget.cardData,
                      ),
                    )),
                Container(
                  width: MediaQuery.of(context).size.width * 0.8 * 0.8,
                  child: Divider(
                    thickness: 1,
                    color: Color(0xFF005187),
                  ),
                ),
                SizedBox(height: 8),
                widget.cardData.subcatid.isEmpty
                    ? Center()
                    : Center(
                        child: Text(
                        translate("Sous-catégories", AllArabic, AllEnglish),
                        style: TextStyle(
                          color: Color(0xFF005187),
                          fontSize: 14.0,
                          fontWeight: FontWeight.bold,
                          fontFamily:
                              'YourCustomFont', // Replace with your custom font
                        ),
                      )),
                SizedBox(height: 8),
                widget.cardData.subcatid.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.info,
                              size: 20,
                              color: Color(0xFF005187), // Use your main color
                            ),
                            SizedBox(height: 16),
                            Text(
                              translate('Aucun sous categorie trouvé',
                                  AllArabic, AllEnglish),
                              style: TextStyle(
                                fontSize: 14,
                                color: Color(0xFF005187), // Use your main color
                              ),
                            ),
                          ],
                        ),
                      )
                    : Expanded(
                        child: Container(
                          width: MediaQuery.of(context).size.width * 0.6,
                          height: double.infinity,
                          margin: EdgeInsets.only(top: 5, bottom: 0),
                          child: ListView.builder(
                            scrollDirection: Axis.vertical,
                            itemCount: widget.cardData.subcatid.length,
                            itemBuilder: (context, index) {
                              Category categ = Category(
                                  labelAR: widget.cardData.labelAR[index],
                                  labelEN: widget.cardData.labelEN[index],
                                  id: widget.cardData.subcatid[index],
                                  label: widget.cardData.subcatlabel[index],
                                  img: widget.cardData.subcatimg[index],
                                  selected:
                                      widget.cardData.subcatselected[index],
                                  subcatid: [],
                                  subcatlabel: [],
                                  subcatimg: [],
                                  subcatselected: [],
                                  subcatlabelAR: [],
                                  subcatlabelEN: []);
                              int subcatId = widget.cardData.subcatid[index];
                              return Container(
                                width: MediaQuery.of(context).size.width * 0.5,
                                height:
                                    MediaQuery.of(context).size.height * 0.15,
                                margin: EdgeInsets.symmetric(vertical: 8),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(15),
                                  child: GestureDetector(
                                    onTap: () {
                                      Navigator.of(context).pop();
                                      /*  Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              service_with_cat(),
                                        ),
                                      );*/
                                    },
                                    child: HoverCard(
                                      cardData: categ,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                /*
                Expanded(
                  child: Container(
                    width: MediaQuery.of(context).size.width * 0.6,
                    height: double.infinity,
                    margin: EdgeInsets.only(top: 5, bottom: 0),
                    child: ListView.builder(
                      scrollDirection: Axis.vertical,
                      itemCount: cardDataList.length,
                      itemBuilder: (context, index) {
                        return Container(
                            width: MediaQuery.of(context).size.width * 0.5,
                            height: MediaQuery.of(context).size.height * 0.15,
                            margin: EdgeInsets.symmetric(vertical: 8),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(15),
                              child: GestureDetector(
                                onTap: () {
                                  Navigator.of(context).pop();

                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => service_with_cat(),
                                    ),
                                  );
                                },
                                child: HoverCard(
                                  cardData: cardDataList[index],
                                ),
                              ),
                            ));
                      },
                    ),
                  ),
                ),*/
                if (cardDataList.length > 3) ...[
                  Icon(Icons.arrow_drop_down),
                ],
                SizedBox(
                  height: 20,
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  icon: Icon(Icons.close),
                  label: Text(
                    translate("Fermer", AllArabic, AllEnglish),
                  ),
                  style: ElevatedButton.styleFrom(
                    elevation: 8,
                    primary: Color(0xFF005187), // Set the background color
                    onPrimary: Colors.white, // Set the text color
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
