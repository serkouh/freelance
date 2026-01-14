import 'dart:math';
import 'package:flutter/material.dart';
import 'package:sms/core/model/Contact.dart';
import 'package:sms/core/model/group_model.dart';
import 'package:sms/view/components/Groups.dart';
import 'package:sms/view/constant/const_list.dart';
import 'package:sms/view/page/add_contact.dart';

class GroupDetailsPage extends StatefulWidget {
  final GroupModel group;

  const GroupDetailsPage({Key? key, required this.group}) : super(key: key);

  @override
  _GroupDetailsPageState createState() => _GroupDetailsPageState();
}

class _GroupDetailsPageState extends State<GroupDetailsPage> {
  List<Map<String, String>> contacts = [];
  List<Map<String, String>> filteredContacts = [];
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadContacts();
    filteredContacts = List.from(contacts);
    searchController.addListener(_filterContacts);
  }

  void _filterContacts() {
    String query = searchController.text.toLowerCase();
    setState(() {
      filteredContacts = contacts
          .where((contact) =>
              contact['name']!.toLowerCase().contains(query) ||
              contact['phone']!.contains(query))
          .toList();
    });
  }

  void loadContacts() async {
    List<Map<String, dynamic>> dbContacts =
        await DatabaseHelper.getContactsInGroup(widget.group.id);

    setState(() {
      contacts = dbContacts.map<Map<String, String>>((contact) {
        return {
          'name': contact['name'] ?? '',
          'phoneNumber': contact['phoneNumber'] ?? '',
          'contactDate': contact['contactDate'] ?? '',
        };
      }).toList();
      filteredContacts = List.from(contacts);
    });
  }

  void _addContact() {
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => AddContactPage(
                onContactAdded: (temp) async {
                  await DatabaseHelper.addContactToGroup(widget.group.id, temp);
                  loadContacts();
                },
              )),
    );
  }

  void _removeContact(int index) {
    setState(() {
      contacts.removeAt(index);
      filteredContacts = List.from(contacts);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: backgroundColor,
        title: Text(
          '${widget.group.groupName} - Details',
          style: const TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search Bar
            TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: "Search contacts...",
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide(color: backgroundColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide(color: backgroundColor, width: 2),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              ),
            ),
            const SizedBox(height: 10),

            Text(
              'Contacts: ${filteredContacts.length}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const Divider(height: 20, color: Colors.grey),

            // Contact List Section (Scrollable)
            Expanded(
              child: filteredContacts.isEmpty
                  ? const Center(
                      child: Text(
                        "No contacts found",
                        style: TextStyle(color: Colors.grey, fontSize: 16),
                      ),
                    )
                  : ListView.builder(
                      itemCount: filteredContacts.length,
                      itemBuilder: (context, index) {
                        final contact = filteredContacts[index];
                        return Container(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: backgroundColor),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 25,
                                backgroundColor: lightblue,
                                child: Text(
                                  contact['name']![0].toUpperCase(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    contact['name']!,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    contact['phoneNumber']!,
                                    style: TextStyle(color: Colors.grey[600]),
                                  ),
                                ],
                              ),
                              const Spacer(),
                              IconButton(
                                icon:
                                    const Icon(Icons.delete, color: Colors.red),
                                onPressed: () {
                                  _removeContact(contacts.indexOf(contact));
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),

            // More Visually Appealing Add Contact Button
            Center(
              child: ElevatedButton.icon(
                onPressed: _addContact,
                icon: const Icon(Icons.person_add, color: Colors.white),
                label: const Text('Add Contact'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: backgroundColor,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
