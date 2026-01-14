import 'package:animated_notch_bottom_bar/animated_notch_bottom_bar/animated_notch_bottom_bar.dart';
import 'package:flutter/material.dart';
import 'package:spabuisiness/Screens/Dashboard/Profile.dart';
import 'package:spabuisiness/Screens/Peaple/create_staff.dart';
import 'package:spabuisiness/Screens/Salons/StepHome.dart';
import 'package:spabuisiness/Screens/Services/CreateService.dart';
import 'package:spabuisiness/translation/drawer_tr.dart';

class MyNavBar extends StatefulWidget {
  final int initialPageIndex;

  const MyNavBar({Key? key, this.initialPageIndex = 0}) : super(key: key);

  @override
  State<MyNavBar> createState() => _MyNavBarState();
}

class _MyNavBarState extends State<MyNavBar> {
  late final PageController _pageController;
  late final NotchBottomBarController _controller;

  int maxCount = 5;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: widget.initialPageIndex);
    _controller = NotchBottomBarController(index: widget.initialPageIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  final List<Widget> bottomBarPages = [
    StepHome(),
    ThreeStepForm(),
    Create_Staff(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: List.generate(
          bottomBarPages.length,
          (index) => bottomBarPages[index],
        ),
      ),
      extendBody: true,
      bottomNavigationBar: (bottomBarPages.length <= maxCount)
          ? AnimatedNotchBottomBar(
              notchBottomBarController: _controller,
              color: Colors.white,
              showLabel: false,
              notchColor: Colors.black87,
              removeMargins: false,
              bottomBarWidth: 500,
              durationInMilliSeconds: 300,
              bottomBarItems: [
                BottomBarItem(
                  inActiveItem: Image.asset(
                    'lib/assets/Screenshot 2024-03-15 115802.png',
                    color: Colors.grey,
                  ),
                  activeItem: Image.asset(
                    'lib/assets/Screenshot 2024-03-15 115802.png',
                  ),
                  itemLabel: 'Salons',
                ),
                BottomBarItem(
                  inActiveItem: Image.asset(
                    'lib/assets/Screenshot 2024-03-15 120040-.png',
                    color: Colors.grey,
                  ),
                  activeItem: Image.asset(
                    'lib/assets/Screenshot 2024-03-15 120040-.png',
                  ),
                  itemLabel: 'Services',
                ),
                BottomBarItem(
                  inActiveItem: Image.asset(
                    'lib/assets/Screenshot 2024-03-15 115932-Photoroom.png-Photoroom.png',
                    color: Colors.grey,
                  ),
                  activeItem: Image.asset(
                    'lib/assets/Screenshot 2024-03-15 115932-Photoroom.png-Photoroom.png',
                  ),
                  itemLabel: 'Personnel',
                ),
                BottomBarItem(
                  inActiveItem: Icon(
                    Icons.person,
                    color: Colors.grey,
                  ),
                  activeItem: Icon(
                    Icons.person,
                    color: MainColor,
                  ),
                  itemLabel: 'Profil',
                ),
              ],
              onTap: (index) {
                _pageController.jumpToPage(index);
              },
            )
          : null,
    );
  }
}

NavBar() {
  return PopupMenuButton(
    icon: Icon(Icons.more_vert),
    itemBuilder: (BuildContext context) {
      return [
        PopupMenuItem(
          child: ListTile(
            leading: Image.asset(
              'lib/assets/Screenshot 2024-03-15 115802.png',
              width: 30,
            ),
            title: Text('Créez un salon'),
          ),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => StepHome()),
            );
          },
        ),
        PopupMenuItem(
          child: ListTile(
            leading: Image.asset(
              'lib/assets/Screenshot 2024-03-15 115932-Photoroom.png-Photoroom.png',
              width: 30,
            ),
            title: Text('Créez un staff'),
          ),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => Create_Staff()),
            );
          },
        ),
        PopupMenuItem(
          child: ListTile(
            leading: Image.asset(
              'lib/assets/Screenshot 2024-03-15.png',
              width: 30,
            ),
            title: Text('Créez un service'),
          ),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => ThreeStepForm()),
            );
          },
        ),
        PopupMenuItem(
          child: ListTile(
            leading: Icon(
              Icons.person,
              color: MainColor,
              size: 30,
            ),
            title: Text('Votre profil'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ProfilePage()),
              );
            },
          ),
        ),
      ];
    },
  );
}
