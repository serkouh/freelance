import 'package:flutter/material.dart';
import 'package:sms/core/model/Contact.dart';
import 'package:sms/core/repo/notification.dart';
import 'package:sms/view/constant/const_list.dart';
import 'package:sms/view/widgets.dart/textfeild.dart';
import 'package:intl/intl.dart'; // Import for date formatting

class CreateGroupPage extends StatefulWidget {
  // Add a function parameter in the constructor
  final VoidCallback onGroupCreated;

  CreateGroupPage({required this.onGroupCreated});

  @override
  _CreateGroupPageState createState() => _CreateGroupPageState();
}

class _CreateGroupPageState extends State<CreateGroupPage> {
  final groupNameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  List<Map<String, dynamic>> contacts =
      []; // Empty initially, will be loaded from DB
  List<Map<String, dynamic>> selectedContacts = [];

  // Define groups list to hold group data with creation date
  List<Map<String, dynamic>> groups = [];

  @override
  void initState() {
    super.initState();
    _loadContacts();
    _loadGroups();
  }

  // Load contacts from the database
  void _loadContacts() async {
    final loadedContacts = await DatabaseHelper.getContacts();
    // DatabaseHelper.deleteDatabaseForTesting();
    setState(() {
      contacts = loadedContacts;
    });
  }

  void _loadGroups() async {
    final loadedGroups = await DatabaseHelper.getAllGroupsWithContactCount();
    setState(() {
      groups = loadedGroups
          .where((group) => group['createdAt'] != null)
          .toList()
        ..sort((a, b) => DateTime.parse(b['createdAt'])
            .compareTo(DateTime.parse(a['createdAt'])));
    });
  }

  void _openContactDialog() async {
    // Ensure contacts are loaded from the database before showing the dialog
    final List<Map<String, dynamic>>? selected =
        await showDialog<List<Map<String, dynamic>>>(
      context: context,
      builder: (context) {
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          backgroundColor: Colors.white,
          child: StatefulBuilder(
            builder: (context, setState) {
              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Select Contacts',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    Expanded(
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: contacts.length, // Ensure contacts is loaded
                        itemBuilder: (context, index) {
                          final contact = contacts[index];

                          // Check if the contact is already selected
                          final isSelected = selectedContacts.any(
                              (selectedContact) =>
                                  selectedContact['phoneNumber'] ==
                                  contact['phoneNumber']);

                          return CheckboxListTile(
                            title: Text(contact['name']),
                            value:
                                isSelected, // Reflect selected state based on the contact
                            onChanged: (bool? value) {
                              setState(() {
                                if (value == true) {
                                  // Add contact to the selected list
                                  selectedContacts.add(contact);
                                } else {
                                  // Remove contact from the selected list
                                  selectedContacts.removeWhere(
                                      (selectedContact) =>
                                          selectedContact['phoneNumber'] ==
                                          contact['phoneNumber']);
                                }
                              });
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () =>
                            Navigator.pop(context, selectedContacts),
                        style: _buttonStyle(),
                        child: Text('Done'),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );

    if (selected != null) {
      setState(() {
        selectedContacts = selected;
      });
    }
  }

  ButtonStyle _buttonStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor: backgroundColor,
      foregroundColor: Colors.white,
      minimumSize: Size(double.infinity, 50),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      textStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    );
  }

  void _createGroup() async {
    if (_formKey.currentState?.validate() ?? false) {
      final groupName = groupNameController.text;

      // Create the group in the database
      await DatabaseHelper.createGroup(groupName);
      groupNameController.clear();

      // Get the created group ID (you may need to fetch it right after creation)
      final groups = await DatabaseHelper.getAllGroups();
      final newGroupId =
          groups.firstWhere((group) => group['groupName'] == groupName)['id'];

      // Store contacts in the newly created group
      for (var contact in selectedContacts) {
        final contactId = contact['id']; // Assuming 'id' is the contact ID
        await DatabaseHelper.addContactToGroup(newGroupId, contactId);
      }

      // Clear selected contacts for the next use
      selectedContacts.clear();
      widget.onGroupCreated();
      ToastServices.showSuccess(
          context, 'Group "$groupName" created successfully!');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text('Create Group'),
          backgroundColor: backgroundColor,
          foregroundColor: Colors.white),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: groupNameController,
                validator: (value) =>
                    value!.isEmpty ? 'Group name is required' : null,
                decoration: InputStyles.primaryInputDecoration(
                    hintText: 'Group Name', prefixIcon: Icons.group_add),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _openContactDialog,
                      style: _selectContactButtonStyle(),
                      child: Text('Select Contacts'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 50,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        // Add functionality for importing contacts
                      },
                      style: _importContactButtonStyle(),
                      child:
                          Icon(Icons.import_contacts, color: backgroundColor),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8.0,
                children: selectedContacts.map((contact) {
                  return Chip(
                    label: Text(contact['name'],
                        style: TextStyle(color: Colors.white)),
                    backgroundColor: backgroundColor,
                    deleteIcon: Icon(Icons.close, color: Colors.white),
                    onDeleted: () =>
                        setState(() => selectedContacts.remove(contact)),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _createGroup,
                  style: _buttonStyle(),
                  child: Text('Create Group'),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Created Groups:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: ListView.builder(
                  itemCount: groups.length,
                  itemBuilder: (context, index) {
                    final group = groups[index];
                    final dateTime = DateTime.parse(group['createdAt']);
                    final createdDate =
                        DateFormat('yyyy-MM-dd HH:mm:ss').format(dateTime);

                    return Card(
                      color: Colors.white,
                      margin: const EdgeInsets.symmetric(vertical: 5),
                      child: ListTile(
                        title: Text(group['groupName']),
                        subtitle: Text(
                          'Created on: $createdDate\nContacts: ${group['contactCount']}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  ButtonStyle _selectContactButtonStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor: Colors.white,
      side: BorderSide(color: backgroundColor, width: 2),
      foregroundColor: backgroundColor,
      minimumSize: Size(double.infinity, 50),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      textStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    );
  }

  ButtonStyle _importContactButtonStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor: Colors.white,
      side: BorderSide(color: backgroundColor, width: 2),
      foregroundColor: backgroundColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );
  }
}
