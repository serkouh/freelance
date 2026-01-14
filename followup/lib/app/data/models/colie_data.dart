import 'package:followup/app/data/models/destinataire_model.dart';
import 'package:followup/app/data/models/fournisseur_model.dart';

class ColieData {
  int id;
  String? referenceColie;
  int? idUser;
  String? etat;
  String? statut;
  String? raison;
  int? idFournisseur;
  int? idDestinataire;
  int? quantiteApresTraitement;
  int? quantiteAvantTraitement;
  int? quantiteRetour;
  int? quantiteSortie;
  String? motif;
  DateTime? createdAt;
  double? prix;
  Destinataire? destinataire;
  Fournisseur? fournisseur;

  ColieData({
    required this.id,
    this.referenceColie,
    this.idUser,
    this.etat,
    this.statut,
    this.raison,
    this.idFournisseur,
    this.idDestinataire,
    this.quantiteApresTraitement,
    this.quantiteAvantTraitement,
    this.quantiteRetour,
    this.quantiteSortie,
    this.motif,
    this.createdAt,
    this.prix,
    this.destinataire,
    this.fournisseur,
  });

  factory ColieData.fromJson(Map<String, dynamic> json) {
    bool _isNull(val) => val == null; // || (val is String) ? val.toString().isEmpty : false;
    return ColieData(
      id: json['id'],
      referenceColie: json['Reference_colie'],
      idUser: json['id_user'],
      etat: json['etat'],
      statut: json['statut'],
      raison: json['raison'],
      idFournisseur: json['id_fournisseur'],
      idDestinataire: json['id_destinataire'],
      quantiteApresTraitement: json['Quantite_apres_traitement'],
      quantiteAvantTraitement: json['Quantite_avant_traitement'],
      quantiteRetour: json['Quantite_Retour'],
      quantiteSortie: json['Quantite_sortie'],
      motif: json['motif'],
      createdAt: !_isNull(json['created_at']) ? DateTime.parse(json['created_at']) : null,
      prix: json['prix'].toDouble(),
      destinataire: !_isNull(json['destinataire']) ? Destinataire.fromJson(json['destinataire']) : null,
      fournisseur: !_isNull(json['fournisseur']) ? Fournisseur.fromJson(json['fournisseur']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    // bool _isNull(val) => val == null || (val is String) ? val.toString().isEmpty : false;
    return {
      'id': id,
      'Reference_colie': referenceColie,
      'id_user': idUser,
      'etat': etat,
      'statut': statut,
      'raison': raison,
      'id_fournisseur': idFournisseur,
      'id_destinataire': idDestinataire,
      'Quantite_apres_traitement': quantiteApresTraitement,
      'Quantite_avant_traitement': quantiteAvantTraitement,
      'Quantite_Retour': quantiteRetour,
      'Quantite_sortie': quantiteSortie,
      'motif': motif,
      'created_at': createdAt?.toIso8601String() ?? "",
      'prix': prix,
      // 'destinataire': !_isNull(destinataire) ? destinataire!.toJson() : null,
    };
  }
}
