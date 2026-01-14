class Reservation_model {
  final String reference;
  final String client;
  final String titre;
  final String status;
  final String paymentMethod;
  final String reservationDate;
  final String traitementDate;
  final String action;

  Reservation_model({
    required this.reference,
    required this.client,
    required this.titre,
    required this.status,
    required this.paymentMethod,
    required this.reservationDate,
    required this.traitementDate,
    required this.action,
  });

  // Example data
  static List<Reservation_model> data = [
    Reservation_model(
      reference: 'REF123',
      client: 'John Doe',
      titre: 'Order XYZ',
      status: 'Pending',
      paymentMethod: 'Credit Card',
      reservationDate: '2024-01-01',
      traitementDate: '2024-01-05',
      action: 'View',
    ),
    // Add more data as needed...
  ];
}
