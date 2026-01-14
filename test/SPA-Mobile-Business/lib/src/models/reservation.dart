class Reservation {
  String id;
  String? folderNum;
  String? serviceId;
  String? staffId;
  String folder_number;
  String start_at;
  String nameStaff;
  String phone_numberStaff;
  String emailStaff;
  String name;

  String date;
  String description;
  String price;
  String reservationNumber;
  String bookingStatus;
  String payment_status;
  String img;
  String adress;
  String? created_at;
  String? starts_at;
  String? ends_at;

  Reservation({
    required this.id,
    this.serviceId,
    this.folderNum,
    this.staffId,
    required this.folder_number,
    required this.start_at,
    required this.nameStaff,
    required this.phone_numberStaff,
    required this.name,
    required this.emailStaff,
    required this.date,
    required this.description,
    required this.price,
    required this.reservationNumber,
    required this.bookingStatus,
    required this.payment_status,
    required this.img,
    required this.adress,
    this.created_at,
    this.starts_at,
    this.ends_at,
  });

  Reservation copyWith({
    String? id,
    String? serviceId,
    String? folderNum,
    String? staffId,
    String? folder_number,
    String? start_at,
    String? nameStaff,
    String? phone_numberStaff,
    String? emailStaff,
    String? name,
    String? date,
    String? description,
    String? price,
    String? reservationNumber,
    String? bookingStatus,
    String? payment_status,
    String? img,
    String? adress,
    String? created_at,
    String? starts_at,
    String? ends_at,
  }) {
    return Reservation(
      id: id ?? this.id,
      serviceId: serviceId ?? this.serviceId,
      folderNum: folderNum,
      staffId: staffId ?? this.staffId,
      folder_number: folder_number ?? this.folder_number,
      start_at: start_at ?? this.start_at,
      nameStaff: nameStaff ?? this.nameStaff,
      phone_numberStaff: phone_numberStaff ?? this.phone_numberStaff,
      emailStaff: emailStaff ?? this.emailStaff,
      name: name ?? this.name,
      date: date ?? this.date,
      description: description ?? this.description,
      price: price ?? this.price,
      reservationNumber: reservationNumber ?? this.reservationNumber,
      bookingStatus: bookingStatus ?? this.bookingStatus,
      payment_status: payment_status ?? this.payment_status,
      img: img ?? this.img,
      adress: adress ?? this.adress,
      created_at: created_at ?? this.created_at,
      starts_at: starts_at ?? this.starts_at,
      ends_at: ends_at ?? this.ends_at,
    );
  }
}
