import 'package:flutter/material.dart';
import 'package:sms/core/model/Contact.dart';
import 'package:sms/core/repo/repo.dart';
import 'package:sms/view/constant/const_list.dart';
import 'package:sms/view/widgets.dart/textfeild.dart';

class CreateCompagnePage extends StatefulWidget {
  final VoidCallback onCompagneCreated;

  const CreateCompagnePage({
    Key? key,
    required this.onCompagneCreated,
  }) : super(key: key);

  @override
  _CreateCompagnePageState createState() => _CreateCompagnePageState();
}

class _CreateCompagnePageState extends State<CreateCompagnePage> {
  final titleController = TextEditingController();
  final messageController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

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

  List<Map<String, dynamic>> contacts = [];
  List<Map<String, dynamic>> groups = [];
  List<Map<String, dynamic>> selectedIndividualContacts = [];
  List<Map<String, dynamic>> selectedGroupContacts = [];

  void _openContactDialog() async {
    final List<Map<String, dynamic>>? selected =
        await showDialog<List<Map<String, dynamic>>>(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10), // Set border radius to 10
          ),
          backgroundColor: Colors.white, // Set dialog background to white
          child: StatefulBuilder(
            builder: (context, setState) {
              TextEditingController searchController = TextEditingController();
              List<Map<String, dynamic>> filteredContacts = contacts;

              // Filtering contacts based on search input
              searchController.addListener(() {
                setState(() {
                  filteredContacts = contacts.where((contact) {
                    final name = contact['name'] ?? '';
                    return name
                        .toLowerCase()
                        .contains(searchController.text.toLowerCase());
                  }).toList();
                });
              });

              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Select Contacts Title
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(
                        'Select Contacts!',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    // Search TextField
                    TextField(
                      controller: searchController,
                      decoration: InputDecoration(
                        hintText: 'Search Contacts',
                        prefixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        hintStyle: TextStyle(
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Contacts List
                    Expanded(
                      child: ListView(
                        children: filteredContacts.map((contact) {
                          return Container(
                            margin: const EdgeInsets.symmetric(vertical: 5),
                            child: CheckboxListTile(
                              title: Text(contact['name']),
                              value: selectedIndividualContacts
                                  .any((c) => c['id'] == contact['id']),
                              onChanged: (bool? value) {
                                setState(() {
                                  if (value == true) {
                                    if (!selectedIndividualContacts
                                        .any((c) => c['id'] == contact['id'])) {
                                      selectedIndividualContacts.add(contact);
                                    }
                                  } else {
                                    selectedIndividualContacts.removeWhere(
                                        (c) => c['id'] == contact['id']);
                                  }
                                });
                              },
                              controlAffinity: ListTileControlAffinity.leading,
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Done Button
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context, selectedIndividualContacts);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: backgroundColor, // Button color
                        minimumSize: Size(double.infinity, 50), // Full width
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                              10), // Border radius for button
                        ),
                      ),
                      child: const Text(
                        'Done',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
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

    // After selecting contacts, update the selected contacts on the main page
    if (selected != null) {
      setState(() {
        selectedIndividualContacts = selected;
      });
    }
  }

  void _openGroupDialog() async {
    List<Map<String, dynamic>> selectedGroupsList = []; // ✅ move this outside

    final List<Map<String, dynamic>>? selectedGroups =
        await showDialog<List<Map<String, dynamic>>>(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          backgroundColor: Colors.white,
          child: StatefulBuilder(
            builder: (context, setState) {
              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(
                        'Select Groups!',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    Expanded(
                      child: ListView(
                        children: groups.map((group) {
                          return Container(
                            margin: const EdgeInsets.symmetric(vertical: 5),
                            child: CheckboxListTile(
                              title: Row(
                                children: [
                                  Text(group['groupName']),
                                  SizedBox(width: 10),
                                  Text(
                                    '(${group['contactCount']} contacts)',
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                              value: selectedGroupsList.any((g) =>
                                  g['id'].toString() == group['id'].toString()),
                              onChanged: (bool? value) {
                                setState(() {
                                  if (value == true) {
                                    if (!selectedGroupsList.any((g) =>
                                        g['id'].toString() ==
                                        group['id'].toString())) {
                                      selectedGroupsList.add(group);
                                    }
                                  } else {
                                    selectedGroupsList.removeWhere((g) =>
                                        g['id'].toString() ==
                                        group['id'].toString());
                                  }
                                });
                              },
                              controlAffinity: ListTileControlAffinity.leading,
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context, selectedGroupsList);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: backgroundColor,
                        minimumSize: Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Done',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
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

    // After selecting groups, update the selected groups on the main page
    if (selectedGroups != null) {
      setState(() {
        selectedGroupContacts = selectedGroups;
      });

      // Fetch all contacts for the selected groups
      for (var group in selectedGroups) {
        final groupId = group['id'];
        final contacts = await DatabaseHelper.getContactsInGroup(groupId);

        // Add contacts from this group to the list of all selected contacts
        selectedIndividualContacts.addAll(contacts);
        print(selectedIndividualContacts);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        title: const Text(
          'Create Compagne',
          style: TextStyle(color: Colors.white),
        ),
        elevation: 0,
        iconTheme: IconThemeData(
          color: Colors.white,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                TextFormField(
                  controller: titleController,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Title is required';
                    }
                    return null;
                  },
                  decoration: InputStyles.primaryInputDecoration(
                    hintText: 'Title',
                    prefixIcon: Icons.title,
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: messageController,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Message is required';
                    }
                    return null;
                  },
                  maxLines: 4,
                  decoration: InputStyles.primaryInputDecoration(
                    hintText: 'Message',
                    prefixIcon: Icons.message,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _openContactDialog,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: lightblue,
                        side: BorderSide(color: lightblue, width: 2),
                        padding:
                            EdgeInsets.symmetric(vertical: 15, horizontal: 20),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        textStyle: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      icon: Icon(
                        Icons.contact_page,
                        color: lightblue,
                      ),
                      label: const Text(
                        'Select Contacts',
                        style: TextStyle(
                          color: lightblue,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      onPressed: _openGroupDialog,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: backgroundColor,
                        side: BorderSide(color: backgroundColor, width: 2),
                        padding:
                            EdgeInsets.symmetric(vertical: 15, horizontal: 20),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        textStyle: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      icon: Icon(
                        Icons.group,
                        color: backgroundColor,
                      ),
                      label: const Text(
                        'Select Groups',
                        style: TextStyle(
                          color: backgroundColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8.0,
                  runSpacing: 4.0,
                  children: selectedIndividualContacts.map((contact) {
                    return Chip(
                      label: Text(
                        contact['name'],
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      backgroundColor: lightblue.withOpacity(0.5),
                      deleteIcon: Icon(
                        Icons.close,
                        color: Colors.white,
                      ),
                      onDeleted: () {
                        setState(() {
                          selectedIndividualContacts.remove(contact);
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8.0,
                  runSpacing: 4.0,
                  children: selectedGroupContacts.map((group) {
                    return Chip(
                      label: Text(
                        group['groupName'],
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      backgroundColor: backgroundColor.withOpacity(0.5),
                      deleteIcon: Icon(
                        Icons.close,
                        color: Colors.white,
                      ),
                      onDeleted: () {
                        setState(() {
                          selectedGroupContacts.remove(group);
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                Center(
                  child: ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState?.validate() ?? false) {
                        createAndSendCampaign();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 50, vertical: 12),
                      backgroundColor: backgroundColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text('Create Compagne',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void createAndSendCampaign() async {
    final title = titleController.text; // Title from user input
    final message = messageController.text; // Message from user input

    print(
        'Step 1: Creating campaign with title "$title" and message "$message"');
    // Step 1: Create the campaign in the database
    await DatabaseHelper.createCampaign(title, message);
    print('Campaign created successfully.');

    // Step 2: Get the last created campaign to get its ID
    final campaigns = await DatabaseHelper.getAllCampaigns();
    final lastCampaign = campaigns.first; // Assuming it's the latest campaign
    final campaignId = lastCampaign['id'];
    print('Step 2: Retrieved last campaign with ID $campaignId');

    // Step 3: Add selected individual contacts to the campaign
    print('Step 3: Adding selected individual contacts to the campaign');
    for (var contact in selectedIndividualContacts) {
      final contactId = contact['id']; // Ensure 'id' exists
      print('Adding individual contact with ID $contactId to campaign');
      await DatabaseHelper.addContactToCampaign(
          campaignId, contactId, 'Pending');
    }

    // Step 4: Add selected group contacts to the campaign
    print('Step 4: Adding selected group contacts to the campaign');
    for (var groupContact in selectedGroupContacts) {
      final contactId = groupContact['id']; // Ensure 'id' exists
      print('Adding group contact with ID $contactId to campaign');
      await DatabaseHelper.addContactToCampaign(
          campaignId, contactId, 'Pending');
    }
    await Future.delayed(Duration(seconds: 2));

    widget.onCompagneCreated();
    processAndSendPendingMessages(context);
    print('Campaign messages sent successfully.');
  }
}
