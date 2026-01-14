// To parse this JSON data, do
//
//     final registerInfo = registerInfoFromJson(jsonString);

import 'dart:convert';

RegisterInfo registerInfoFromJson(String str) => RegisterInfo.fromJson(json.decode(str));

String registerInfoToJson(RegisterInfo data) => json.encode(data.toJson());

class RegisterInfo {
    String? nom;
    String? emailPro;
    String? nomDeSociete;
    String? phoneNumber;
    String? dateTimeDemande;

    RegisterInfo({
        this.nom,
        this.emailPro,
        this.nomDeSociete,
        this.phoneNumber,
        this.dateTimeDemande,
    });

    factory RegisterInfo.fromJson(Map<String, dynamic> json) => RegisterInfo(
        nom: json["Nom"],
        emailPro: json["email_pro"],
        nomDeSociete: json["Nom_de_Societe"],
        phoneNumber: json["Phone_Number"],
        dateTimeDemande: json["Date_time_demande"],
    );

    Map<String, dynamic> toJson() => {
        "Nom": nom,
        "email_pro": emailPro,
        "Nom_de_Societe": nomDeSociete,
        "Phone_Number": phoneNumber,
        "Date_time_demande": dateTimeDemande,
    };
}
