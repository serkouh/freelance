import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:radiologieapp/presentation/screens/cabinet/cabinet_agenda_screen.dart';
import 'package:radiologieapp/presentation/screens/cabinet/cabinet_annonces_screen.dart';
import 'package:radiologieapp/presentation/screens/cabinet/cabinet_profile_screen.dart';
import 'package:radiologieapp/presentation/screens/cabinet/cabinet_propositions_screen.dart';
import 'package:radiologieapp/presentation/screens/messages_screen.dart';

class CabinetMainWrapper2 extends StatefulWidget {
  final int index; // Example parameter

  // Constructor with named parameter
  CabinetMainWrapper2({Key? key, required this.index}) : super(key: key);
  @override
  _CabinetMainWrapper2State createState() => _CabinetMainWrapper2State();
}

class _CabinetMainWrapper2State extends State<CabinetMainWrapper2> {
  int _selectedIndex = 0;

  // List to hold references to the instantiated pages
  late List<Widget?> _pages;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.index;

    // Initialize only the first page initially
    _pages = List<Widget?>.filled(5, null);
    _initializePage(_selectedIndex);
  }

  void _onItemTapped(int index) {
    _initializePage(index);
    setState(() {
      _selectedIndex = index;
      // Initialize the page if it's not already initialized
    });
  }

  // Method to initialize a specific page based on index
  void _initializePage(int index) {
    switch (index) {
      case 0:
        _pages[index] = CabinetAnnoncesScreen();
        break;
      case 1:
        _pages[index] = CabinetAgendaScreen();
        break;
      case 2:
        _pages[index] = CabinetPropositionsScreen();
        break;
      case 3:
        _pages[index] = MessagesScreen();
        break;
      case 4:
        _pages[index] = CabinetProfileScreen();
        break;
    }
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
        children: _pages.map((page) => page ?? Container()).toList(),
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
                icon: Icons.announcement,
                label: 'Annonces',
                index: 0,
              ),
              _navItem(
                icon: Icons.calendar_today,
                label: 'Agenda',
                index: 1,
              ),
              _mainNavBtn(
                icon: Icons.folder,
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
          _onItemTapped(index);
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
        onTap: () {
          _onItemTapped(index);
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
}
