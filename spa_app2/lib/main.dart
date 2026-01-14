import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Service Details',
      theme: ThemeData(
        primaryColor: Colors.red,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: AppBarTheme(backgroundColor: Colors.red), // Styling for AppBar
      ),
      home: ServiceDetailsPage(),
    );
  }
}

class ServiceDetailsPage extends StatefulWidget {
  @override
  _ServiceDetailsPageState createState() => _ServiceDetailsPageState();
}

class _ServiceDetailsPageState extends State<ServiceDetailsPage> {
  // ... (Service, Subservice, Milestone classes – same as before)

//Example Data
  final service = Service(
    name: "Gardening Service",
    description: "We provide professional gardening services.",
    price: 50.00,
    sellerAvatar: "https://via.placeholder.com/150",
    sellerName: "Green Thumbs",
    subservices: [
      Subservice(name: "Mowing"),
      Subservice(name: "Planting"),
      Subservice(name: "Weeding"),
    ],
  );


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Service Details'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView( // Important for scrollability
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildServiceDetails(service),
              SizedBox(height: 16),
              Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                children: service.subservices.map((subservice) => buildSubservice(context, subservice)).toList(),
              )

            ],
          ),
        ),
      ),
    );
  }


//Helper functions
  Widget buildServiceDetails(Service service) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(service.name, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        Text(service.description, style: TextStyle(fontSize: 16)),
        Text("Price: ${service.price.toStringAsFixed(2)}", style: TextStyle(fontSize: 16)),
        SizedBox(height: 10),
        Row( // Row for better visual layout
          children: [
            CircleAvatar(
              radius: 25,
              backgroundImage: NetworkImage(service.sellerAvatar),
            ),
            SizedBox(width: 10),
            Text("Seller: ${service.sellerName}", style: TextStyle(fontSize: 16)),
          ],
        ),
      ],
    );
  }

  Widget buildSubservice(BuildContext context, Subservice subservice) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 8),
      child: ExpansionTile(
        title: Text(subservice.name, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        children: [
          Column(
            children: [
              buildMilestoneList(context,subservice),
              ElevatedButton(
                onPressed: () => _showAddMilestoneDialog(context, subservice),
                child: Text('Add Milestone'),
              ),
            ],
          )

        ],
      ),
    );
  }


  Widget buildMilestoneList(BuildContext context, Subservice subservice) {
    if (subservice.milestones.isEmpty) {
      return Text("No milestones added yet.");
    }
    return ListView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(), //Fixes bug
      itemCount: subservice.milestones.length,
      itemBuilder: (context, index) {
        final milestone = subservice.milestones[index];
        return buildMilestone(milestone);
      },
    );
  }

 Widget buildMilestone(Milestone milestone) {
    return ListTile(
      title: Text("Date: ${DateFormat('yyyy-MM-dd').format(milestone.date)}"),
      subtitle: Text("Price: \$${milestone.price.toStringAsFixed(2)} \nDescription: ${milestone.description}"),
    );
  }


// ... (rest of your code, _showAddMilestoneDialog)
  // Define _showAddMilestoneDialog inside _ServiceDetailsPageState class
Future<void> _showAddMilestoneDialog(BuildContext context, Subservice subservice) async {
  final priceController = TextEditingController();
  final descriptionController = TextEditingController();
  String selectedProofType = "Location Proof";
  final proofTypes = ["Location Proof", "Image Proof", "Text Proof"];

  return showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text('Add Milestone'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: priceController,
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: 'Price'),
            ),
            TextField(
              controller: descriptionController,
              decoration: InputDecoration(labelText: 'Description'),
            ),
            DropdownButton<String>(
              value: selectedProofType,
              onChanged: (String? newValue) {
                setState(() {
                  selectedProofType = newValue!;
                });
              },
              items: proofTypes.map<DropdownMenuItem<String>>((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              try {
                final price = double.parse(priceController.text);
                if (price > 0 && descriptionController.text.isNotEmpty) {
                  final newMilestone = Milestone(
                    date: DateTime.now(),
                    price: price,
                    description: descriptionController.text,
                  );
                  setState(() {
                    subservice.milestones.add(newMilestone);
                  });
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Please fill all required fields")),
                  );
                }
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Invalid price format")),
                );
              }
              Navigator.of(context).pop();
            },
            child: Text('Save'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Cancel'),
          ),
        ],
      );
    },
  );
}
}

// Classes for Service, Subservice, and Milestone
class Service {
  final String name;
  final String description;
  final double price;
  final String sellerAvatar;
  final String sellerName;
  final List<Subservice> subservices;

  Service({
    required this.name,
    required this.description,
    required this.price,
    required this.sellerAvatar,
    required this.sellerName,
    required this.subservices,
  });
}

class Subservice {
  final String name;
  List<Milestone> milestones = [];

  Subservice({required this.name});
}

class Milestone {
  final DateTime date;
  final double price;
  final String description;

  Milestone({required this.date, required this.price, required this.description});
}
