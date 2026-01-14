import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:sms/core/model/Contact.dart';
import 'package:sms/view/constant/const_list.dart';
import 'package:sms/view/page/add_contact.dart';
import 'package:sms/view/utils/utils.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

class Contacts extends StatefulWidget {
  const Contacts({Key? key}) : super(key: key);

  @override
  _ContactsState createState() => _ContactsState();
}

class _ContactsState extends State<Contacts> {
  TextEditingController searchController = TextEditingController();
  List<Contact_module> contactsList = [];
  List<Contact_module> filteredContacts = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    // Initialize the contacts from local database
    _loadContactsFromDatabase();
  }

  Future<void> _loadContactsFromDatabase() async {
    setState(() {
      isLoading = true;
    });
    contactsList = [];
    final db = await _openDatabase();
    final List<Map<String, dynamic>> maps = await db.query('contacts');

    setState(() {
      contactsList = List.generate(maps.length, (i) {
        return Contact_module(
          name: maps[i]['name'],
          phoneNumber: maps[i]['phoneNumber'],
          contactDate: maps[i]['contactDate'],
        );
      });
      filteredContacts = contactsList;
      isLoading = false;
    });
  }

  Future<Database> _openDatabase() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, 'contacts.db');
    return openDatabase(path, onCreate: (db, version) {
      return db.execute('''
        CREATE TABLE contacts(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT,
          phoneNumber TEXT,
          contactDate TEXT
        )
      ''');
    }, version: 1);
  }

  Future<void> _syncContacts() async {
    print("start");

    // Request permission using flutter_contacts
    final hasPermission = await FlutterContacts.requestPermission();

    if (hasPermission) {
      // Fetch contacts with phone numbers only
      List<Contact> phoneContacts =
          await FlutterContacts.getContacts(withProperties: true);

      final db = await _openDatabase();

      for (var phoneContact in phoneContacts) {
        // Skip if no phone number
        if (phoneContact.phones.isEmpty) continue;

        final phone = phoneContact.phones.first.number;

        final existingContacts = await db.query(
          'contacts',
          where: 'phoneNumber = ?',
          whereArgs: [phone],
        );

        if (existingContacts.isEmpty) {
          await db.insert('contacts', {
            'name': phoneContact.displayName,
            'phoneNumber': phone,
            'contactDate': DateTime.now().toIso8601String(),
          });

          setState(() {
            contactsList.add(Contact_module(
              name: phoneContact.displayName,
              phoneNumber: phone,
              contactDate: DateTime.now().toIso8601String(),
            ));
            filteredContacts = contactsList;
          });
        }
      }
    } else {
      print('Permission to access contacts was denied');
      if (await Permission.contacts.isPermanentlyDenied) {
        openAppSettings();
      }
    }

    print("finish");
  }

  void filterContacts(String query) {
    setState(() {
      filteredContacts = contactsList
          .where((contact) =>
              contact.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final padding = MediaQuery.of(context).padding;

    return SafeArea(
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: appBar(padding),
        body: Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            width: size.width,
            height: size.height * .8,
            decoration: ViewUtils.bodyDecoration(),
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _searchBar(),
                  SizedBox(height: 10),
                  _contactActions(context),
                  SizedBox(height: 16),
                  const Text('Contacts',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                  Expanded(
                      child: isLoading
                          ? Center(child: CircularProgressIndicator())
                          : ContactsList()),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  AppBar appBar(EdgeInsets padding) {
    return AppBar(
      backgroundColor: backgroundColor,
      flexibleSpace: Padding(
        padding: EdgeInsets.only(top: padding.top / 4, left: 7),
        child: Align(
          alignment: Alignment.center,
          child: const Text(
            'Manage Contacts',
            style: TextStyle(
                fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ),
      ),
      toolbarHeight: 80,
      elevation: 0,
    );
  }

  Widget _searchBar() {
    return TextField(
      controller: searchController,
      onChanged: filterContacts,
      decoration: InputDecoration(
        hintText: 'Search contacts...',
        prefixIcon: Icon(Icons.search),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }

  Widget ContactsList() {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      itemCount: filteredContacts.length,
      itemBuilder: (context, i) {
        final contact = filteredContacts[i];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 0.0, horizontal: 10),
          child: Container(
            decoration: BoxDecoration(
              border: Border(
                  bottom: BorderSide(color: Colors.grey[300]!, width: 1)),
            ),
            child: ListTile(
              title: Text(contact.name,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              subtitle: Text(contact.phoneNumber,
                  style: TextStyle(color: Colors.grey[600])),
              trailing: Text(contact.contactDate,
                  style: TextStyle(color: Colors.grey)),
            ),
          ),
        );
      },
    );
  }

  Widget _contactActions(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: _actionButton('Add Contact', Icons.person_add, () {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => AddContactPage(
                        onContactAdded: (temp) {
                          _loadContactsFromDatabase();
                        },
                      )),
            );
          }),
        ),
        SizedBox(height: 10),
        Row(
          children: [
            Expanded(
                child: _actionButton('Import Contacts', Icons.upload, () {})),
            SizedBox(width: 10),
            Expanded(
              child: _actionButton('Sync Contacts', Icons.sync, () {
                _syncContacts(); // <-- You forgot to call it!
              }),
            ),
          ],
        ),
        SizedBox(height: 10),
      ],
    );
  }

  Widget _actionButton(String label, IconData icon, VoidCallback onPressed) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, color: Colors.white),
      label: Text(
        label,
        style: TextStyle(
            fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
