import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';

class MainWrapper extends StatefulWidget {
  const MainWrapper({
    super.key,
    required this.navShell,
  });

  final StatefulNavigationShell navShell;

  @override
  State<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  int _selectedIndex = 0;

  @override
  void didUpdateWidget(covariant MainWrapper oldWidget) {
    // Check if the current index has changed
    if (widget.navShell.currentIndex != oldWidget.navShell.currentIndex) {
      setState(() {
        _selectedIndex = widget.navShell.currentIndex;
      });
    }
    super.didUpdateWidget(oldWidget);
  }

  void _goToScreen(int index) {
    widget.navShell.goBranch(
      index,
      initialLocation: index == widget.navShell.currentIndex,
    );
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
      body: SizedBox(
        width: double.infinity,
        height: double.infinity,
        child: widget.navShell,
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
                icon: Remix.user_search_fill,
                label: 'Recherche',
                index: 0,
              ),
              _navItem(
                icon: Remix.calendar_2_fill,
                label: 'Agenda',
                index: 1,
              ),
              // btn
              _mainNavBtn(
                icon: Remix.folder_history_line,
                index: 2,
              ),
              _navItem(
                icon: Remix.message_3_fill,
                label: 'Messagerie',
                index: 3,
                notification: 3,
              ),
              _navItem(
                icon: Remix.user_settings_fill,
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
                      color: AppColors.primaryGreen,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color.fromARGB(189, 165, 223, 217),
                        width: 3.0,
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        icon,
                        size: FontSizes.xl3,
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
          setState(() {
            _selectedIndex = index;
          });
          _goToScreen(index);
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  icon,
                  size: _selectedIndex == index ? FontSizes.xl4 : FontSizes.xl3,
                  color: _selectedIndex == index
                      ? AppColors.primaryGreen
                      : Colors.black45,
                ),
                if (notification != null && notification > 0)
                  Positioned(
                    top: -4.0,
                    right: -4.0,
                    child: Container(
                      width: 14.0,
                      height: 14.0,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryGreen,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          notification.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: FontSizes.xxs,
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
                color: _selectedIndex == index
                    ? AppColors.primaryGreen
                    : Colors.black45,
                fontSize: FontSizes.xxs,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// BottomNavigationBar(
//           currentIndex: _selectedIndex,
//           onTap: (value) {
//             // setState is needed to update the UI
//             setState(() {
//               _selectedIndex = value;
//             });
//             // Go to the selected screen
//             _goToScreen(_selectedIndex);
//           },
//           type: BottomNavigationBarType.fixed,
//           backgroundColor: Colors.white,
//           selectedItemColor: Colors.black,
//           selectedFontSize: FontSizes.xs,
//           unselectedFontSize: FontSizes.xs,
//           selectedLabelStyle: const TextStyle(
//             fontWeight: FontWeight.w500,
//           ),
//           unselectedLabelStyle: const TextStyle(
//             fontWeight: FontWeight.w500,
//           ),
//           items: const <BottomNavigationBarItem>[
//             BottomNavigationBarItem(
//               icon: Icon(
//                 Remix.home_4_fill,
//               ),
//               tooltip: 'Home',
//               label: 'Home',
//             ),
//             BottomNavigationBarItem(
//               icon: Icon(
//                 Remix.grid_fill,
//               ),
//               tooltip: 'Services',
//               label: 'Services',
//             ),
//             BottomNavigationBarItem(
//               icon: Icon(
//                 Remix.bookmark_2_fill,
//               ),
//               tooltip: 'Activity',
//               label: 'Activity',
//             ),
//             BottomNavigationBarItem(
//               icon: Icon(
//                 Remix.user_3_fill,
//               ),
//               tooltip: 'Account',
//               label: 'Account',
//             ),
//           ],
//         ),
