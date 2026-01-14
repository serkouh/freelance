// To parse this JSON data, do
//
//     final statistics = statisticsFromJson(jsonString);

import 'dart:convert';

Statistics statisticsFromJson(String str) => Statistics.fromJson(json.decode(str));

String statisticsToJson(Statistics data) => json.encode(data.toJson());

class Statistics {
    int? getTotalColie;
    int? getTotalFournisseur;
    int? getTotalDestinataire;
    int? totalProduitIn;
    int? totalProduitOut;
    int? totalProduitRetour;
    int? totalOperationPending;
    int? totalOperationCorrigee;
    int? totalOperationDerogee;
    int? totalOperationAnnulee;
    int? totalOperation;
    int? operationIn;
    int? operationReturn;
    int? operationOut;

    Statistics({
         this.getTotalColie,
         this.getTotalFournisseur,
         this.getTotalDestinataire,
         this.totalProduitIn,
         this.totalProduitOut,
         this.totalProduitRetour,
         this.totalOperationPending,
         this.totalOperationCorrigee,
         this.totalOperationDerogee,
         this.totalOperationAnnulee,
         this.totalOperation,
         this.operationIn,
         this.operationReturn,
         this.operationOut,
    });

    factory Statistics.fromJson(Map<String, dynamic> json) => Statistics(
        getTotalColie: json["get_total_colie"],
        getTotalFournisseur: json["get_total_fournisseur"],
        getTotalDestinataire: json["get_total_destinataire"],
        totalProduitIn: json["total_produit_in"],
        totalProduitOut: json["total_produit_out"],
        totalProduitRetour: json["total_produit_retour"],
        totalOperationPending: json["total_operation_pending"],
        totalOperationCorrigee: json["total_operation_corrigee"],
        totalOperationDerogee: json["total_operation_derogee"],
        totalOperationAnnulee: json["total_operation_annulee"],
        totalOperation: json["total_operation"],
        operationIn: json["operation_in"],
        operationReturn: json["operation_return"],
        operationOut: json["operation_out"],
    );

    Map<String, dynamic> toJson() => {
        "get_total_colie": getTotalColie,
        "get_total_fournisseur": getTotalFournisseur,
        "get_total_destinataire": getTotalDestinataire,
        "total_produit_in": totalProduitIn,
        "total_produit_out": totalProduitOut,
        "total_produit_retour": totalProduitRetour,
        "total_operation_pending": totalOperationPending,
        "total_operation_corrigee": totalOperationCorrigee,
        "total_operation_derogee": totalOperationDerogee,
        "total_operation_annulee": totalOperationAnnulee,
        "total_operation": totalOperation,
        "operation_in": operationIn,
        "operation_return": operationReturn,
        "operation_out": operationOut,
    };
}
