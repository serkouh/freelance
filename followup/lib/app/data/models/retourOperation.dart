class RetourOperation {
  String referenceColie;
  int userId;
  int idFournisseur;
  int idDestinataire;
  String? dateDeScan;
  int quantiteRetour;

  RetourOperation({
    required this.referenceColie,
    required this.userId,
    required this.idFournisseur,
    required this.idDestinataire,
    required this.dateDeScan,
    required this.quantiteRetour,
  });
}
