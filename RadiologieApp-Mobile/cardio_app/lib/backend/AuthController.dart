import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:radiologieapp/backend/localdata.dart';
import 'package:radiologieapp/config/Constent/Varaibales.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthController {
  Future<String> SignUp({
    required String email,
    required String password,
    required String passwordConfirmation,
    required String role,
    required String nom,
    required String prenom,
    required String dateNaissance,
    required String specialite,
    required String telephone,
    required String adresse,
    required String ville,
    required String codePostal,
    required String Modalite,
    required String RPPS,
    required String Logiciel,
    required String structure,
    required String URSSAF,
    required String MedcinScocite,
    required String Siret,
    required String Exemen,
    required String URSSAFtext,
  }) async {
    print(telephone);
    try {
      final body = jsonEncode({
        "email": email,
        "password": password,
        "password_confirmation": passwordConfirmation,
        "Role": role,
        "nom": nom,
        "prenom": prenom,
        "DateNaissance": dateNaissance,
        "Specialite": specialite,
        "telephone": telephone.toString(),
        "adresse": adresse,
        "Ville": ville,
        "CodePostal": codePostal,
        "Modalite": Modalite,
        "RPPS": RPPS, //Or ADELI
        "Logiciel": Logiciel,
        "Structure": structure,
        "URSAAF": URSSAFtext,
        "Type": MedcinScocite,
        "Siret": Siret,
        "N_URSAAF": URSSAF,
        "ExamenNonEffectue": Exemen,
      });

      print('Request Body:');
      jsonDecode(body).forEach((key, value) {
        print('$key: $value');
      });
      final response = await http.post(
        Uri.parse("$apiurl/Auth/Register"),
        headers: {'Content-Type': 'application/json'},
        body: body,
      );
      print('Response Body:');
      print(response.body);

      if (jsonDecode(response.body.toString())['status'].toString() == "true") {
        await localdata()
            .storeDataInSharedPreferences(response.body.toString());
        /*  final responseData = json.decode(response.body);
        //   final List<dynamic>? mediaList = responseData['user']['media'];
        String imageUrl =
            "https://i.pinimg.com/736x/c0/27/be/c027bec07c2dc08b9df60921dfd539bd.jpg";

        /*  if (mediaList != null && mediaList.isNotEmpty) {
          for (final media in mediaList) {
            if (media['collection_name'] == 'photo') {
              imageUrl = media['original_url'];
              break;
            }
          }
        }*/

        print("imageUrl");
        print(imageUrl);
        String? token = responseData['token'];
        // String? googleId2 = responseData['user']['google_id'];
        String? name = responseData['user']['name'];
        String? Role = responseData['user']['roles'][0]['name'];
        String? phone = responseData['user']['phone'];
        String? email = responseData['user']['email'];
        String? Specialite = responseData['user']['Specialite'];
        String? ID = responseData['user']['id'].toString();

        String enabaled = "";

        print('Name: $name');
        print('Phone: $phone');
        print('Email: $email');
        print('ID: $ID');
        print("rrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrr");
        print(enabaled);
        final prefs = await SharedPreferences.getInstance();
        await prefs.clear();
        prefs.setString('token', token ?? '');

        prefs.setString('profile', imageUrl);

        prefs.setString('phone', phone ?? '');
        prefs.setString('name', name ?? '');
        prefs.setString('email', email ?? '');
        prefs.setString('Specialite', Specialite?.toString() ?? '');
        prefs.setString('user_id', ID);
        prefs.setString('Role', Role ?? '');
*/
        return "ok";
      } else {
        return jsonDecode(response.body.toString())['Message'];
      }
      return "error";
    } catch (e) {
      print('Error: $e');
      return e.toString();
    }
  }

  Future<String> UpdateProfile({
    required String email,
    required String role,
    required String nom,
    required String prenom,
    required String dateNaissance,
    required String specialite,
    required String telephone,
    required String adresse,
    required String ville,
    required String codePostal,
    required String Modalite,
    required String RPPS,
    required String Logiciel,
    required String image,
    required String SIRET,
    required String IBAN,
    required String Phone,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    String userid = prefs.getString(
          'user_id',
        ) ??
        '';
    print(telephone);
    try {
      final body = jsonEncode({
        "email": email,

        "Role": role,
        "name": nom,
        "prenom": prenom,
        "DateNaissance": dateNaissance,
        "Specialite": specialite,
        "telephone": telephone.toString(),
        "Ville": ville,
        "CodePostal": codePostal,
        "Modalite": Modalite,
        "RPPS": RPPS, //Or ADELI
        "Logiciel": Logiciel,
        "image": image,

        "SIRET": SIRET,
        "IBAN": IBAN,

        "address": adresse,
        "codePostal": codePostal,
        "phone": Phone,
      });
      print('Request Body:');
      jsonDecode(body).forEach((key, value) {
        print('$key: $value');
      });
      final response = await http.post(
        Uri.parse("$apiurl/User/UpdateProfile/$userid"),
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      print('Request Body:');
      jsonDecode(body).forEach((key, value) {
        print('$key: $value');
      });

      print('Response Body:');
      jsonDecode(response.body.toString()).forEach((key, value) {
        print('$key: $value');
      });
      print("********************");
      print(jsonDecode(response.body.toString())['status'].toString());
      if (jsonDecode(response.body.toString())['message'].toString() ==
          "Profile updated successfully") {
        await localdata()
            .storeDataInSharedPreferences(response.body.toString());
        /* final responseData = json.decode(response.body);
        //   final List<dynamic>? mediaList = responseData['user']['media'];
        String imageUrl =
            "https://i.pinimg.com/736x/c0/27/be/c027bec07c2dc08b9df60921dfd539bd.jpg";

        /*  if (mediaList != null && mediaList.isNotEmpty) {
          for (final media in mediaList) {
            if (media['collection_name'] == 'photo') {
              imageUrl = media['original_url'];
              break;
            }
          }
        }*/

        print("imageUrl");
        print(imageUrl);
        String? token = responseData['token'];
        // String? googleId2 = responseData['user']['google_id'];
        String? name = responseData['user']['name'];
        String? Role = responseData['user']['roles'][0]['name'];
        String? phone = responseData['user']['phone'];
        String? email = responseData['user']['email'];
        String? Specialite = responseData['user']['Specialite'];
        String? ID = responseData['user']['id'].toString();

        String enabaled = "";

        print('Name: $name');
        print('Phone: $phone');
        print('Email: $email');
        print('ID: $ID');
        print("rrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrr");
        print(enabaled);
        final prefs = await SharedPreferences.getInstance();
        await prefs.clear();
        prefs.setString('token', token ?? '');

        prefs.setString('profile', imageUrl);

        prefs.setString('phone', phone ?? '');
        prefs.setString('name', name ?? '');
        prefs.setString('email', email ?? '');
        prefs.setString('Specialite', Specialite?.toString() ?? '');
        prefs.setString('user_id', ID);
        prefs.setString('Role', Role ?? '');
*/
        return "ok";
      } else {
        return jsonDecode(response.body.toString())['Message'];
      }
      return "ll";
    } catch (e) {
      print('Error: $e');
      return e.toString();
    }
  }

  Future<String> LogIn({
    required String email,
    required String password,
    required String specialite,
    required String role,
  }) async {
    try {
      final body = jsonEncode({
        "email": email,
        "password": password,
        "Role": role,
        "Specialite": specialite,
      });

      final response = await http.post(
        Uri.parse("$apiurl/Auth/Login"),
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      print('Request Body:');
      jsonDecode(body).forEach((key, value) {
        print('$key: $value');
      });

      print('Response Body:');
      print(response.body);

      if (jsonDecode(response.body.toString())['message'].toString() ==
          "Login Successful !!") {
        await localdata()
            .storeDataInSharedPreferences(response.body.toString());

        return "ok";
      } else {
        return jsonDecode(response.body.toString())['error'];
      }
    } catch (e) {
      print('Error: $e');
      return e.toString();
    }
  }

  Future<String> ChangePassword({
    required String password,
    required String Confirm,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    String email = prefs.getString(
          'email',
        ) ??
        '';
    try {
      final body = jsonEncode(
          {"email": email, "password": password, "ConfirmPassword": Confirm});
      print('Request Body:');
      jsonDecode(body).forEach((key, value) {
        print('$key: $value');
      });
      final response = await http.post(
        Uri.parse("$apiurl/Auth/ResetPassword"),
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      print('Request Body:');
      jsonDecode(body).forEach((key, value) {
        print('$key: $value');
      });

      print('Response Body:');
      print(response.body);

      if (jsonDecode(response.body.toString())['status'].toString() == "true") {
        // localdata().storeDataInSharedPreferences(response.body.toString());

        return "ok";
      } else {
        return jsonDecode(response.body.toString())['Message'];
      }
      return "ok";
    } catch (e) {
      print('Error: $e');
      return e.toString();
    }
  }

  Future<String> DeleteUser() async {
    final prefs = await SharedPreferences.getInstance();
    String userid = prefs.getString(
          'user_id',
        ) ??
        '';
    try {
      final response = await http.post(
        Uri.parse("$apiurl/User/DeleteUser/$userid"),
      );

      print('Response Body:');
      print(response.body);

      if (jsonDecode(response.body.toString())['status'].toString() == "true") {
        // localdata().storeDataInSharedPreferences(response.body.toString());

        return "ok";
      } else {
        return jsonDecode(response.body.toString())['Message'];
      }
      return "ok";
    } catch (e) {
      print('Error: $e');
      return e.toString();
    }
  }
}
