import 'package:flutter/material.dart';
import 'package:sms/core/model/Contact.dart';
import 'package:sms/core/model/group_model.dart';
import 'package:sms/view/components/group_details.dart';
import 'package:sms/view/constant/const_list.dart';
import 'package:sms/view/page/add_group.dart';
import 'package:sms/view/utils/utils.dart';

class Groups extends StatefulWidget {
  const Groups({Key? key}) : super(key: key);

  @override
  _GroupsState createState() => _GroupsState();
}

class _GroupsState extends State<Groups> {
  List<GroupModel> groupModels = [];

  @override
  void initState() {
    super.initState();
    _loadGroupsFromDB();
  }

  void _loadGroupsFromDB() async {
    final data = await DatabaseHelper.getGroupsWithContacts();
    setState(() {
      groupModels = data.map((e) => GroupModel.fromMap(e)).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final padding = MediaQuery.of(context).padding;

    const storiesStyle = TextStyle(fontWeight: FontWeight.bold, fontSize: 20);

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
              padding: const EdgeInsets.only(left: 15, top: 15),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _createGroupButton(context),
                    SizedBox(height: 16),
                    const Text('Groups', style: storiesStyle),
                    GroupsList(),
                  ],
                ),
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
        child: _manageGroupsHeader(),
      ),
      toolbarHeight: 80,
      elevation: 0,
    );
  }

  Widget GroupsList() {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      shrinkWrap: true,
      itemCount: groupModels.length,
      scrollDirection: Axis.vertical,
      itemBuilder: (context, i) {
        final group = groupModels[i];

        return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => GroupDetailsPage(group: group),
                ),
              );
            },
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: 8.0, horizontal: 10),
              child: Container(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: Colors.grey[300]!, // Bottom border color
                      width: 1, // Border width
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(group.groupName, // Display Group Name
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold)),
                          Text(
                              '${group.selectedContactsCount} Contacts Selected',
                              style: TextStyle(color: Colors.grey[600])),
                        ],
                      ),
                    ),
                    Text('${group.groupDate}',
                        style: TextStyle(color: Colors.grey)),
                    SizedBox(
                      width: 20,
                    ),
                    const Icon(
                      Icons.arrow_circle_right_outlined,
                      color:
                          backgroundColor, // You can change the color if needed
                    ),
                  ],
                ),
              ),
            ));
      },
    );
  }

  Widget _createGroupButton(BuildContext context) {
    return Center(
      child: SizedBox(
        width: MediaQuery.of(context).size.width * 0.8, // 80% of screen width
        height: 40, // Fixed height of 40
        child: ElevatedButton.icon(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => CreateGroupPage(
                        onGroupCreated: _loadGroupsFromDB,
                      )),
            );
          },
          icon: const Icon(Icons.add, color: Colors.white),
          label: const Text(
            'Create Group',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: backgroundColor, // Customize color
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      ),
    );
  }

  Widget _manageGroupsHeader() {
    return Align(
      alignment: Alignment.center,
      child: const Text(
        'Manage Groups',
        style: TextStyle(
            fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
      ),
    );
  }
}
