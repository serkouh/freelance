import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/presentation/screens/cabinet/cabinet_agenda_screen.dart';
import 'package:radiologieapp/presentation/screens/cabinet/cabinet_annonces_screen.dart';
import 'package:radiologieapp/presentation/screens/cabinet/cabinet_profile_screen.dart';
import 'package:radiologieapp/presentation/screens/cabinet/cabinet_propositions_screen.dart';
import 'package:radiologieapp/presentation/screens/lobby_screen.dart';
import 'package:radiologieapp/presentation/screens/messages_screen.dart';
import 'package:radiologieapp/presentation/screens/remplacant/remplacant_agenda_screen.dart';
import 'package:radiologieapp/presentation/screens/remplacant/remplacant_profile_screen.dart';
import 'package:radiologieapp/presentation/screens/remplacant/remplacant_proposals_screen.dart';
import 'package:radiologieapp/presentation/screens/remplacant/remplacant_search_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CabinetMainWrapper3 extends StatefulWidget {
  final int index; // Example parameter

  // Constructor with named parameter
  CabinetMainWrapper3({Key? key, required this.index}) : super(key: key);
  @override
  _CabinetMainWrapper3State createState() => _CabinetMainWrapper3State();
}

class _CabinetMainWrapper3State extends State<CabinetMainWrapper3> {
  int _selectedIndex = 0;

  late List<Widget> _pages; // Define _pages as a late variable

  @override
  void initState() {
    _selectedIndex = widget.index;
    _pages = [
      RemplacantSearchScreen(),
      RemplacantAgendaScreen(),
      RemplacantProposalsScreen(),
      MessagesScreen(),
      RemplacantProfileScreen(),
    ];
    super.initState();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _goToScreen(int index) {
    // Implement navigation logic if needed
  }

  @override
  Widget build(BuildContext context) {
    // set status bar color
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.dark,
      ),
    );

    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages, // Use the initialized _pages list here
      ),
      bottomNavigationBar: BottomAppBar(
        padding: EdgeInsets.zero,
        height: 70.0,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 10.0,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Row(
            children: [
              _navItem(
                icon: Icons.search_outlined,
                label: 'Recherche',
                index: 0,
              ),
              _navItem(
                icon: Icons.calendar_today,
                label: 'Agenda',
                index: 1,
              ),
              _mainNavBtn(
                icon: Icons.folder_open,
                index: 2,
              ),
              _navItem(
                icon: Icons.message,
                label: 'Messagerie',
                index: 3,
                notification: 1, // Example notification count
              ),
              _navItem(
                icon: Icons.person,
                label: 'Profil',
                index: 4,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _mainNavBtn({
    required IconData icon,
    required int index,
  }) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () {
          setState(() {
            _selectedIndex = index;
          });
          _goToScreen(index);
        },
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: -10.0,
              right: 0.0,
              left: 0.0,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 64.0,
                    height: 64.0,
                    decoration: BoxDecoration(
                      color: Colors.blue, // Customize the color
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Color.fromARGB(188, 165, 188, 223),
                        width: 3.0,
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        icon,
                        size: 32.0, // Customize the icon size
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _navItem({
    required IconData icon,
    required String label,
    required int index,
    int? notification,
  }) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () async {
          if (index == 0) {
            setState(() {
              _selectedIndex = index;
            });
            _goToScreen(index);
          } else {
            if (await NotAuentifiyed()) {
              setState(() {
                _selectedIndex = index;
              });
              _goToScreen(index);
            }
          }
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  icon,
                  size: _selectedIndex == index ? 32.0 : 28.0,
                  color: _selectedIndex == index ? Colors.blue : Colors.black45,
                ),
                if (notification != null && notification > 0)
                  Positioned(
                    top: -4.0,
                    right: -4.0,
                    child: Container(
                      width: 14.0,
                      height: 14.0,
                      decoration: const BoxDecoration(
                        color: Colors.blue,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          notification.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10.0,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Text(
              label,
              style: TextStyle(
                color: _selectedIndex == index ? Colors.blue : Colors.black45,
                fontSize: 10.0,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<bool> NotAuentifiyed() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String localId = prefs.getString('token') ?? '';
    if (localId.length > 5) {
      return true;
    } else {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            elevation: 10.0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15.0),
              side: BorderSide(
                color: AppColors.primaryBlue, // Add border color here
              ),
            ),
            title: Text(
              "Vous n'êtes pas connecté!",
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.primaryBlue),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);

                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => LobbyScreen(),
                          ),
                        );
                      },
                      icon: Icon(Icons.login), // Add the login icon
                      label: Text("Connexion"),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      );
      return false;
    }
  }
}
