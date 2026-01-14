import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:card_swiper/card_swiper.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spa_app/Models/Drawer.dart';
import 'package:spa_app/Models/service.dart';
import 'package:spa_app/Models/place_list.dart';
import 'package:spa_app/Models/services_view.dart';
import 'package:spa_app/page_transltion/drawer_tr.dart';
import 'package:spa_app/page_transltion/home_tr.dart';
import 'package:spa_app/screens/List_salon.dart';
import 'package:spa_app/screens/search_map.dart';
import 'package:spa_app/screens/services_list.dart';
import 'package:http/http.dart' as http;

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool isListVisible = true;
  late AnimationController _controller;
  late Animation<double> _animation;
  bool isListVisible2 = true;
  late AnimationController _controller2;
  late Animation<double> _animation2;
  bool isSearchVisible = false;

  List<String> selectedOptions = [];
  List<String> images = ["", "", ""];
  List<String> titles = ["", "", ""];
  List<String> buttons = ["", "", ""];

  // List of options with labels and icons
  List<Map<String, dynamic>> options = [];
  List<Map<String, dynamic>> updatedOptions = [];
  List<PLaces2> placeses = [];
  List<PLaces2> Recomanded = [];
  List<PLaces2> All_services = [];
  TextEditingController controller = TextEditingController();
  final List<Session> recentSessions = [
    Session(
      icon: const Icon(
        Icons.event,
        color: Color.fromARGB(255, 17, 114, 193),
      ),
      date: '2023-11-20',
      object: 'Veterinary Conference',
      city: 'Casablanca',
    ),
    Session(
      icon: const Icon(
        Icons.event,
        color: Color.fromARGB(255, 17, 114, 193),
      ),
      date: '2023-11-18',
      object: 'Pet Care Workshop',
      city: 'Casablanca',
    ),
    Session(
      icon: const Icon(
        Icons.event,
        color: Color.fromARGB(255, 17, 114, 193),
      ),
      date: '2023-11-18',
      object: 'Pet Care Workshop',
      city: 'Casablanca',
    ),
  ];
  final List<Doctor> doctors = [
    Doctor(
      name: 'Dr. Soumia El Hajji',
      Tel: '06 57 27 88 70',
      imageUrl: 'https://example.com/images/doctor-soumia-el-hajji.jpg',
    ),
    Doctor(
      name: 'Dr. John Smith',
      Tel: '06 57 27 88 70',
      imageUrl: 'https://example.com/images/doctor-john-smith.jpg',
    ),
    Doctor(
      name: 'Dr. Jane Doe',
      Tel: '06 57 27 88 70',
      imageUrl: 'https://example.com/images/doctor-jane-doe.jpg',
    ),
  ];
  final List<Map<String, String>> products = [
    {
      'title': 'E-Santé vétérinaire',
      'description': 'Solution unique pour demarrer une réunion vétérinaire',
      'imagePath': 'Assets/images/bg-accui-01 1.png',
    },
    // Add more products as needed
  ];
  final List<Service> services = [];

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  Future<void> _fetchAndStoreSalons() async {
    List<String> imageUrls = [];
    List<String> titless = [];
    List<String> buttonss = [];

    try {
      final response = await http.get(
        Uri.parse('https://app.spabooking.pro/api/getSlides'),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);

        if (data['status'] == true && data['slides'] != null) {
          List<dynamic> slides = data['slides'];

          for (var slide in slides) {
            List<dynamic> mediaList = slide['media'];
            titless.add(slide["title"]);
            buttonss.add(slide["title_button"]);
            for (var media in mediaList) {
              String imageUrl = media['original_url'].toString();
              imageUrls.add(imageUrl);
            }
          }
          setState(() {
            images = imageUrls;
            titles = titless;
            buttons = buttonss;
          });
        } else {
          print('Error 4 : Invalid response structure');
        }
      } else {
        print('Error: ${response.statusCode}');
      }
    } catch (error) {
      print('Error: $error');
    }

    try {
      final response = await http.get(
        Uri.parse('https://app.spabooking.pro/api/getSalons'),
        headers: {
          "page": "1",
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);

        if (data['status'] == true && data['salons'] != null) {
          List<dynamic> salons = data['salons'];

// Sort salons by creation date
          salons.sort((a, b) {
            DateTime dateA = DateTime.parse(a['created_at']);
            DateTime dateB = DateTime.parse(b['created_at']);
            return dateB.compareTo(dateA); // Sort in descending order
          });

          List<PLaces2> latestPlaces = salons
              .map((salon) {
                // Check if 'media' is present and not empty
                List<dynamic> mediaList = salon['media'] as List<dynamic>;
                String mainImage =
                    mediaList.isNotEmpty ? mediaList[0]['original_url'] : '';

                // Extract all side images from 'original_url' in 'media'
                List<String> sideImages = mediaList
                    .map((media) => media['original_url'].toString())
                    .toList();

                String stars = (salon['reviews'] != null &&
                        salon['reviews']['average_rating'] != null)
                    ? salon['reviews']['average_rating'].toString()
                    : "0.0";

                // Convert salon data to PLaces2 format
                return PLaces2(
                  Price: "0",
                  name: salon['name'].toString(),
                  id: salon['id'],
                  mainImage: mainImage,
                  sideImages: sideImages,
                  location: salon['city'].toString(),
                  stars: double.parse(stars),
                  type: salon['genre'].toString(),
                );
              })
              .toList()
              .take(8)
              .toList();

          setState(() {
            placeses = latestPlaces;
          });

// Optionally, you can print or use the latest placeses
        } else {
          print('Error 5 : Invalid response structure');
        }
      } else {
        print('Error: ${response.statusCode}');
      }
    } catch (error) {
      print('Error: $error');
    }
    try {
      final response = await http.get(
          Uri.parse('https://app.spabooking.pro/api/getRecommendedSalons'));

      if (response.statusCode == 200) {
        Map<String, dynamic> data = json.decode(response.body);

        if (data['status'] == true && data['recommended_salons'] != null) {
          List<dynamic> salons = data['recommended_salons'];
          //  print('Stops here... ' + salons.toString());

          List<PLaces2> latestPlaces = salons
              .map((salon) {
                List<dynamic> mediaList = salon['media'] as List<dynamic>;

                String mainImage =
                    mediaList.isNotEmpty ? mediaList[0]['original_url'] : '';

                // Extract all side images from 'original_url' in 'media'
                List<String> sideImages = mediaList
                    .where((media) => media['original_url'] != null)
                    .map((media) => media['original_url'].toString())
                    .toList();

                String stars = (salon['reviews'] != null &&
                        salon['reviews']['average_rating'] != null)
                    ? salon['reviews']['average_rating'].toString()
                    : "0.0";

                // Convert salon data to PLaces2 format
                return PLaces2(
                  Price: "0",
                  name: salon['name'],
                  id: salon['id'],
                  mainImage: mainImage,
                  sideImages: sideImages,
                  location: salon['city'],
                  stars: double.parse(stars),
                  type: salon['genre'],
                );
              })
              .toList()
              .take(8)
              .toList();

          setState(() {
            Recomanded = latestPlaces;
          });

          // Optionally, you can print or use the latest places
        } else {
          print('Error  33 : Invalid response structure');
        }
      } else {
        print('Error 2: ${response.statusCode}');
      }
    } catch (error) {
      print('Error 3: $error');
    }
    await fetchCategories();
    /* try {
      final response = await http
          .get(Uri.parse('https://app.spabooking.pro/api/getServices'));

      if (response.statusCode == 200) {
        Map<String, dynamic> data = json.decode(response.body);

        if (data['status'] == true && data['services'] != null) {
          List<dynamic> salons = data['services'];
          //  print('Stops here... ' + salons.toString());

          List<PLaces2> latestPlaces = salons
              .map((salon) {
                List<dynamic> mediaList = salon['media'] as List<dynamic>;

                String mainImage =
                    mediaList.isNotEmpty ? mediaList[0]['original_url'] : '';

                // Extract all side images from 'original_url' in 'media'
                List<String> sideImages = mediaList
                    .where((media) => media['original_url'] != null)
                    .map((media) => media['original_url'].toString())
                    .toList();

                // Convert salon data to PLaces2 format
                return PLaces2(
                  name: salon['name'],
                  id: salon['id'],
                  mainImage: mainImage,
                  sideImages: sideImages,
                  location: salon['city'],
                  stars: salon['price'],
                  type: salon['duration'],
                );
              })
              .toList()
              .take(8)
              .toList();

          setState(() {
            All_services = latestPlaces;
          });

          // Optionally, you can print or use the latest places
          print('Latest 8 places: $latestPlaces');
        } else {
          print('Error: Invalid response structure');
        }
      } else {
        print('Error 2: ${response.statusCode}');
      }
    } catch (error) {
      print('Error 3: $error');
    }*/
    setState(() {});
  }

  Future<List<PLaces2>?> finilize(int id) async {
    List<PLaces2>? services = await getServicesByCategoryId(id);

    if (services != null) {
      // Iterate through the list of services
      for (PLaces2 service in services) {
        try {
          final response = await http.get(
            Uri.parse(
                'https://app.spabooking.pro/api/getServiceById/${service.id}'),
          );

          if (response.statusCode == 200) {
            final Map<String, dynamic> serviceData = json.decode(response.body);

            service.mainImage = serviceData['service']['image'];

            List<dynamic>? mediaList = serviceData['service']['media'];

            if (mediaList != null) {
              // Filter out null original URLs and extract side images
              List<String> sideImages = mediaList
                  .where((media) => media['original_url'] != null)
                  .map((media) => media['original_url'].toString())
                  .toList();

              service.sideImages = sideImages;
            } else {
              // Handle the case where mediaList is null
              print('Error: Media list is null');
            }
          }
        } catch (error) {
          print('Error fetching service details 2: $error');
        }
      }

      // Return the updated list of services
      return services;
    }

    return null;
  }

  Future<List<PLaces2>?> getServicesByCategoryId(int categoryId) async {
    try {
      final response = await http.get(
        Uri.parse(
            'https://app.spabooking.pro/api/getServicesByCategoryId/$categoryId'),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);

        if (data['status'] == true && data['services'] != null) {
          List<dynamic> servicesData = data['services'];
          List<PLaces2> latestPlaces = servicesData.map((service) {
            return PLaces2(
              name: service['name'],
              id: service['id'],
              mainImage: "",
              sideImages: [],
              location: service['duration'],
              stars: 0,
              Price: service['price'],
              type: service['genre'],
            );
          }).toList();

          return latestPlaces;
        } else {
          print('Error 2 : Invalid response structure');
        }
      } else {
        print('Error mmm : ${response.statusCode} $categoryId');
        print('Error mmm : ${response.body} ');
      }
    } catch (error) {
      print('Error: $error');
      // Throw an exception or handle the error appropriately
    }
    return null;
  }

  /* Future<List<PLaces2>?> getServicesByCategoryId(int categoryId) async {
    try {
      final response = await http.get(
        Uri.parse(
            'https://app.spabooking.pro/api/getServicesByCategoryId/$categoryId'),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);

        if (data['status'] == true && data['services'] != null) {
          Map<String, dynamic> serviceData = data['services'];
          List<PLaces2> latestPlaces = [serviceData].map((salon) {
            List<dynamic> mediaList = salon['media'] as List<dynamic>;
            String mainImage =
                mediaList.isNotEmpty ? mediaList[0]['original_url'] : '';
            List<String> sideImages = mediaList
                .map((media) => media['original_url'].toString())
                .toList();
            print(salon['id']);
            return PLaces2(
              name: salon['name'],
              id: salon['id'],
              mainImage: salon['image'],
              sideImages: sideImages,
              location: salon['duration'],
              stars: 0,
              type: salon['genre'],
            );
          }).toList();

          return latestPlaces;
        } else {
          print('Error: Invalid response structure rrrrrrrrrrrrrrrr');
        }
      } else {
        print('Error: ${response.statusCode}');
      }
    } catch (error) {
      print('Error: $error');
    }
    return null;
  }
*/
  Future<void> fetchCategories() async {
    try {
      final response = await http
          .get(Uri.parse('https://app.spabooking.pro/api/getCategories'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);

        if (data['status'] == true && data['categories'] != null) {
          List<dynamic> categoryList = data['categories'];

          for (var category in categoryList) {
            String iconUrl = category['media'].isNotEmpty
                ? category['media'][0]['original_url']
                : 'Default Icon URL';

            Map<String, dynamic> categoryOption = {
              'id': category['id'],
              'label': category['name'],
              'icon': iconUrl,
              'services': [],
            };

            updatedOptions.add(categoryOption);
          }

          // Update the 'options' field with categories
          setState(() {
            options = updatedOptions;
          });

          // Fetch services for each category
          await fetchServicesForCategories();
        } else {
          print('Error 1 : Invalid response structure');
        }
      } else {
        print('Error: ${response.statusCode}');
      }
    } catch (error) {
      print('Error fetching categories: $error');
    }
  }

  Future<void> fetchServicesForCategories() async {
    List<Map<String, dynamic>> updatedOptionsCopy = List.from(updatedOptions);

    for (var categoryOption in updatedOptionsCopy) {
      try {
        // Fetch services for the current category
        List<PLaces2>? services = await finilize(categoryOption['id']);

        // Print the price of each service

        // Update the 'services' field in the option
        List<Map<String, dynamic>> servicesJson = services?.map((service) {
              return {
                'name': service.name,
                'id': service.id,
                'mainImage': service.mainImage,
                'sideImages': service.sideImages,
                'location': service.location,
                'stars': service.stars,
                'type': service.type,
                'price': service.Price,
                // Add other properties as needed
              };
            }).toList() ??
            [];

        // Find the category in updatedOptions and update its 'services' field
        int index = updatedOptions
            .indexWhere((element) => element['id'] == categoryOption['id']);
        if (index != -1) {
          updatedOptions[index]['services'] = servicesJson;
          setState(() {
            options = updatedOptions;
          });
        }
      } catch (error) {
        print('Error fetching services for category: $error');
      }
    }
  }

  late SharedPreferences _prefs;
  String selectedLanguage = '';
  Future<void> _loadLanguage() async {
    _prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';
    });
  }

  Future<void> _saveLanguage(String language) async {
    setState(() {
      selectedLanguage = language;
    });
    await _prefs.setString('selectedLanguage', language);
  }

  String translate(String key, Map<String, String> translationMap) {
    return translationMap[key] ?? key;
  }

  @override
  void initState() {
    super.initState();
    _loadLanguage();

    _fetchAndStoreSalons();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    int crossAxisCount = calculateCrossAxisCount(context);

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 2,
        title: Center(
          child: Image.asset(
            "Assets/1-removebg-preview.png",
            height: 30,
            color: const Color(0xFFD91B5B),
          ),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.menu,
            color: Color(0xFFD91B5B),
          ),
          onPressed: () {
            _scaffoldKey.currentState?.openDrawer();
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.map,
              color: Color(0xFFD91B5B),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => MyMap()),
              );
            },
          ),
        ],
        iconTheme: const IconThemeData(color: Color(0xFFD91B5B)),
      ),
      drawer: CustomDrawer(
          currentPage: selectedLanguage == "English"
              ? translate('Accueil', drawer_English)
              : selectedLanguage == "Arabic"
                  ? translate('Accueil', drawer_Arabic)
                  : 'Accueil'),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Color(0xFFD91B5B),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(20.0),
                    bottomRight: Radius.circular(20.0),
                  ),
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    SizedBox(
                      height: size.height * 0.2,
                      width: size.width * 0.9,
                      child: Swiper(
                        itemBuilder: (BuildContext context, int index) {
                          return SCrol(context)[index];
                        },
                        itemCount: 3,
                        pagination: const SwiperPagination(
                          builder: DotSwiperPaginationBuilder(
                            color: Color.fromARGB(
                                255, 228, 161, 183), // Set inactive dot color
                            activeColor: Color(
                                0xFFD91B5B), // Set active dot color to pink
                            activeSize: 10.0,
                            size: 8.0,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 40,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: List.generate(
                          options.length,
                          (index) => Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 8.0),
                            child: ChoiceChip(
                              label: Text(
                                options[index]['label'],
                                style: TextStyle(
                                  color: !selectedOptions
                                          .contains(options[index]['label'])
                                      ? Colors.black
                                      : Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              selected: selectedOptions
                                  .contains(options[index]['label']),
                              onSelected: (bool selected) {
                                setState(() {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => FilteredGridPage(
                                        Cat_Id: options[index]['id'].toString(),
                                        title: options[index]['label'],
                                      ),
                                    ),
                                  );
                                });
                              },
                              avatar: CircleAvatar(
                                radius: 20.0,
                                backgroundColor: !selectedOptions
                                        .contains(options[index]['label'])
                                    ? Colors.transparent
                                    : Colors.transparent,
                                child: FractionallySizedBox(
                                  widthFactor: 0.7,
                                  heightFactor: 0.7,
                                  child: Image.network(
                                    options[index]['icon'],
                                    color: selectedOptions
                                            .contains(options[index]['label'])
                                        ? Colors.white
                                        : Colors.pink,
                                  ),
                                ),
                              ),
                              elevation: !selectedOptions
                                      .contains(options[index]['label'])
                                  ? 4.0
                                  : 0.0,
                              backgroundColor: selectedOptions
                                      .contains(options[index]['label'])
                                  ? const Color(0xFFD91B5B)
                                  : Colors.white,
                              selectedColor: const Color(0xFFD91B5B),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8.0),
                                side: const BorderSide(
                                  color: Color(0xFFD91B5B),
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: size.width * 0.9,
                      height: 60,
                      child: TextField(
                        style: const TextStyle(color: Color(0xFFD91B5B)),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.white,
                          hintText: selectedLanguage == "English"
                              ? translate('Recherche...', home_English)
                              : selectedLanguage == "Arabic"
                                  ? translate('Recherche...', home_Arabic)
                                  : 'Recherche...',
                          hintStyle: TextStyle(
                            color: Colors.black.withOpacity(0.6),
                          ),
                          prefixIcon: const Icon(Icons.search,
                              color: Color(0xFFD91B5B)),
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.clear,
                                color: Color(0xFFD91B5B)),
                            onPressed: () {
                              // Clear the search field
                            },
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: const BorderSide(
                                color: Colors.white, width: 2.0),
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: const BorderSide(
                                color: Colors.white, width: 1.0),
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 8.0),
                        ),
                        onChanged: (value) {
                          // Add your search logic here
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ExpandableListWidget(
                      isNew: true,
                      title: "Nouveaux",
                      places: placeses,
                    ),
                    ExpandableListWidget(
                      isNew: false,
                      title: "Recommander",
                      places: Recomanded,
                    ),
                    /*   */
                  ],
                ),
              ),
              SingleChildScrollView(
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: size.width * 0.05),
                  child: Column(
                    children: options.map((option) {
                      List<PLaces2> services =
                          (option['services'] as List<dynamic>).map((service) {
                        double price = (service['price'] is String)
                            ? double.parse(service['price'])
                            : (service['price'] is int)
                                ? (service['price'] as int).toDouble()
                                : service['price'] ?? 0.0;

                        return PLaces2(
                          name: service['name'].toString(),
                          id: service['id'],
                          mainImage: service['mainImage'],
                          sideImages: List<String>.from(service['sideImages']),
                          location: service['location'],
                          stars: double.parse(service['stars'].toString()),
                          type: service['type'],
                          Price: price.toString(),
                        );
                      }).toList();

                      return ServiceView(
                        Cat_Id: option['id'].toString(),
                        icon: option['icon'],
                        isNew: false,
                        title: option['label'],
                        places: services,
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildProductCard(BuildContext context, Map<String, String> data) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.9,
      margin: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.5),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.05,
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(15.0),
            child: Image.asset(
              data['imagePath'] ?? '',
              height: 150,
              width: 100,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data['title'] ?? '',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  data['description'] ?? '',
                  style: const TextStyle(fontSize: 12, color: Colors.black),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> SCrol(BuildContext context) {
    return [
      Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        height: MediaQuery.of(context).size.height * 0.2,
        width: MediaQuery.of(context).size.width * 0.9,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8.0),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.5),
              spreadRadius: 2,
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
          image: DecorationImage(
            image: NetworkImage(images[0]),
            fit: BoxFit.cover,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.05,
            ),
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.5,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  Text(
                    titles[0],
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      /* Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => CreateMeeting()),
                            );*/
                    },
                    style: ElevatedButton.styleFrom(
                      primary: const Color(0xFFD91B5B),
                      onPrimary: Colors.white,
                    ),
                    child: Text(buttons[0]),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.05,
            ),
          ],
        ),
      ),
      Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        height: MediaQuery.of(context).size.height * 0.2,
        width: MediaQuery.of(context).size.width * 0.9,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.0),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.5),
              spreadRadius: 2,
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
          image: DecorationImage(
            image: NetworkImage(images[1]),
            fit: BoxFit.cover,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.05,
            ),
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.5,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  Text(
                    titles[1],
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      /*    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => CreateMeeting()),
                      );*/
                    },
                    style: ElevatedButton.styleFrom(
                      primary: const Color(0xFFD91B5B),
                      onPrimary: Colors.white,
                    ),
                    child: Text(buttons[1]),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.05,
            ),
          ],
        ),
      ),
      Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        height: MediaQuery.of(context).size.height * 0.2,
        width: MediaQuery.of(context).size.width * 0.9,
        decoration: BoxDecoration(
          color: Colors.white, // Use the color #fbb321
          borderRadius: BorderRadius.circular(8.0), // Add rounded corners
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.5),
              spreadRadius: 2,
              blurRadius: 5,
              offset: const Offset(0, 3), // Add a subtle shadow for depth
            ),
          ],
          image: DecorationImage(
            image: NetworkImage(images[2]),
            fit: BoxFit.cover,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.05,
            ),
            SizedBox(
                width: MediaQuery.of(context).size.width *
                    0.5, // Set width to 50% of the screen width
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),
                    Text(
                      titles[2],
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () {
                        /*  Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => CreateMeeting()),
                              );*/
                      },
                      style: ElevatedButton.styleFrom(
                        primary: const Color(0xFFD91B5B),
                        onPrimary: Colors.white,
                      ),
                      child: Text(buttons[2]),
                    ),
                  ],
                )),
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.05,
            ),
          ],
        ),
      ),
    ];
  }

  int calculateCrossAxisCount(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    int crossAxisCount;

    if (screenWidth > 600) {
      crossAxisCount = 3; // Large screen, show 3 services in a line
    } else {
      crossAxisCount = 2; // Normal phone, show 2 services in a line
    }

    return crossAxisCount;
  }

/*
  Widget _buildList(String title, bool isNew) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: toggleListVisibility,
          child: Container(
            padding: const EdgeInsets.only(left: 16),
            child: Row(
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 24,
                    color: Colors.pink,
                  ),
                ),
                Icon(
                  isListVisible ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                  size: 30,
                  color: Colors.pink,
                ),
              ],
            ),
          ),
        ),
        SizeTransition(
          sizeFactor: _animation,
          child: Container(
            height: 275,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: placeses.length,
              itemBuilder: (context, index) {
                final place = placeses[index];
                return _buildPlaceCard(place, isNew);
              },
            ),
          ),
        ),
        SizedBox(height: 20),
        Divider(
          color: Colors.pink.withOpacity(0.5),
          thickness: 2,
          indent: 16,
          endIndent: 16,
        ),
        SizedBox(height: 10),
        Container(
          height: 275,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: placeses.length,
            itemBuilder: (context, index) {
              final place = placeses[index];
              return _buildPlaceCard(place, isNew);
            },
          ),
        ),
        SizedBox(height: 20),
        Divider(
          color:
              Colors.pink.withOpacity(0.5), // Add a pink divider with opacity
          thickness: 2,
          indent: 16,
          endIndent: 16,
        ),
      ],
    );
  }*/
}

class YourContentWidget extends StatelessWidget {
  final String content;

  const YourContentWidget({required this.content});

  @override
  Widget build(BuildContext context) {
    return Text(
      content,
      style: const TextStyle(fontSize: 18),
    );
  }
}

class Session {
  final Icon icon;
  final String date;
  final String object;
  final String city;

  Session({
    required this.icon,
    required this.date,
    required this.object,
    required this.city,
  });
}

class Doctor {
  final String name;
  final String Tel;
  final String imageUrl;

  Doctor({required this.name, required this.Tel, required this.imageUrl});
}
