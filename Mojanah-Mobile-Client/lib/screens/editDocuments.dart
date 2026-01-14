import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mojanah/theme/app_colors.dart';

class ImageSelectionPage extends StatefulWidget {
  const ImageSelectionPage({super.key});

  @override
  _ImageSelectionPageState createState() => _ImageSelectionPageState();
}

class _ImageSelectionPageState extends State<ImageSelectionPage> {
  List<File?> selectedPermisImages = List.generate(5, (_) => null);

  Future<void> _selectImage(int index, ImageSource source) async {
    final picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        selectedPermisImages[index] = File(pickedFile.path);
      });
    }
  }

  void _removeImage(int index) {
    setState(() {
      selectedPermisImages[index] = null;
    });
  }

  Widget _buildImageSelectionWidget(int index, String title1, String title2,
      String main, IconData iconData1) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
          decoration: BoxDecoration(
            color: Colors.grey[300], // Adjust the color as needed
            borderRadius: BorderRadius.circular(8.0),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(iconData1, color: Colors.black), // Add icon for title1
              const SizedBox(width: 8.0),
              Text(
                main,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8.0),
        Row(
          children: [
            _buildImageContainer(index, title1),
            const SizedBox(width: 8.0),
            _buildImageContainer(index + 1, title2),
          ],
        ),
      ],
    );
  }

  Widget _buildImageContainer(int index, String title) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          _showImageSourceDialog(index);
        },
        child: Container(
          height: 120.0,
          decoration: BoxDecoration(
            color: const Color.fromARGB(255, 229, 245, 240),
            borderRadius: BorderRadius.circular(8.0),
            border: Border.all(
                color: AppColors.primaryGreenDark, width: 1.0), // Add border
          ),
          child: selectedPermisImages.length > index &&
                  selectedPermisImages[index] != null
              ? Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8.0),
                      child: Image.file(
                        selectedPermisImages[index]!,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                      ),
                    ),
                    Positioned(
                      top: 4.0,
                      right: 4.0,
                      child: GestureDetector(
                        onTap: () {
                          _removeImage(index);
                        },
                        child: const Icon(
                          Icons.close,
                          size: 20.0,
                          color: Colors.red,
                        ),
                      ),
                    ),
                  ],
                )
              : Stack(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(
                          width: 10000,
                        ),
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 16.0,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryGreenDark,
                          ),
                        ),
                        const Icon(
                          Icons.image_outlined,
                          size: 40.0,
                          color: AppColors.primaryGreenDark,
                        ),
                      ],
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  void _showImageSourceDialog(int index) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Sélectionner la source de l'image"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () {
                  Navigator.of(context).pop();
                  _selectImage(index, ImageSource.gallery);
                },
                child: const Text("Gallery"),
              ),
              const SizedBox(height: 8.0),
              GestureDetector(
                onTap: () {
                  Navigator.of(context).pop();
                  _selectImage(index, ImageSource.camera);
                },
                child: const Text("Camera"),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Changer vos documents',
          style: TextStyle(color: Colors.black),
        ),
        leading: Container(
          margin: const EdgeInsets.all(5),
          child: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.of(context).pop();
            },
            color: const Color.fromRGBO(14, 114, 85, 1),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildImageSelectionWidget(0, 'Permis recto', 'Permis verso',
                'Permis', Icons.directions_car),
            const SizedBox(height: 16.0),
            _buildImageSelectionWidget(
                2, 'CIN recto', 'CIN verso', 'CIN', Icons.credit_card),
            const SizedBox(height: 16.0),
            Row(
              children: [
                Singlecontainer(4, 'Profile', Icons.person),
                const SizedBox(width: 16.0),
                ElevatedButton(
                  onPressed: () {
                    // Save button action
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryGreenDark,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const SizedBox(
                    width: 100,
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.save,
                            color: Colors.white,
                          ),
                          SizedBox(width: 4.0),
                          Text(
                            "Enregistrer",
                            style: TextStyle(
                              fontSize: 18.0,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16.0),
          ],
        ),
      ),
    );
  }

  Widget Singlecontainer(int index, String title, IconData iconData1) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: MediaQuery.of(context).size.width / 2.2,
          padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
          decoration: BoxDecoration(
            color: Colors.grey[300], // Adjust the color as needed
            borderRadius: BorderRadius.circular(8.0),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(iconData1, color: Colors.black), // Add icon for title1
              const SizedBox(width: 8.0),
              Text(
                title,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8.0),
        GestureDetector(
          onTap: () => _selectImage(index, ImageSource.gallery),
          child: Container(
            height: 120.0,
            width: MediaQuery.of(context).size.width / 2.2,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: _buildImageContainer(index, title),
          ),
        ),
      ],
    );
  }
}
