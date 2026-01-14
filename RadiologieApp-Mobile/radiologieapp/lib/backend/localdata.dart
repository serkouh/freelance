import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class localdata {
  Future storeDataInSharedPreferences(String responseBody) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    Map<String, dynamic> responseData = jsonDecode(responseBody);
    showJson(responseData);

    if (responseData.containsKey("token")) {
      String token = responseData["token"];
      await prefs.setString("token", token);
      print("Stored token: $token");
    }

    if (responseData.containsKey("user")) {
      Map<String, dynamic> user = responseData["user"];
      String imageUrl =
          "https://icons.veryicon.com/png/o/internet--web/prejudice/user-128.png"; // Default image URL

      if (user['media'] != null && user['media'].isNotEmpty) {
        var mediaList = user['media'];

        // Loop through media items to find 'profile' collection
        for (var media in mediaList) {
          if (media != null &&
              media['original_url'] != null &&
              media['collection_name'] == "profile") {
            print("--------------------------------------" +
                media['original_url'].toString());
            imageUrl = media['original_url'];
            break; // Exit the loop once the URL is found
          }
        }
      }
      await prefs.setString("image", imageUrl);
      print("Stored image: $imageUrl");

      /* if (user.containsKey("original_url")) {
        String original_url = user["original_url"] ?? '';
        await prefs.setString("image", original_url);
        print("Stored image: $original_url");
      }*/
      if (user.containsKey("email")) {
        String email = user["email"] ?? '';
        await prefs.setString("email", email);
        print("Stored email: $email");
      }
      if (user.containsKey("name")) {
        String name = user["name"] ?? '';
        await prefs.setString("name", name);
        print("Stored name: $name");
      }
      if (user.containsKey("DateNaissance")) {
        String name = user["DateNaissance"] ?? "1999-01-01";
        await prefs.setString("DateNaissance", name);
        print("Stored DateNaissance: $name");
      }
      if (user.containsKey("prenom")) {
        String prenom = user["prenom"] ?? '';
        await prefs.setString("prenom", prenom);
        print("Stored prenom: $prenom");
      }
      if (user.containsKey("DateNaissance")) {
        String dateNaissance = user["DateNaissance"] ?? '1999-01-01';
        await prefs.setString("dateNaissance", dateNaissance);
        print("Stored dateNaissance: $dateNaissance");
      }
      if (user.containsKey("Specialite")) {
        String specialite = user["Specialite"] ?? '';
        await prefs.setString("specialite", specialite);
        print("Stored specialite: $specialite");
      }
      if (user.containsKey("phone")) {
        String phone = user["phone"] ?? '';
        await prefs.setString("phone", phone);
        print("Stored phone: $phone");
      }
      if (user.containsKey("id")) {
        String id = user["id"].toString();
        await prefs.setString("user_id", id);
        print("Stored user_id: $id");
      }
      if (user.containsKey("RPPS")) {
        String? rpps = user["RPPS"] ?? '';
        await prefs.setString("RPPS", rpps ?? '');
        print("Stored RPPS: $rpps");
      }

      if (user.containsKey("ADELI")) {
        String? adeli = user["ADELI"] ?? '';
        await prefs.setString("ADELI", adeli ?? '');
        print("Stored ADELI: $adeli");
      }

      if (user.containsKey("URSAAF")) {
        String? ursaaf = user["URSAAF"] ?? '';
        await prefs.setString("URSAAF", ursaaf ?? '');
        print("Stored URSAAF: $ursaaf");
      }

      if (user.containsKey("N_URSSAF")) {
        String? nUrssaf = user["N_URSSAF"] ?? '';
        await prefs.setString("N_URSSAF", nUrssaf ?? '');
        print("Stored N_URSSAF: $nUrssaf");
      }

      if (user.containsKey("ExamenNonEffectue")) {
        String? examenNonEffectue = user["ExamenNonEffectue"] ?? '';
        await prefs.setString("ExamenNonEffectue", examenNonEffectue ?? '');
        print("Stored ExamenNonEffectue: $examenNonEffectue");
      }

      if (user.containsKey("Logiciel")) {
        String? logiciel = user["Logiciel"] ?? '';
        await prefs.setString("Logiciel", logiciel ?? '');
        print("Stored Logiciel: $logiciel");
      }

      if (user.containsKey("Type")) {
        String? type = user["Type"] ?? '';
        await prefs.setString("Type", type ?? '');
        print("Stored Type: $type");
      }
      if (user.containsKey("Structure")) {
        String structure = user["Structure"] ?? '';
        await prefs.setString("Structure", structure);
        print("Stored Structure: $structure");
      }
      if (user.containsKey("address")) {
        String address = user["address"] ?? '';
        await prefs.setString("address", address);
        print("Stored address: $address");
      }
      if (user.containsKey("Ville")) {
        String ville = user["Ville"] ?? '';
        await prefs.setString("Ville", ville);
        print("Stored Ville: $ville");
      }
      if (user.containsKey("codePostal")) {
        String codePostal = user["codePostal"] ?? '';
        await prefs.setString("CodePostal", codePostal);
        print("Stored CodePostal: $codePostal");
      }
      if (user.containsKey("Siret")) {
        String? siret = user["Siret"] ?? '';
        await prefs.setString("Siret", siret ?? '');
        print("Stored Siret: $siret");
      }
      if (user.containsKey("Modalite")) {
        String? Modalite = user["Modalite"] ?? '';
        await prefs.setString("Modalite", Modalite ?? '');
        print("Stored Modalite: $Modalite");
      }
    }

    if (responseData.containsKey("role")) {
      List<dynamic> roles = responseData["role"];
      List<String> roleNames = roles.map((role) => role.toString()).toList();
      await prefs.setStringList("role", roleNames);
      print("Stored roles: $roleNames");
    }

    if (responseData.containsKey("status")) {
      bool status = responseData["status"];
      await prefs.setBool("status", status);
      print("Stored status: $status");
    }

    print("Data stored in SharedPreferences successfully.");
  }

  void showJson(Map<String, dynamic> json, {int indent = 0}) {
    print("api response");
    json.forEach((key, value) {
      String indentation = ' ' * indent;
      if (value is Map<String, dynamic>) {
        print('$indentation$key: {');
        showJson(value, indent: indent + 2);
        print('$indentation}');
      } else if (value is List) {
        print('$indentation$key: [');
        for (var item in value) {
          if (item is Map<String, dynamic>) {
            showJson(item, indent: indent + 2);
          } else {
            print(' ' * (indent + 2) + item.toString());
          }
        }
        print('$indentation]');
      } else {
        print('$indentation$key: $value');
      }
    });
  }

  Future<String> getTokenFromSharedPreferences() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    print("Fetched token: ${prefs.getString("token")}");

    return prefs.getString("token") ?? '';
  }

  Future<String> getImageFromSharedPreferences() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    print("Fetched image: ${prefs.getString("image")}");

    return prefs.getString("image") ??
        "https://icons.veryicon.com/png/o/internet--web/prejudice/user-128.png";
  }

  Future<String> getcodepostalFromSharedPreferences() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    print("Fetched codePostal: ${prefs.getString("CodePostal")}");

    return prefs.getString("CodePostal") ?? '';
  }

  Future<String> getEmailFromSharedPreferences() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    print("Fetched email: ${prefs.getString("email")}");

    return prefs.getString("email") ?? '';
  }

  Future<String> getNameFromSharedPreferences() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    print("Fetched name: ${prefs.getString("name")}");

    return prefs.getString("name") ?? '';
  }

  Future<String> getPrenomFromSharedPreferences() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    print("Fetched prenom: ${prefs.getString("prenom")}");

    return prefs.getString("prenom") ?? '';
  }

  Future<String> getDateNaissanceFromSharedPreferences() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    print("Fetched dateNaissance: ${prefs.getString("dateNaissance")}");

    return prefs.getString("dateNaissance") ?? '';
  }

  Future<String> getSpecialiteFromSharedPreferences() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    print("Fetched specialite: ${prefs.getString("specialite")}");

    return prefs.getString("specialite") ?? '';
  }

  Future<String> getPhoneFromSharedPreferences() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    print("Fetched phone: ${prefs.getString("phone")}");

    return prefs.getString("phone") ?? '';
  }

  Future<String> getRPPSFromSharedPreferences() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    print("Fetched phone: ${prefs.getString("phone")}");

    return prefs.getString("phone") ?? '';
  }

  Future<String> getAddressFromSharedPreferences() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    print("Fetched address: ${prefs.getString("address")}");

    return prefs.getString("address") ?? '';
  }

  Future<List<String>?> getRolesFromSharedPreferences() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    print("Fetched role: ${prefs.getString("role")}");

    return prefs.getStringList("role");
  }

  Future<List<String>?> getdateFromSharedPreferences() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    print("Fetched DateNaissance: ${prefs.getString("DateNaissance")}");

    return prefs.getStringList("DateNaissance");
  }

  Future<String> getRppsFromSharedPreferences() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? rpps = prefs.getString("RPPS");
    print("Fetched RPPS: $rpps");
    return rpps ?? '';
  }

  Future<String> getAdeliFromSharedPreferences() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? adeli = prefs.getString("ADELI");
    print("Fetched ADELI: $adeli");
    return adeli ?? '';
  }

  Future<String> getUrsaafFromSharedPreferences() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? ursaaf = prefs.getString("URSAAF");
    print("Fetched URSAAF: $ursaaf");
    return ursaaf ?? '';
  }

  Future<String> getNUrssafFromSharedPreferences() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? nUrssaf = prefs.getString("N_URSSAF");
    print("Fetched N_URSSAF: $nUrssaf");
    return nUrssaf ?? '';
  }

  Future<String> getExamenNonEffectueFromSharedPreferences() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? examenNonEffectue = prefs.getString("ExamenNonEffectue");
    print("Fetched ExamenNonEffectue: $examenNonEffectue");
    return examenNonEffectue ?? '';
  }

  Future<String> getLogicielFromSharedPreferences() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? logiciel = prefs.getString("Logiciel");
    print("Fetched Logiciel: $logiciel");
    return logiciel ?? '';
  }

  Future<String> getTypeFromSharedPreferences() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? type = prefs.getString("Type");
    print("Fetched Type: $type");
    return type ?? '';
  }

  Future<String> getStructureFromSharedPreferences() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? structure = prefs.getString("Structure");
    print("Fetched Structure: $structure");
    return structure ?? '';
  }

  Future<String> getVilleFromSharedPreferences() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? ville = prefs.getString("Ville");
    print("Fetched Ville: $ville");
    return ville ?? '';
  }

  Future<String> getSiretFromSharedPreferences() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? siret = prefs.getString("Siret");
    print("Fetched Siret: $siret");
    return siret ?? '';
  }

  Future<String> getUpdatedAtFromSharedPreferences() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? updatedAt = prefs.getString("updated_at");
    print("Fetched updated_at: $updatedAt");
    return updatedAt ?? '';
  }

  Future<String> getCreatedAtFromSharedPreferences() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? createdAt = prefs.getString("created_at");
    print("Fetched created_at: $createdAt");
    return createdAt ?? '';
  }

  Future<String> getModaliteFromSharedPreferences() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? Modalite = prefs.getString("Modalite");
    print("Fetched Modalite: $Modalite");
    return Modalite ?? '';
  }
}
