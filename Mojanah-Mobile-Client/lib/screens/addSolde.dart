import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:mojanah/backend/handlers/ProfileHandler.dart';
import 'package:mojanah/backend/handlers/TranslationFile.dart';
import 'package:mojanah/theme/app_colors.dart';
import 'package:mojanah/theme/btn_styles.dart';
import 'package:mojanah/theme/font_sizes.dart';
import 'package:mojanah/theme/input_styles.dart';
import 'package:mojanah/utils/constants/variables.dart';
import 'package:mojanah/widgets/pop_app_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class AjouterSolde extends StatefulWidget {
  const AjouterSolde({Key? key}) : super(key: key);

  @override
  _AjouterSoldeState createState() => _AjouterSoldeState();
}

class _AjouterSoldeState extends State<AjouterSolde> {
  final TextEditingController _budgetName = TextEditingController();
  bool show = false;
  final bool _isLoading = false;
  String solde = '0';

  @override
  void initState() {
    super.initState();
    _loadLanguage();
    fetchSavedUserData();
  }

  Future<void> fetchSavedUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      solde = prefs.getString('solde') ?? '0';
    });
  }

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.white,
        appBar: PopAppBar(
            title: translate('Ajouter a votre solde'),
            color: AppColors.primaryGreenDark),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            height: MediaQuery.of(context).size.height - 150,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      translate('Votre solde: '),
                      style: const TextStyle(
                        fontSize: FontSizes.large,
                        color: AppColors.primaryGreenDark,
                      ),
                    ),
                    Text(
                      '$solde MAD',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: FontSizes.large,
                        color: AppColors.primaryGreenDark,
                      ),
                    ),
                    const SizedBox(width: 5),
                    const Icon(
                      Icons.monetization_on, // Choose the appropriate icon
                      color: AppColors.primaryGreenDark,
                      size: 25,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  keyboardType: TextInputType.number,
                  decoration: InputStyles.secondaryInputOutlineDecoration(
                    hintText: translate('Valeur a ajouter en Dh'),
                    prefixIcon: Icons.money_off,
                  ),
                  controller: _budgetName,
                ),
                const SizedBox(height: 32),
                /*  if (!show)
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        show = true;
                      });
                    },
                    child: Container(
                      width: 200,
                      height: 100,
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.primaryGreenDark.withOpacity(0.5),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add, color: AppColors.primaryGreenDark),
                          SizedBox(width: 8),
                          Text(
                            translate('Ajouter une carte'),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryGreenDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (show)
                  Column(
                    children: [
                      Text(
                        translate('Numéro de carte'),
                        style: TextStyle(
                          fontSize: FontSizes.large,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      TextFormField(
                        decoration: InputStyles.secondaryInputOutlineDecoration(
                          hintText: '1234 5678 9101 1121',
                          prefixIcon: Icons.credit_card,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  translate('Date d\'expiration'),
                                  style: TextStyle(
                                    fontSize: FontSizes.large,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                TextFormField(
                                  decoration: InputStyles
                                      .secondaryInputOutlineDecoration(
                                    hintText: 'MM/YY',
                                    prefixIcon: Icons.calendar_today,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'CVV',
                                  style: TextStyle(
                                    fontSize: FontSizes.large,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                TextFormField(
                                  decoration: InputStyles
                                      .secondaryInputOutlineDecoration(
                                    hintText: '123',
                                    prefixIcon: Icons.lock,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        translate('Nom du titulaire'),
                        style: TextStyle(
                          fontSize: FontSizes.large,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      TextFormField(
                        decoration: InputStyles.secondaryInputOutlineDecoration(
                          hintText: 'John Doe',
                          prefixIcon: Icons.person,
                        ),
                      ),
                    ],
                  ),
                SizedBox(
                  height: 50,
                ),*/
                Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          SharedPreferences prefs =
                              await SharedPreferences.getInstance();
                          String? name = prefs.getString('name');
                          String? phone = prefs.getString('phone');
                          String? email = prefs.getString('email')?.trim();
                          final url = Uri.parse('$apiurl/cmiPayment');

                          print("lalalallalallalalal$email");
                          final Map<String, dynamic> requestBody = {
                            'name': name,
                            'phone': phone,
                            'amount': _budgetName.text,
                            'email': email,
                            'facture': generateRandomString(),
                          };

                          try {
                            // Make the POST request
                            final response = await http.post(
                              url,
                              headers: {
                                'Content-Type': 'application/json',
                              },
                              body: jsonEncode(requestBody),
                            );

                            // Check the response status code
                            if (response.statusCode == 200) {
                              // The request was successful, navigate to WebViewPage
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => WebViewPage(
                                      htmlContent: jsonDecode(
                                              jsonDecode(response.body)['link']
                                                  .toString())['redirect_url']
                                          .toString(),
                                      fuction: () async {
                                        String solde = await ProfileHandler()
                                            .update_solde(_budgetName.text);
                                        showDialog(
                                          context: context,
                                          barrierDismissible: false,
                                          builder: (BuildContext context) {
                                            return Dialog(
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(
                                                    20.0), // Set border radius here
                                              ),
                                              child: Container(
                                                padding: const EdgeInsets.all(20.0),
                                                child: Column(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Image.asset(
                                                        'assets/images/icons/coins-finance-capital-gold-income-flat-color-icon-free-vector-Photoroom.png-Photoroom (1).png',
                                                        width: 100),
                                                    const SizedBox(height: 20.0),
                                                    Text(
                                                      translate(
                                                          'Solde ajouté avec succès'),
                                                      style: const TextStyle(
                                                        fontSize: 18.0,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 5.0),
                                                    Text(
                                                      translate(
                                                              'Solde actuel :') +
                                                          solde,
                                                      style: const TextStyle(
                                                        fontSize: 14.0,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 20.0),
                                                    ElevatedButton(
                                                      onPressed: () {
                                                        Navigator.pop(context);
                                                        Navigator.pop(context);
                                                        Navigator.pop(context);
                                                      },
                                                      child: const Text('OK'),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            );
                                          },
                                        );
                                      }),
                                ),
                              );
                              print(
                                  'Payment request was successful: ${response.body}');
                            } else {
                              // The request failed
                              print(
                                  'Failed to process payment: ${response.statusCode}');
                              print('Response body: ${response.body}');
                            }
                          } catch (error) {
                            // Handle any errors that occurred during the request
                            print('Error occurred: $error');
                          }
                        },
                        style: BtnStyles.primaryBtn(),
                        child: _isLoading
                            ? const CircularProgressIndicator(
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(Colors.white),
                              )
                            : Text(
                                translate('Ajouter le solde'),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    // text about adding a card
                    Text(
                      translate('Tous les paiements sont sécurisés et cryptés'),
                      style: const TextStyle(
                        fontSize: FontSizes.small,
                        color: Colors.grey,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ));
  }

  String generateRandomString() {
    const characters =
        'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = Random();
    final result = StringBuffer();
    for (int i = 0; i < 6; i++) {
      result.write(characters[random.nextInt(characters.length)]);
    }
    return result.toString();
  }
}

class WebViewPage extends StatefulWidget {
  final String htmlContent;

  // Add the function parameter
  final Function fuction;

  const WebViewPage({super.key, required this.htmlContent, required this.fuction});

  @override
  _WebViewPageState createState() => _WebViewPageState();
}

class _WebViewPageState extends State<WebViewPage> {
  late InAppWebViewController _webViewController;
  late Timer _timer;
  bool _wordFound = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      _searchForWord();
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _searchForWord() async {
    // Execute JavaScript code to get the entire HTML content
    String htmlContent = await _webViewController.evaluateJavascript(
        source: 'document.documentElement.outerHTML');

    // Call custom function to search for the word
    bool wordFound =
        _searchWordInHtml(htmlContent, "Reçu d’autorisation de paiement");
    setState(() {
      _wordFound = wordFound;
    });
    }

  bool _searchWordInHtml(String htmlContent, String word) {
    // Implement your custom search logic here
    return htmlContent.contains(word);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primaryGreenDark,
        title: const Text('Payment'),
        automaticallyImplyLeading: false, // Remove back button
      ),
      body: Stack(
        children: [
          InAppWebView(
            initialData: InAppWebViewInitialData(data: widget.htmlContent),
            initialOptions: InAppWebViewGroupOptions(
              crossPlatform: InAppWebViewOptions(
                javaScriptEnabled: true,
              ),
            ),
            onWebViewCreated: (controller) {
              _webViewController = controller;
            },
          ),
          if (_wordFound)
            Positioned(
              top: 20,
              right: 20,
              child: FloatingActionButton(
                onPressed: () async {
                  widget.fuction();
                },
                child: const Icon(Icons.check),
              ),
            ),
        ],
      ),
    );
  }
}
