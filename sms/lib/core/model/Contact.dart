import 'package:sms/core/model/compaings_model.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:intl/intl.dart';

class Contact_module {
  final String name;
  final String phoneNumber;
  final String contactDate;

  Contact_module({
    required this.name,
    required this.phoneNumber,
    required this.contactDate,
  });
  factory Contact_module.fromJson(Map<String, dynamic> json) {
    return Contact_module(
      name: json['name'] ?? '',
      phoneNumber: json['phoneNumber'] ?? '',
      contactDate: json['contactDate'] ??
          '', // Make sure this field exists in your DB or API
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phoneNumber': phoneNumber,
      'contactDate': contactDate,
    };
  }
}

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;
  static const int _databaseVersion = 4;
  DatabaseHelper._init();

  static Future<Database> _openDatabase() async {
    if (_database != null)
      return _database!; // Return existing database if it's already opened

    final path = join(await getDatabasesPath(), 'contacts.db');
    return openDatabase(
      path,
      version: _databaseVersion,
      onCreate: (db, version) async {
        // Create tables only if they don't already exist
        await db.execute('''CREATE TABLE IF NOT EXISTS campaigns (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT,
          message TEXT, 
          createdAt TEXT
        );''');

        await db.execute('''CREATE TABLE IF NOT EXISTS contacts (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT,
          phoneNumber TEXT,
          contactDate TEXT
        );''');

        await db.execute('''CREATE TABLE IF NOT EXISTS groups (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          groupName TEXT,
          createdAt TEXT
        );''');

        await db.execute('''CREATE TABLE IF NOT EXISTS group_contacts (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          groupId INTEGER,
          contactId INTEGER,
          FOREIGN KEY (groupId) REFERENCES groups (id),
          FOREIGN KEY (contactId) REFERENCES contacts (id)
        );''');

        await db.execute('''CREATE TABLE IF NOT EXISTS campaign_contacts (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          campaignId INTEGER,
          contactId INTEGER,
          status TEXT,
          FOREIGN KEY (campaignId) REFERENCES campaigns (id),
          FOREIGN KEY (contactId) REFERENCES contacts (id)
        );''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 4) {
          // Add new columns or modify tables if necessary
          await db
              .execute('''ALTER TABLE campaigns ADD COLUMN message TEXT;''');
        }
      },
    );
  }

  // -------- Contacts --------
  static Future<int> addContact(String name, String phone) async {
    final db = await _openDatabase();
    final now = DateTime.now();
    final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);

    final id = await db.insert('contacts', {
      'name': name,
      'phoneNumber': phone,
      'contactDate': formattedDate,
    });

    return id;
  }

  static Future<List<Campaign>> fetchCampaigns() async {
    final db = await DatabaseHelper._openDatabase();

    final result = await db.rawQuery('''
    SELECT 
      c.id, 
      c.title,  
      c.message, 
      c.createdAt,
      COUNT(cc.id) as totalMessages,
      SUM(CASE WHEN cc.status = 'sent' THEN 1 ELSE 0 END) as sentMessages
    FROM campaigns c
    LEFT JOIN campaign_contacts cc ON c.id = cc.campaignId
    GROUP BY c.id
    ORDER BY c.createdAt DESC
  ''');

    return result.map((e) => Campaign.fromMap(e)).toList();
  }

  static Future<List<Map<String, dynamic>>> getContacts() async {
    final db = await _openDatabase();
    return db.query('contacts', orderBy: 'name DESC');
  }

  static Future<int> deleteContact(int id) async {
    final db = await _openDatabase();
    return await db.delete('contacts', where: 'id = ?', whereArgs: [id]);
  }

  // -------- Groups --------
  static Future<void> createGroup(String groupName) async {
    final db = await _openDatabase();
    final now = DateTime.now();
    final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);

    await db.insert('groups', {
      'groupName': groupName,
      'createdAt': formattedDate,
    });
  }

  static Future<List<Map<String, dynamic>>> getAllGroups() async {
    final db = await _openDatabase();
    return db.query('groups', orderBy: 'createdAt DESC');
  }

  static Future<void> addContactToGroup(int groupId, int contactId) async {
    final db = await _openDatabase();
    await db
        .insert('group_contacts', {'groupId': groupId, 'contactId': contactId});
  }

  static Future<List<Map<String, dynamic>>> getContactsInGroup(
      int groupId) async {
    final db = await _openDatabase();
    return db.rawQuery('''
      SELECT contacts.id, contacts.name, contacts.phoneNumber,contacts.contactDate
      FROM contacts
      INNER JOIN group_contacts ON contacts.id = group_contacts.contactId
      WHERE group_contacts.groupId = ?
    ''', [groupId]);
  }

  static Future<List<Map<String, dynamic>>> getGroupsWithContacts() async {
    final db = await _openDatabase();

    // Get all groups
    final groups = await db.query('groups', orderBy: 'createdAt DESC');

    List<Map<String, dynamic>> groupsWithContacts = [];

    for (var group in groups) {
      // Get contacts for each group
      final contacts = await db.rawQuery('''
      SELECT contacts.id, contacts.name, contacts.phoneNumber
      FROM contacts
      INNER JOIN group_contacts ON contacts.id = group_contacts.contactId
      WHERE group_contacts.groupId = ?
    ''', [group['id']]);

      // Add contacts into the group map
      groupsWithContacts.add({
        ...group,
        'contacts': contacts,
      });
    }

    return groupsWithContacts;
  }

  static Future<List<Map<String, dynamic>>>
      getAllGroupsWithContactCount() async {
    final db = await _openDatabase();

    return await db.rawQuery('''
    SELECT 
      groups.id, 
      groups.groupName, 
      groups.createdAt,
      COUNT(group_contacts.contactId) as contactCount
    FROM groups
    LEFT JOIN group_contacts ON groups.id = group_contacts.groupId
    GROUP BY groups.id
    ORDER BY groups.createdAt DESC
  ''');
  }

  static Future<int> deleteGroup(int id) async {
    final db = await _openDatabase();
    await db.delete('group_contacts', where: 'groupId = ?', whereArgs: [id]);
    return await db.delete('groups', where: 'id = ?', whereArgs: [id]);
  }

  // -------- Campaigns --------
  static Future<void> createCampaign(String title, String message) async {
    final db = await _openDatabase();
    final now = DateTime.now();
    final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);

    await db.insert('campaigns', {
      'title': title,
      'message': message, // Store message content
      'createdAt': formattedDate,
    });
  }

  static Future<List<Map<String, dynamic>>> getAllCampaigns() async {
    final db = await _openDatabase();
    return db.query('campaigns', orderBy: 'createdAt DESC');
  }

  static Future<void> addContactToCampaign(
      int campaignId, int contactId, String status) async {
    final db = await _openDatabase();
    await db.insert('campaign_contacts', {
      'campaignId': campaignId,
      'contactId': contactId,
      'status': status,
    });
  }

  // -------- Send Campaign --------
  static Future<void> sendMessageToCampaign(int campaignId) async {
    final db = await _openDatabase();
    final campaign =
        await db.query('campaigns', where: 'id = ?', whereArgs: [campaignId]);

    if (campaign.isNotEmpty) {
      final campaignMessage = campaign[0]['message'];
      final campaignContacts = await db.rawQuery('''
        SELECT contacts.id, contacts.name, contacts.phoneNumber 
        FROM contacts
        INNER JOIN campaign_contacts ON contacts.id = campaign_contacts.contactId
        WHERE campaign_contacts.campaignId = ?;
      ''', [campaignId]);

      for (var contact in campaignContacts) {
        final phoneNumber = contact['phoneNumber'];
        // Here you would integrate with a messaging API, such as Twilio or any SMS service
        // Simulate sending the message
        print('Sending message to $phoneNumber: $campaignMessage');
        await updateCampaignStatus(
            campaignId, int.parse(contact['id'].toString()), 'Sent');
      }
    }
  }

  static Future<void> updateCampaignStatus(
      int campaignId, int contactId, String status) async {
    final db = await _openDatabase();
    await db.update(
      'campaign_contacts',
      {'status': status},
      where: 'campaignId = ? AND contactId = ?',
      whereArgs: [campaignId, contactId],
    );
  }

  static Future<List<Map<String, dynamic>>> getCampaignContacts(
      int campaignId) async {
    final db = await _openDatabase();
    return await db.rawQuery('''
    SELECT 
      cc.id as id, 
      cc.contactId, 
      cc.status, 
      cc.campaignId,  -- Include campaignId in the result
      c.phoneNumber, 
      c.name
    FROM campaign_contacts cc
    JOIN contacts c ON cc.contactId = c.id
    WHERE cc.campaignId = ?
  ''', [campaignId]);
  }

  static Future<Map<String, dynamic>> getCampaignDetails(int campaignId) async {
    final db = await _openDatabase();

    // Get the campaign message
    final campaignData = await db.query(
      'campaigns',
      columns: ['message'],
      where: 'id = ?',
      whereArgs: [campaignId],
    );

    String campaignMessage = '';
    if (campaignData.isNotEmpty) {
      campaignMessage = campaignData.first['message'].toString() ?? '';
    }

    // Get contacts linked to the campaign
    final contactData = await db.rawQuery('''
    SELECT 
      ct.name,
      ct.phoneNumber,
      cc.status
    FROM campaign_contacts cc
    JOIN contacts ct ON ct.id = cc.contactId
    WHERE cc.campaignId = ?
  ''', [campaignId]);

    int totalSent = contactData.length;
    int successfulSent = contactData.where((c) => c['status'] == 'sent').length;
    int failedSent = contactData.where((c) => c['status'] == 'fail').length;
    int PendingSent = contactData.where((c) => c['status'] == 'Pending').length;

    return {
      'message': campaignMessage,
      'totalSent': totalSent,
      'successfulSent': successfulSent,
      'failedSent': failedSent,
      'PendingSent': PendingSent,
      'contacts': contactData,
    };
  }

  static Future<void> updateContactStatus(
      int campaignId, int contactId, String newStatus) async {
    final db = await _openDatabase();

    try {
      // Update the status of the contact in the campaign
      await db.update(
        'campaign_contacts', // Table name
        {'status': newStatus}, // Fields to update
        where: 'campaignId = ? AND contactId = ?', // Conditions
        whereArgs: [
          campaignId,
          contactId
        ], // Arguments to be used in conditions
      );
      print(
          'Contact $contactId status updated to $newStatus in campaign $campaignId');
    } catch (e) {
      print("Error updating status for contact $contactId: $e");
    }
  }

  // -------- Utility --------
  static Future<void> deleteDatabaseForTesting() async {
    final path = join(await getDatabasesPath(), 'contacts.db');
    await deleteDatabase(path);
  }
}
