import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:radiologieapp/backend/GeneralController.dart';
import 'package:radiologieapp/backend/localdata.dart';
import 'package:radiologieapp/config/Constent/Varaibales.dart';
import 'package:radiologieapp/config/theme/btn_styles.dart';
import 'dart:convert';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:radiologieapp/presentation/screens/pdfView.dart';
import 'package:remixicon/remixicon.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

class Documentmedcin extends StatefulWidget {
  Documentmedcin({Key? key, required this.login}) : super(key: key);
  final bool login;
  @override
  _DocumentmedcinState createState() => _DocumentmedcinState();
}

class _DocumentmedcinState extends State<Documentmedcin> {
  List<File?> selectedFiles = List<File?>.filled(8, null);
  bool loading = false;
  String? CvName;
  String? diplomeName;
  String? assuranceName;
  String? licenseRemplacementName;
  String? attestationForcomedName;
  String? CarteOrdreUrl;
  String? ConeBeam;
  String? CertificatEchographies;
  String? CvNameU;
  String? diplomeNameU;
  String? assuranceNameU;
  String? licenseRemplacementNameU;
  String? attestationForcomedNameU;
  String? CarteOrdre;
  String? ConeBeamurl;
  String? CertificatEchographiesUrl;
  bool seconde = false;
  @override
  void initState() {
    super.initState();
    _initializeFiles();
  }

  Future<void> _initializeFiles() async {
    localdata data = localdata();
    String rpps = await data.getRppsFromSharedPreferences();

    final prefs = await SharedPreferences.getInstance();
    String userid = prefs.getString(
          'user_id',
        ) ??
        '';
    try {
      final response = await http
          .get(Uri.parse('$apiurl/Document/ShowDocument_UserId/$userid'));
      print(response.body);
      if (response.statusCode == 200) {
        List<dynamic> filesData = jsonDecode(response.body)['documents'];
        List<Document> documents =
            filesData.map((docJson) => Document.fromJson(docJson)).toList();
        documents.forEach((document) {
          print("-------------------------------------------------------");
          print(document.name);
          switch (document.name.split('_').last) {
            case 'CV':
              print(document.name);
              print(document.url);
              CvName = document.name;
              CvNameU = document.url;
              break;
            case 'Diplome':
              diplomeName = document.name;
              diplomeNameU = document.url;

              break;
            case 'Assurance':
              assuranceName = document.name;
              assuranceNameU = document.url;

              break;
            case 'LicenseRemplacement':
              licenseRemplacementName = document.name;
              licenseRemplacementNameU = document.url;

              break;
            case 'AttestationForcomed':
              attestationForcomedName = document.name;
              attestationForcomedNameU = document.url;

              break;
            case 'CarteOrdre':
              CarteOrdreUrl = document.name;
              CarteOrdre = document.url;

              break;
            case 'ConeBeam':
              ConeBeam = document.name;
              ConeBeamurl = document.url;

              break;
            case 'CertificatEchographies':
              CertificatEchographies = document.name;
              CertificatEchographiesUrl = document.url;

              break;
            default:
              break;
          }
        });
        if (rpps == '' || rpps == "null") {
          seconde = true;
        }
        setState(() {});
      } else {
        print('Failed to load files');
      }
    } catch (e) {
      print('Error initializing files: $e');
    }
  }

  Future<void> _selectFile(int index) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        allowMultiple: false,
        type: FileType.custom,
        allowedExtensions: ['png', 'jpg', 'jpeg', 'pdf'],
      );

      if (result != null && result.files.isNotEmpty) {
        File file = File(result.files.single.path!);
        String fileExtension = file.path.split('.').last.toLowerCase();

        if (['png', 'jpg', 'jpeg', 'pdf'].contains(fileExtension)) {
          setState(() {
            selectedFiles[index] = file;
          });
        } else {
          Fluttertoast.showToast(
            msg: "Extension de fichier invalide",
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
            timeInSecForIosWeb: 1,
            backgroundColor: Colors.red,
            textColor: Colors.white,
            fontSize: 16.0,
          );
        }
      }
    } catch (e) {
      print('Error picking file: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: 20),
            for (int i = 0; i < 8; i++)
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      SizedBox(width: 20),
                      Icon(Icons.file_present, size: 20),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          selectedFiles[i] != null
                              ? selectedFiles[i]!.path.split('/').last
                              : getUrlAtIndex(i) ??
                                  "Aucun fichier sélectionnécted",
                          style: TextStyle(
                              fontSize: 16, overflow: TextOverflow.ellipsis),
                        ),
                      ),
                      SizedBox(width: 10),
                      if (selectedFiles[i] != null)
                        GestureDetector(
                          onTap: () {
                            showFile(context, selectedFiles[i]!.path);
                          },
                          child: Icon(Icons.remove_red_eye,
                              color: Color(0xFF1B3FAB)),
                        ),
                      if (selectedFiles[i] == null && getUrlAtIndex(i) != null)
                        GestureDetector(
                          onTap: () {
                            showlink(context, getUrlAtIndexU(i) ?? '');
                          },
                          child: Icon(Icons.remove_red_eye,
                              color: Color(0xFF1B3FAB)),
                        ),
                      SizedBox(width: 20),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 8.0, horizontal: 16.0),
                    child: ElevatedButton(
                      onPressed: () => _selectFile(i),
                      child: Text(
                        selectedFiles[i] != null
                            ? getDocumentAtIndex(i) + " sélectionné"
                            : getDocumentAtIndex(i) + " non sélectionné",
                      ),
                    ),
                  ),
                  SizedBox(height: 10),
                ],
              ),
            if (widget.login)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 8.0, horizontal: 16.0),
                    child: ElevatedButton(
                        style: BtnStyle
                            .primaryBtn(), // Apply the custom button style
                        onPressed: () {
                          _updateDocuments();
                        },
                        child: loading == false
                            ? Text(
                                "Enregistrer",
                              )
                            : SizedBox(
                                width:
                                    20.0, // Adjust width to match text height
                                height:
                                    20.0, // Adjust height to match text height
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                ),
                              )),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 8.0, horizontal: 16.0),
                    child: ElevatedButton(
                        style: BtnStyle.primaryBtn(
                            backgroundColor:
                                Colors.grey), // Apply the custom button style
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        child: loading == false
                            ? Text(
                                "Passer",
                              )
                            : SizedBox(
                                width:
                                    20.0, // Adjust width to match text height
                                height:
                                    20.0, // Adjust height to match text height
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                ),
                              )),
                  ),
                ],
              ),
            if (!widget.login)
              Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                child: ElevatedButton(
                    style:
                        BtnStyle.primaryBtn(), // Apply the custom button style
                    onPressed: () {
                      _updateDocuments();
                    },
                    child: loading == false
                        ? Text(
                            "Enregistrer",
                          )
                        : SizedBox(
                            width: 20.0, // Adjust width to match text height
                            height: 20.0, // Adjust height to match text height
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
                          )),
              ),
            SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Remix.arrow_left_line, size: FontSizes.xl4),
        onPressed: () {
          Navigator.of(context).pop();
        },
      ),
      title: const Text('Modifier mes document medcin'),
    );
  }

  String getDocumentAtIndex(int index) {
    List<String> documents = [
      "diplôme",
      "CV",
      "Assurance",
      "Licence de remplacement",
      "Carte de l'Ordre des médecins",
      "Attestation Forcomed",
      "Cone Beam",
      "Certificat d'Échographies",
    ];

    if (index >= 0 && index < documents.length) {
      return documents[index];
    } else {
      return "error";
    }
  }

  Future<void> showFile(BuildContext context, String file) async {
    if (file.endsWith('.pdf')) {
      // Show PDF using PDF Viewer
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PDFViewerPage(filePath: file),
        ),
      );
    } else {
      // Show image using Image Dialog
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return Dialog(
            child: Container(
              constraints: BoxConstraints(maxWidth: 300, maxHeight: 300),
              child: Image.file(
                File(file),
                fit: BoxFit.contain,
              ),
            ),
          );
        },
      );
    }
  }

  Future<void> showlink(BuildContext context, String file) async {
    if (file.endsWith('.pdf')) {
      // Show PDF using PDF Viewer
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PdfViewerPage(url: file),
        ),
      );
    } else {
      // Show image using Image Dialog
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return Dialog(
            child: Container(
              constraints: BoxConstraints(maxWidth: 300, maxHeight: 300),
              child: Image.network(
                file,
                fit: BoxFit.contain,
              ),
            ),
          );
        },
      );
    }
  }

  Future<void> _updateDocuments() async {
    if (!loading) {
      final prefs = await SharedPreferences.getInstance();
      String userid = prefs.getString(
            'user_id',
          ) ??
          '';
      setState(() {
        loading = true;
      });

      List<String> documents = [
        "Diplome",
        "CV",
        "Assurance",
        "LicenseRemplacement",
        "CarteOrdre",
        "AttestationForcomed",
        "ConeBeam",
        "CertificatEchographies",
      ];

      for (int i = 0; i < 8; i++) {
        if (selectedFiles[i] != null && getUrlAtIndex(i) == null) {
          String base64Document =
              "data:application/${p.extension(selectedFiles[i]!.path).replaceAll(".", "")};base64," +
                  base64Encode(selectedFiles[i]!.readAsBytesSync());
          String documentName = documents[i];
          String apiUrl = '$apiurl/Document/UploadDocument/$userid';

          try {
            final response = await http.post(
              Uri.parse(apiUrl),
              headers: {
                'Content-Type': 'application/json',
              },
              body: jsonEncode({
                documentName: base64Document,
              }),
            );
            print("-------------------------------------------");
            print(
              jsonEncode({
                documentName: base64Document,
              }),
            );
            print(response.body);
            if (response.statusCode == 200) {
              GeneralController().sucessNotif("Correctement mis à jour",
                  "Vos documents ont été mis à jour avec succès.", context);
              print('$documentName updated successfully');
              GeneralController().printKeyValuePairs(response.body.toString());
            } else {
              GeneralController().ErrorNotif(
                  "Error",
                  "Failed to update $documentName: ${response.statusCode}",
                  context);
              print('Failed to update $documentName: ${response.statusCode}');
            }
          } catch (e) {
            print('Error updating $documentName: $e');
          }
        } else if (selectedFiles[i] != null && getUrlAtIndex(i) != null) {
          String base64Document =
              base64Encode(selectedFiles[i]!.readAsBytesSync());
          String documentName = documents[i];
          String apiUrl = '$apiurl/Document/UpdateDocument/$userid';

          try {
            final response = await http.put(
              Uri.parse(apiUrl),
              headers: {
                'Content-Type': 'application/json',
              },
              body: jsonEncode({
                "documentName": getUrlAtIndex(i),
                "newDocument": base64Document,
                "Type": documentName
              }),
            );
            print(
              jsonEncode({
                documentName: base64Document,
              }),
            );
            print(response.body);
            if (response.statusCode == 200) {
              GeneralController().sucessNotif("Correctement mis à jour",
                  "Vos documents ont été mis à jour avec succès.", context);
              print('$documentName updated successfully');
              GeneralController().printKeyValuePairs(response.body.toString());
            } else {
              GeneralController().ErrorNotif(
                  "Error",
                  "Failed to update $documentName: ${response.statusCode}",
                  context);
              print('Failed to update $documentName: ${response.statusCode}');
            }
          } catch (e) {
            print('Error updating $documentName: $e');
          }
        }
        _initializeFiles();
        setState(() {
          loading = false;
        });
      }
      if (widget.login) {
        Navigator.of(context).pop();
      }
    }
  }

  String? getUrlAtIndex(int index) {
    switch (index) {
      case 0:
        return diplomeName;
      case 1:
        return CvName;
      case 2:
        return assuranceName;
      case 3:
        return licenseRemplacementName;
      case 4:
        return CarteOrdre;
      case 5:
        return attestationForcomedName;

      case 6:
        return ConeBeam;
      case 7:
        return CertificatEchographies;
      default:
        return null; // Return null for out of range index
    }
  }

  String? getUrlAtIndexU(int index) {
    switch (index) {
      case 0:
        return diplomeNameU;

      case 1:
        return CvNameU;
      case 2:
        return assuranceNameU;
      case 3:
        return licenseRemplacementNameU;
      case 4:
        return CarteOrdreUrl;

      case 5:
        return attestationForcomedNameU;
      case 6:
        return ConeBeamurl;
      case 7:
        return CertificatEchographiesUrl;
      default:
        return null; // Return null for out of range index
    }
  }
}

class Document {
  final String name;
  final String url;
  final int size;
  final String mimeType;
  final DateTime createdAt;

  Document({
    required this.name,
    required this.url,
    required this.size,
    required this.mimeType,
    required this.createdAt,
  });

  factory Document.fromJson(Map<String, dynamic> json) {
    return Document(
      name: json['name'],
      url: json['url'],
      size: json['size'],
      mimeType: json['mime_type'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
