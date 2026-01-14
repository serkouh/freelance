import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spabuisiness/Screens/Services/serviceModel.dart';
import 'package:spabuisiness/translation/drawer_tr.dart';

class CustomListItem extends StatefulWidget {
  final ServiceModel itemData;
  final VoidCallback onDeletePressed;
  final VoidCallback onEditPressed;

  const CustomListItem({
    Key? key,
    required this.itemData,
    required this.onDeletePressed,
    required this.onEditPressed,
  }) : super(key: key);

  @override
  _CustomListItemState createState() => _CustomListItemState();
}

class _CustomListItemState extends State<CustomListItem> {
  bool _expanded = false;
  late SharedPreferences _prefs;
  String selectedLanguage = '';
  Future<void> _loadLanguage() async {
    _prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';

      ;
    });
  }

  Future<void> _saveLanguage(String language) async {
    setState(() {
      selectedLanguage = language;
    });
    await _prefs.setString('selectedLanguage', language);
  }

  String translate(String key) {
    if (selectedLanguage == "English") {
      return AllEnglish[key] ?? key;
    } else if (selectedLanguage == "Arabic") {
      print("i m selected");
      return AllArabic[key] ?? key;
    } else {
      return key;
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadLanguage();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.all(10),
      child: ListTile(
          leading: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: _expanded ? 100 : 50,
                height: _expanded ? 100 : 50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    widget.itemData.image,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              SizedBox(height: 10),
            ],
          ),
          title: Text(
            widget.itemData.title,
            style: TextStyle(
              fontSize: 14,
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 10,
              ),
              _buildRow(
                Icons.attach_money,
                '${translate('Prix')}: ${widget.itemData.price.toStringAsFixed(0)} Dh',
                Colors.grey[700]!,
              ),
              _buildRow(
                Icons.location_on,
                '${translate('Status')}: ${widget.itemData.state}',
                Colors.grey[700]!,
              ),
              if (_expanded)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildRow(
                      Icons.event,
                      '${translate('Chez client')}: ${widget.itemData.reservationAuClient ? 'Oui' : 'Non'}',
                      Colors.grey[700]!,
                    ),
                    _buildRow(
                      Icons.check_circle,
                      '${translate('Active')}: ${widget.itemData.active ? 'Oui' : 'Non'}',
                      Colors.grey[700]!,
                    ),
                    _buildRow(
                      Icons.person,
                      '${translate('Genre')}: ${widget.itemData.gender}',
                      Colors.grey[700]!,
                    ),
                    _buildRow(
                      Icons.location_city,
                      '${translate('Salon')}: ${widget.itemData.salon}',
                      Colors.grey[700]!,
                    ),
                  ],
                ),
            ],
          ),
          onTap: () {
            setState(() {
              _expanded = !_expanded;
            });
          },
          trailing: IconButton(
            onPressed: _expanded ? widget.onEditPressed : expanding,
            icon: Icon(
              _expanded ? Icons.edit : Icons.visibility,
              color: MainColor,
            ),
          )),
    );
  }

  expanding() {
    setState(() {
      _expanded = !_expanded;
    });
  }

  Widget _buildRow(IconData icon, String text, Color textColor) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: MainColor,
          size: 15,
        ),
        SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color: textColor,
            ),
          ),
        ),
      ],
    );
  }
}
