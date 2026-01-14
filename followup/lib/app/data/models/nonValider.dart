class NonValiderOperation {
  String referenceColie;
  int userId;
  int idFournisseur;
  String? statut;
  String dateDeScan;
  String raison;
  int quantiteAvantTraitement;
  int quantiteApresTraitement;
  NonValiderOperation({
    required this.referenceColie,
    required this.userId,
    required this.idFournisseur,
    this.statut,
    required this.dateDeScan,
    required this.raison,
    required this.quantiteAvantTraitement,
    required this.quantiteApresTraitement,
  });
}
