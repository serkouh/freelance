import 'package:flutter/material.dart';
import 'package:sms/view/components/Contact_list.dart';
import 'package:sms/view/components/Groups.dart';
import 'package:sms/view/constant/const_list.dart';
import '../components/body_call_history.dart';
import '../components/Compagnes.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  var _currentIndex = 0;
  bool result = true;
  Animation<double>? _myAnimation;
  AnimationController? _controller;
  PageController? controller;

  final menuStyle = const TextStyle(color: Colors.white);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    controller = PageController(initialPage: 0);
    _myAnimation = CurvedAnimation(curve: Curves.linear, parent: _controller!);
  }

  @override
  void dispose() {
    controller!.dispose();
    super.dispose();
  }

  _onTap() async {
    if (result) {
      _controller!.forward();
      await showMenu(
        context: context,
        color: Colors.grey[900],
        position: const RelativeRect.fromLTRB(80.0, 450.0, 190.0, 120),
        items: [
          PopupMenuItem(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                ListTile(
                    title: Text('Contacts', style: menuStyle),
                    leading:
                        const Icon(Icons.contact_mail, color: Colors.white),
                    onTap: () => _navigateToPage(2)),
                ListTile(
                    title: Text('Groups', style: menuStyle),
                    leading: const Icon(Icons.group, color: Colors.white),
                    onTap: () => _navigateToPage(1)),
                ListTile(
                    title: Text('Compagnes', style: menuStyle),
                    leading: const Icon(Icons.campaign, color: Colors.white),
                    onTap: () => _navigateToPage(0)),
              ],
            ),
          ),
        ],
      );
    } else {
      _controller!.reverse();
    }
    result = !result;
  }

  final List<Widget> pages = [
    const Compagnes(),
    const Groups(),
    const Contacts(),
  ];

  void _changeIndex(int value) {
    setState(() {
      _currentIndex = value;
      controller!.jumpToPage(value); // Sync the PageView controller
    });
  }

  void _navigateToPage(int index) {
    Navigator.pop(context); // Close the popup menu
    setState(() {
      _currentIndex = index;
      controller!.jumpToPage(index); // Change the page programmatically
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: controller,
        onPageChanged: _changeIndex,
        children: pages,
      ),
      /* floatingActionButton: FloatingActionButton(
        child: AnimatedIcon(
            icon: AnimatedIcons.menu_close, progress: _myAnimation!),
        onPressed: _onTap,
        elevation: 5,
      ),*/
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: _bottomNavigationbar(),
    );
  }

  BottomNavigationBar _bottomNavigationbar() {
    return BottomNavigationBar(
      currentIndex: _currentIndex,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.campaign), label: 'Compagnes'),
        BottomNavigationBarItem(icon: Icon(Icons.groups_2), label: 'Groups'),
        BottomNavigationBarItem(
            icon: Icon(Icons.contact_page), label: 'Contacts'),
      ],
      selectedItemColor: backgroundColor,
      onTap: _changeIndex,
      backgroundColor: Colors.white,
    );
  }
}
