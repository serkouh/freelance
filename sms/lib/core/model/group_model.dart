import 'package:intl/intl.dart';

class GroupModel {
  final int id;
  final String groupName;
  final String createdAt;
  final List<Map<String, dynamic>> contacts;

  GroupModel({
    required this.id,
    required this.groupName,
    required this.createdAt,
    required this.contacts,
  });

  factory GroupModel.fromMap(Map<String, dynamic> group) {
    return GroupModel(
      id: group['id'],
      groupName: group['groupName'],
      createdAt: group['createdAt'],
      contacts: List<Map<String, dynamic>>.from(group['contacts']),
    );
  }

  int get selectedContactsCount => contacts.length;

  String get groupDate =>
      DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.parse(createdAt));

  String get contactNames => contacts.map((c) => c['name']).join(', ');
}
