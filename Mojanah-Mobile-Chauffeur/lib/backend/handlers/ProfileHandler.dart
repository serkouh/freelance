import 'dart:convert';
import 'package:chauffeur/utils/constants/variables.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class City {
  final int id;
  final String label;

  City({required this.id, required this.label});

  factory City.fromJson(Map<String, dynamic> json) {
    return City(
      id: json['id'],
      label: json['label'],
    );
  }
}

class ProfileHandler {
  List<City> cities = [];

  Future<void> fetchCities() async {
    final response = await http.get(Uri.parse('$apiurl/citys'));

    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      if (jsonData['status'] == true) {
        final List<dynamic> cityList = jsonData['City'];
        cities.clear(); // Clear existing data
        cities.addAll(cityList.map((cityJson) => City.fromJson(cityJson)));
      } else {
        throw Exception('Failed to load cities');
      }
    } else {
      throw Exception('Failed to load cities');
    }
  }

  Future<void> updateLocation(
      int cityId, String latitude, String longitude) async {
    final prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('user_id2');
    String? token = prefs.getString('token2');

    final Map<String, dynamic> data = {
      "user_id": userId,
      'city_id': cityId,
      'location': json.encode({'lat': latitude, 'long': longitude}),
    };

    final response = await http.post(
      Uri.parse('$apiurl/auth/editProfil'),
      body: json.encode(data),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    print(response.body);
    if (response.statusCode != 200) {
      throw Exception('Failed to update location');
    }
  }

  Future<void> updategeolocation(String latitude, String longitude) async {
    print("ppppppppppppppppppppppppppppppppppppppppppp");
    final prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('user_id2');
    String? token = prefs.getString('token2');

    final Map<String, dynamic> data = {
      "user_id": userId,
      'location': json.encode({'lat': latitude, 'long': longitude}),
    };

    final response = await http.post(
      Uri.parse('$apiurl/auth/editProfil'),
      body: json.encode(data),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    print("sssssssssssssssssssss8");
    print(response.body);
    if (response.statusCode != 200) {
      throw Exception('Failed to update location');
    }
  }

  Future<String> updateName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('user_id2');
    String? token = prefs.getString('token2');
    final Map<String, dynamic> data = {
      "user_id": userId,
      'username': name,
    };

    final response = await http.post(
      Uri.parse('$apiurl/auth/editProfil'),
      body: json.encode(data),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    print(response.statusCode);
    if (response.statusCode != 200) {
      return jsonDecode(response.body)['message'];
    } else {
      prefs.setString('name2', name);
      return '';
    }
  }

  Future<bool> veheculeDone() async {
    final prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('user_id2');
    String? token = prefs.getString('token2');
    final Map<String, dynamic> data = {
      "user_id": userId,
      'step_vehicule_next': 1,
    };

    final response = await http.post(
      Uri.parse('$apiurl/auth/editProfil'),
      body: json.encode(data),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    print(response.statusCode);
    if (response.statusCode != 200) {
      return false;
    } else {
      return true;
    }
  }

  Future<bool> docsDone() async {
    final prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('user_id2');
    String? token = prefs.getString('token2');
    final Map<String, dynamic> data = {
      "user_id": userId,
      'step_ducs_next': 1,
    };

    final response = await http.post(
      Uri.parse('$apiurl/auth/editProfil'),
      body: json.encode(data),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    print(response.statusCode);
    if (response.statusCode != 200) {
      return false;
    } else {
      return true;
    }
  }

  Future<String> updateEmail(String email) async {
    final prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('user_id2');
    String? token = prefs.getString('token2');
    final Map<String, dynamic> data = {
      "user_id": userId,
      'email': email,
    };

    final response = await http.post(
      Uri.parse('$apiurl/auth/editProfil'),
      body: json.encode(data),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    print(response.body);
    if (response.statusCode != 200) {
      return "Email déjà utilisé ou erroné";
    } else {
      prefs.setString('email2', email);
      return "";
    }
  }

  Future<String> updatephone(String phone) async {
    final prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('user_id2');
    String? token = prefs.getString('token2');
    final Map<String, dynamic> data = {
      "user_id": userId,
      'phone': phone.substring(1),
    };

    final response = await http.post(
      Uri.parse('$apiurl/auth/editProfil'),
      body: json.encode(data),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    print(response.statusCode);

    print(response.body);
    if (response.statusCode != 200) {
      return "Numéro de téléphone déjà utilisé.";
    } else {
      prefs.setString('phone2', phone);
      return "";
    }
  }

  Future<String> updateville(String cityId) async {
    final prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('user_id2');
    String? token = prefs.getString('token2');
    final Map<String, dynamic> data = {
      "user_id": userId,
      'city_id': cityId,
    };

    final response = await http.post(
      Uri.parse('$apiurl/auth/editProfil'),
      body: json.encode(data),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    print(response.statusCode);
    print(response.body);
    if (response.statusCode != 200) {
      return jsonDecode(response.body)['message'];
    } else {
      prefs.setString('city2', cityId);
      return "";
    }
  }

  Future<String> SendNumber(String cityId) async {
    print(cityId.substring(1));
    print(
        "-----------------------------------------------------------------------");
    final Map<String, dynamic> data = {
      "phone_number": int.parse(cityId.substring(1)),
    };

    final response = await http.post(
      Uri.parse('$apiurl/sendNumberMessage'),
      body: json.encode(data),
      headers: {
        'Content-Type': 'application/json',
      },
    );
    print(response.statusCode);
    print(response.body);
    if (response.statusCode != 200) {
      return jsonDecode(response.body)['message'];
    } else {
      return jsonDecode(response.body)['code'].toString();
    }
  }

  Future<String> VerifyNumber(
      String phone, String code, String orrigial) async {
    final Map<String, dynamic> data = {
      "phone_number": phone.substring(1),
      "code": code,
      "codeOriginal": orrigial,
      "role": "Chauffeur"
    };

    final response = await http.post(
      Uri.parse('$apiurl/checkSms'),
      body: json.encode(data),
      headers: {
        'Content-Type': 'application/json',
      },
    );
    print(data);
    print(response.body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      final responseData = json.decode(response.body);
      final List<dynamic>? mediaList = responseData['data']['user']['media'];
      String imageUrl =
          "https://i.pinimg.com/736x/c0/27/be/c027bec07c2dc08b9df60921dfd539bd.jpg";

      if (mediaList != null && mediaList.isNotEmpty) {
        for (final media in mediaList) {
          if (media['collection_name'] == 'photo') {
            imageUrl = media['original_url'];
            break;
          }
        }
      }
      print(imageUrl);
      String? token = responseData['token'];
      String ID = responseData['data']['user']['id'].toString();
      String googleId = responseData['data']['user']['google_id'] ?? '';
      String name =
          responseData['data']['user']['username'].toString() == 'null'
              ? ''
              : responseData['data']['user']['username'];
      String email = responseData['data']['user']['email'] ?? '';
      String phone = responseData['data']['user']['phone_number'] ?? '';
      String? Validated = responseData['data']['user']['valide'].toString();
      String solde = responseData['data']['user']['account']['solde'] ?? '0';
      String enabaled = "";
      if (responseData['data']['user']['enabled'] == 0) {
        return 'Erreur, veuillez utiliser un autre compte.';
      }
      if (responseData['data']['user']['role'] == "Client") {
        return 'Client';
      }
      final prefs = await SharedPreferences.getInstance();
      prefs.setString('googleId2', googleId);
      print('Google ID stored: $googleId');
      prefs.setString('profile2', imageUrl);

      prefs.setString('name2', name);
      print('Name stored: $name');

      prefs.setString('email2', email);
      print('Email stored: $email');

      prefs.setString('phone2', phone);
      print('Phone stored: $phone');

      prefs.setString('token2', token ?? '');
      print('Token stored: ${token ?? "Token not available"}');

      prefs.setString('user_id2', ID);
      print('User ID stored: $ID');
      prefs.setString('valide2', Validated);
      prefs.setString('solde2', solde);

      if (responseData['data'] != null &&
          responseData['data']['user'] != null &&
          responseData['data']['user']['vehicule_enabled'] != null &&
          responseData['data']['user']['vehicule_enabled']['category_id'] !=
              null) {
        String categoryId = responseData['data']['user']['vehicule_enabled']
                ['category_id']
            .toString();

        if (responseData['data']['user']['vehicule_enabled']['valid']
                .toString() ==
            "1") {
          enabaled =
              responseData['data']['user']['vehicule_enabled']['id'].toString();
        }
        await prefs.setString('default_car_cat', categoryId);
        print('Category ID saved successfully: $categoryId');
      } else {
        await prefs.setString('default_car_cat', "-1");
      }
      prefs.setString('default_car', enabaled);
      if (name == '' || email == '' || phone == '') {
        return 'jail';
      } else {
        return '';
      }
    } else {
      dynamic decodedBody = jsonDecode(response.body);

      // Check if the 'message' field exists
      if (decodedBody is Map && decodedBody.containsKey('message')) {
        // Return the value of the 'message' field
        return decodedBody['message'];
      } else {
        // If 'message' field doesn't exist, return the whole body as string
        return response.body;
      }
    }
  }
}
