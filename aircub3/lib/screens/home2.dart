/*import 'package:aircub3/models/Client/drawer.dart';
import 'package:flutter/material.dart';
import 'package:auto_size_text/auto_size_text.dart';

class MyHomePage extends StatefulWidget {
  @override
  _MyHomePageState createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  TextEditingController controller = TextEditingController();
  bool isSearchVisible = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: MyDrawer(),
      appBar: AppBar(
        backgroundColor: Color(0xFF005187),
        actions: [
          SizedBox(width: 60),
          Expanded(
            child: AnimatedSwitcher(
              duration: Duration(milliseconds: 300),
              child: isSearchVisible
                  ? Container(
                      margin: EdgeInsets.symmetric(
                          vertical: 5.0), // Add margin to the search
                      /* decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.white, // Border color
                  ),
                ),*/

                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: controller,
                              style: TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                hintText: 'Search...',
                                hintStyle: TextStyle(
                                    color: Colors.grey.withOpacity(0.9)),
                                /* prefixIcon: Icon(
                            Icons.search,
                            color: Colors.white,
                          ),*/
                                border: InputBorder.none,
                              ),
                            ),
                          ),
                          SizedBox(
                              width:
                                  8.0), // Adjust spacing between TextField and DropdownButton
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 8.0),
                            /* decoration: BoxDecoration(
                        border: Border(
                          left: BorderSide(
                            color: Colors.white, // Border color
                          ),
                        ),
                      ),*/
                            child: DropdownButton<String>(
                              borderRadius: BorderRadius.circular(0),
                              underline: Container(height: 0),
                              items: [
                                DropdownMenuItem<String>(
                                  value: 'Option 1',
                                  child: Text('Option 1',
                                      style: TextStyle(
                                          color: Colors
                                              .white)), // White color for dropdown text
                                ),
                                DropdownMenuItem<String>(
                                  value: 'Option 2',
                                  child: Text('Option 2',
                                      style: TextStyle(color: Colors.white)),
                                ),
                                DropdownMenuItem<String>(
                                  value: 'Option 3',
                                  child: Text('Option 3',
                                      style: TextStyle(color: Colors.white)),
                                ),
                              ],
                              onChanged: (value) {
                                // Handle dropdown selection
                              },
                              hint: Text('Options',
                                  style: TextStyle(
                                      color: Colors
                                          .white)), // White color for the dropdown hint text
                              dropdownColor: Color(0xFF005187),
                              icon: Icon(Icons.arrow_drop_down,
                                  color: Colors.white), // Adjusted the opacity
                            ),
                          ),
                        ],
                      ),
                    )
                  : Text(
                      controller.text,
                      style: TextStyle(fontSize: 18, color: Colors.white),
                    ),
            ),
          ),
          IconButton(
            icon: Icon(isSearchVisible ? Icons.close : Icons.search),
            color: Colors.white,
            onPressed: () {
              setState(() {
                isSearchVisible = !isSearchVisible;
              });
            },
          ),
        ],
      ),
      body: SafeArea(
          child: SingleChildScrollView(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
            Container(
              height: MediaQuery.of(context).size.height * 0.35,
              width: double.infinity,
              child: Stack(
                children: [
                  Positioned(
                    top: 0,
                    right: 0,
                    bottom: 0,
                    child: Image.asset(
                      "assets/Electrician-bro-SsaM2jF6-removebg-preview.png",
                      fit: BoxFit.fitWidth,
                      width: MediaQuery.of(context).size.width * 0.6,
                    ),
                  ),
                  /*  Container(
                    width: 50,
                    child: Positioned(
                      top: 0.0,
                      right: 0.0,
                      child: Image.asset(
                        "assets/home-hero-bg-layer-5tH8t2jh-removebg-preview.png",
                        color: Color(0xFF005187),
                        fit: BoxFit.cover,
                        width: MediaQuery.of(context).size.width * 0.6,
                      ),
                    ),
                  ),*/
                  Container(
                    padding: EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 30),
                        Container(
                          width: MediaQuery.of(context).size.width * 0.5,
                          child: AutoSizeText(
                            'Meilleurs bricolage au Maroc',
                            maxLines: 2,
                            minFontSize: 16,
                            style: TextStyle(
                              color: Color(0xFF005187),
                              fontSize: 24.0,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        SizedBox(height: 8.0),
                        Container(
                          width: MediaQuery.of(context).size.width * 0.4,
                          child: Text(
                            'Travaillez avec des personnes talentueuses au prix le plus abordable pour tirer le meilleur parti de votre temps et de vos coûts.',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 16.0,
                            ),
                            textAlign: TextAlign.left,
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            /*  Padding(
              padding: EdgeInsets.only(right: 20, left: 20),
              child: Container(
                height: 50,
                padding: EdgeInsets.symmetric(
                  horizontal: 16.0,
                ),
                decoration: BoxDecoration(
                  color: Color(0xFF005187)
                      .withOpacity(0.9), // Blue color for the search bar
                  borderRadius: BorderRadius.circular(25.0),
                  border: Border.all(
                    color: Color(0xFF005187), // Blue color for the border
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.search,
                        color: Colors.white), // White color for the search icon
                    SizedBox(width: 8.0),
                    Expanded(
                      child: TextFormField(
                        style: TextStyle(
                            color:
                                Colors.white), // White color for the text input
                        decoration: InputDecoration(
                          hintText: 'Search...',
                          hintStyle: TextStyle(
                              color: Colors
                                  .white), // White color for the hint text
                          border: InputBorder.none,
                        ),
                      ),
                    ),

                    DropdownButton<String>(
                      borderRadius: BorderRadius.circular(25.0),
                      items: [
                        DropdownMenuItem<String>(
                          value: 'Option 1',
                          child: Text('Option 1',
                              style: TextStyle(
                                  color: Colors
                                      .white)), // Black color for dropdown text
                        ),
                        DropdownMenuItem<String>(
                          value: 'Option 2',
                          child: Text('Option 2',
                              style: TextStyle(color: Colors.white)),
                        ),
                        DropdownMenuItem<String>(
                          value: 'Option 3',
                          child: Text('Option 3',
                              style: TextStyle(color: Colors.white)),
                        ),
                      ],
                      onChanged: (value) {
                        // Handle dropdown selection
                      },
                      hint: Text('Options',
                          style: TextStyle(
                              color: Colors
                                  .white)), // White color for the dropdown hint text
                      dropdownColor: Color(0xFF005187),
                      icon: Icon(Icons.arrow_drop_down,
                          color: Colors.white), // Adjusted the opacity
                    ),
                  ],
                ),
              ),
            ),*/
          ]))),
    );
  }
}
*/