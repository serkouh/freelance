import 'dart:convert';
import 'dart:io';
import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:chauffeur/backend/handlers/ProfileHandler.dart';
import 'package:chauffeur/backend/handlers/TranslationFile.dart';
import 'package:chauffeur/screens/home_screen.dart';
import 'package:chauffeur/screens/profile_screen.dart';
import 'package:chauffeur/theme/app_colors.dart';
import 'package:chauffeur/utils/constants/variables.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ImageSelectionPage extends StatefulWidget {
  const ImageSelectionPage({super.key});

  @override
  _ImageSelectionPageState createState() => _ImageSelectionPageState();
}

class _ImageSelectionPageState extends State<ImageSelectionPage> {
  String selectedLanguage = 'french';
  Future<void> _loadLanguage() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = prefs.getString('selectedLanguage') ?? 'french';
    });
  }

  String translate(String value) {
    Map<String, dynamic> translations =
        Translations.translations['translations'][0];
    print(selectedLanguage);
    return translations[value]?[selectedLanguage] ?? value;
  }

  List<File?> selectedPermisImages = List.generate(7, (_) => null);

  Future<void> _selectImage(int index, ImageSource source) async {
    final picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        selectedPermisImages[index] = File(pickedFile.path);
      });
    }
  }

  bool _isLoading = false;

  void _removeImage(int index) {
    setState(() {
      selectedPermisImages[index] = null;
    });
  }

  String permi_recto = '';
  String permi_verso = '';
  String CIN_recto = '';
  String CIN_verso = '';
  String confiance_recto = '';
  String confiance_verso = '';
  String image = '';
  String date1 = 'Non choisi';
  String date2 = 'Non choisi';
  Future<void> getImages() async {
    final prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('user_id2');
    Map<String, dynamic> requestBody = {"user_id": userId};
    print("working right here");
    try {
      final response = await http.post(Uri.parse('$apiurl/getDocusByUserId'),
          body: requestBody);

      if (response.statusCode == 200) {
        Map<String, dynamic> jsonResponse = json.decode(response.body);
        List<dynamic> media = jsonResponse['user']['media'];
        print(jsonResponse['user']['date_expiration_cin_or_passport']);
        print("+++++++++++++++++++");
        if (jsonResponse['user']['date_expiration_permis'] != null) {
          date1 = jsonResponse['user']['date_expiration_permis']
              .toString()
              .substring(0, 10);
        }
        if (jsonResponse['user']['date_expiration_cin_or_passport'] != null) {
          date2 = jsonResponse['user']['date_expiration_cin_or_passport']
              .toString()
              .substring(0, 10);
        }
        Map<String, String> imageUrls = {};
        for (var item in media) {
          String collectionName = item['collection_name'];
          String imageUrl = item['original_url'];
          imageUrls[collectionName] = imageUrl;
        }

        imageUrls.forEach((collectionName, imageUrl) {
          print('Collection Name: , Image URL: $imageUrl');
          if (collectionName == "permis_recto" && !imageUrl.contains(".pdf")) {
            permi_recto = imageUrl;
          } else if (collectionName == "permis_verso" &&
              !imageUrl.contains(".pdf")) {
            permi_verso = imageUrl;
          } else if (collectionName == "cinOrPasseport_recto" &&
              !imageUrl.contains(".pdf")) {
            CIN_recto = imageUrl;
          } else if (collectionName == "cinOrPasseport_verso" &&
              !imageUrl.contains(".pdf")) {
            CIN_verso = imageUrl;
          } else if (collectionName == "permis_confiance_recto" &&
              !imageUrl.contains(".pdf")) {
            confiance_recto = imageUrl;
          } else if (collectionName == "permis_confiance_verso" &&
              !imageUrl.contains(".pdf")) {
            confiance_verso = imageUrl;
          } else if (collectionName == "photo" && !imageUrl.contains(".pdf")) {
            image = imageUrl;
          }
        });
        setState(() {});
      } else {
        print('Failed to get images. Status code: ${response.statusCode}');
      }
    } catch (error) {
      print('Error occurred: $error');
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadLanguage();
    getImages();
  }

  Widget _buildImageSelectionWidget(int index, String title1, String title2,
      String main, IconData iconData1, String url1, String url2) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(8.0),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(iconData1,
                  color: AppColors.primaryGreenDark), // Add icon for title1
              const SizedBox(width: 8.0),
              Text(
                translate(main),
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8.0),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildImageContainer(index, title1, url1),
            const SizedBox(width: 8.0),
            _buildImageContainer(index + 1, title2, url2),
          ],
        ),
      ],
    );
  }

  Widget _buildImageContainer(int index, String title, String url) {
    DateTime? selectedDate =
        selectedDates.length > index ? selectedDates[index] : null;
    String dateText = selectedDate != null
        ? '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}'
        : 'Non choisi';
    if (!(url != '' && selectedPermisImages[index] == null)) {
      return Column(
        children: [
          GestureDetector(
            onTap: () {
              _showImageSourceDialog(index);
            },
            child: Container(
              height: 120.0,
              width: MediaQuery.of(context).size.width / 2.5,
              decoration: BoxDecoration(
                //   color: const Color.fromARGB(255, 229, 245, 240),
                borderRadius: BorderRadius.circular(8.0),
                border: Border.all(
                    color: AppColors.primaryGreenDark,
                    width: 1.0), // Add border
              ),
              child: selectedPermisImages.length > index &&
                      selectedPermisImages[index] != null
                  ? Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8.0),
                          child: Image.file(
                            selectedPermisImages[index]!,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                          ),
                        ),
                        Positioned(
                          top: 4.0,
                          right: 4.0,
                          child: GestureDetector(
                            onTap: () {
                              _removeImage(index);
                            },
                            child: const Icon(
                              Icons.close,
                              size: 20.0,
                              color: Colors.red,
                            ),
                          ),
                        ),
                      ],
                    )
                  : Stack(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(
                              width: 10000,
                            ),
                            Text(
                              translate(title),
                              style: const TextStyle(
                                fontSize: 16.0,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryGreenDark,
                              ),
                            ),
                            /* Icon(
                          Icons.image_outlined,
                          size: 40.0,
                          color: AppColors.primaryGreenDark,
                        ),*/
                          ],
                        ),
                      ],
                    ),
            ),
          ),
        ],
      );
    } else {
      return Column(
        children: [
          GestureDetector(
              onTap: () {
                _showImageSourceDialog(index);
              },
              child: Container(
                  height: 120.0,
                  width: MediaQuery.of(context).size.width / 2.5,
                  decoration: BoxDecoration(
                    //   color: const Color.fromARGB(255, 229, 245, 240),
                    borderRadius: BorderRadius.circular(8.0),
                    border: Border.all(
                        color: AppColors.primaryGreenDark,
                        width: 1.0), // Add border
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8.0),
                    child: Image.network(
                      url,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                      loadingBuilder: (BuildContext context, Widget child,
                          ImageChunkEvent? loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!
                                : null,
                          ),
                        );
                      },
                      errorBuilder: (BuildContext context, Object exception,
                          StackTrace? stackTrace) {
                        return const Center(
                          child:
                              CircularProgressIndicator(), // Show an error icon if image fails to load
                        );
                      },
                    ),
                  ))),
        ],
      );
    }
  }

  List<DateTime?> selectedDates = List.filled(10, null);

  Future<void> _selectDate(BuildContext context, int index) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDates[index] ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != selectedDates[index]) {
      setState(() {
        selectedDates[index] = picked;
        if (index == 0) {
          date1 = picked.toString().substring(0, 10);
        } else {
          date2 = picked.toString().substring(0, 10);
        }
      });
    }
  }

  void _showImageSourceDialog(int index) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text(
                  translate("Sélectionner la Source de l'Image"),
                  style: const TextStyle(
                      fontSize: 18.0,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryGreenDark),
                ),
              ),
              const Divider(),
              InkWell(
                onTap: () {
                  Navigator.of(context).pop();
                  _selectImage(index, ImageSource.gallery);
                },
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    children: [
                      const Icon(Icons.photo_library,
                          color: AppColors.primaryGreenDark),
                      const SizedBox(width: 10.0),
                      Text(
                        translate("Galerie"),
                        style: const TextStyle(fontSize: 16.0),
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(),
              InkWell(
                onTap: () {
                  Navigator.of(context).pop();
                  _selectImage(index, ImageSource.camera);
                },
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    children: [
                      const Icon(Icons.camera_alt,
                          color: AppColors.primaryGreenDark),
                      const SizedBox(width: 10.0),
                      Text(
                        translate("Appareil photo"),
                        style: const TextStyle(fontSize: 16.0),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(
                height: 10,
              )
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          translate('Changer vos documents'),
          style: const TextStyle(color: Colors.black),
        ),
        leading: Container(
          margin: const EdgeInsets.all(5),
          child: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => HomeScreen(
                    comesfromjail: false,
                  ),
                ),
                (Route<dynamic> route) => false,
              );

              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            },
            color: const Color.fromRGBO(14, 114, 85, 1),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildImageSelectionWidget(0, 'Permis recto', 'Permis verso',
                'Permis', Icons.directions_car, permi_recto, permi_verso),
            const SizedBox(height: 10),
            Center(
                child: GestureDetector(
              onTap: () => _selectDate(context, 0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    translate('Date Expiration :'),
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppColors.primaryGreenDark,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    date1,
                    style: const TextStyle(
                      fontSize: 14,
                      decoration: TextDecoration.underline,
                      color: AppColors.primaryGreenDark,
                    ),
                  ),
                ],
              ),
            )),
            const SizedBox(height: 32.0),
            _buildImageSelectionWidget(2, 'Recto', 'Verso', 'CIN / Passport',
                Icons.credit_card, CIN_recto, CIN_verso),
            const SizedBox(height: 10),
            Center(
                child: GestureDetector(
              onTap: () => _selectDate(context, 1),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    translate('Date Expiration :'),
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppColors.primaryGreenDark,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    date2,
                    style: const TextStyle(
                      fontSize: 14,
                      decoration: TextDecoration.underline,
                      color: AppColors.primaryGreenDark,
                    ),
                  ),
                ],
              ),
            )),
            const SizedBox(height: 32.0),
            _buildImageSelectionWidget(
                4,
                'Permis de confiance recto',
                'Permis de confiance verso',
                'Permis de confiance',
                Icons.directions_car,
                confiance_recto,
                confiance_verso),
            const SizedBox(height: 32.0),
            Center(child: Singlecontainer(6, 'Profile', Icons.person)),
            const SizedBox(height: 32.0),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _isLoading =
                      true; // Set loading state to true when button is clicked
                });
                uploadDocs();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGreenDark,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    vertical: 12.0, horizontal: 16.0),
                child: _isLoading
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                            CircularProgressIndicator(
                              // Show loading indicator when isLoading is true
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            )
                          ])
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.save,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 8.0),
                          Text(
                            translate('Enregistrer'),
                            style: const TextStyle(
                              fontSize: 18.0,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 16.0),
          ],
        ),
      ),
    );
  }

  Widget Singlecontainer(int index, String title, IconData iconData1) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: MediaQuery.of(context).size.width,
          padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(8.0),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(iconData1,
                  color: AppColors.primaryGreenDark), // Add icon for title1
              const SizedBox(width: 8.0),
              Text(
                translate(title),
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8.0),
        Center(
            child: GestureDetector(
          onTap: () => _selectImage(index, ImageSource.gallery),
          child: Container(
            height: 170.0,
            width: MediaQuery.of(context).size.width / 2.2,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: _buildImageContainer(index, title, image),
          ),
        )),
      ],
    );
  }

  Future<void> uploadDocs() async {
    final uploadedImages = <String>[];
    final imageNames = [
      'permis_recto',
      'permis_verso',
      'cinOrPasseport_recto',
      'cinOrPasseport_verso',
      'permis_confiance_recto',
      'permis_confiance_verso',
      'photo',
    ];
    if (!selectedPermisImages.contains(null)) {
      ProfileHandler().veheculeDone();
    }
    for (var i = 0; i < selectedPermisImages.length; i++) {
      if (selectedPermisImages[i] != null) {
        var imageFile = selectedPermisImages[i];
        var imageName = imageNames[i];

        if (!await imageFile!.exists()) {
          setState(() {
            _isLoading = false;
          });
          throw Exception('Image does not exist: ${imageFile.path}');
        }

        List<int> imageBytes = await imageFile.readAsBytes();
        String base64Image = base64Encode(imageBytes);

        final prefs = await SharedPreferences.getInstance();
        String? userId = prefs.getString('user_id2');
        try {
          Map<String, dynamic> requestBody = {
            "chauffeur_id": userId,
          };

          if (imageName == "permis_recto") {
            if (date1 == 'Non choisi') {
              Fluttertoast.showToast(
                msg: "Date d'expiration permis est obligatoire",
                toastLength: Toast.LENGTH_SHORT,
                gravity: ToastGravity.BOTTOM,
                backgroundColor: Colors.red,
                textColor: Colors.white,
              );
              setState(() {
                _isLoading = false;
              });
              throw Exception("Date d'expiration permis est obligatoire");
            } else {
              requestBody["date_expiration_permis"] = date1;
            }
          } else if (imageName == "cinOrPasseport_recto") {
            if (date2 == 'Non choisi') {
              Fluttertoast.showToast(
                msg: "Date d'expiration Cin est obligatoire",
                toastLength: Toast.LENGTH_SHORT,
                gravity: ToastGravity.BOTTOM,
                backgroundColor: Colors.red,
                textColor: Colors.white,
              );
              setState(() {
                _isLoading = false;
              });

              throw Exception("Date d'expiration Cin est obligatoire");
            } else {
              requestBody["date_expiration_cin_or_passport"] = date2;
            }
          }

          requestBody[imageName] = base64Image;
          print('Sending request with body: ${json.encode(requestBody)}');
          final response = await http.post(
            Uri.parse("$apiurl/uplodeDocs"),
            body: json.encode(requestBody),
            headers: {'Content-Type': 'application/json'},
          );
          print(response.body);
          if (response.statusCode == 200) {
            uploadedImages.add(imageFile.path);
          } else {
            setState(() {
              _isLoading = false;
            });
            Fluttertoast.showToast(
              msg: 'Failed to upload image: ${response.statusCode}',
              toastLength: Toast.LENGTH_SHORT,
              gravity: ToastGravity.BOTTOM,
              backgroundColor: Colors.red,
              textColor: Colors.white,
            );
            throw Exception('Failed to upload image: ${response.statusCode}');
          }
        } catch (e) {
          print('Error uploading image: $e');
          setState(() {
            _isLoading = false;
          });
          Fluttertoast.showToast(
            msg: 'Error uploading image: $e',
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
            backgroundColor: Colors.red,
            textColor: Colors.white,
          );
          throw Exception('Error uploading image: $e');
        }
      }
    }
    final snackBar = SnackBar(
      /// need to set following properties for best effect of awesome_snackbar_content
      elevation: 0,
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      content: AwesomeSnackbarContent(
        title: 'Sucess',
        message: 'Document well uploaded',

        /// change contentType to ContentType.success, ContentType.warning or ContentType.help for variants
        contentType: ContentType.success,
      ),
    );

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(snackBar);

    Navigator.of(context).pop();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ImageSelectionPage(),
      ),
    );
  }
}
