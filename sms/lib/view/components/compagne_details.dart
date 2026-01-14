import 'package:flutter/material.dart';
import 'package:sms/core/model/Contact.dart';
import 'package:sms/view/constant/const_list.dart';

class CampaignDetailsPage extends StatefulWidget {
  final int campaignId;

  const CampaignDetailsPage({super.key, required this.campaignId});

  @override
  _CampaignDetailsPageState createState() => _CampaignDetailsPageState();
}

class _CampaignDetailsPageState extends State<CampaignDetailsPage> {
  String campaignMessage = '';
  int totalSent = 0;
  int successfulSent = 0;
  int failedSent = 0;
  int PendingSent = 0;

  List<Map<String, dynamic>> contacts = [];
  @override
  void initState() {
    super.initState();
    _loadCampaignDetails();
  }

  Future<void> _loadCampaignDetails() async {
    final data = await DatabaseHelper.getCampaignDetails(widget.campaignId);

    setState(() {
      campaignMessage = data['message'];
      totalSent = data['totalSent'];
      successfulSent = data['successfulSent'];
      failedSent = data['failedSent'];
      PendingSent = data['PendingSent'];
      contacts = List<Map<String, dynamic>>.from(data['contacts']);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: backgroundColor,
        title: const Text(
          "Campaign Details",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
        elevation: 4,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Stats
              Row(
                children: [
                  Expanded(
                      child: _buildStatContainer(
                          "Total", totalSent, Icons.people, backgroundColor)),
                  const SizedBox(width: 10),
                  Expanded(
                      child: _buildStatContainer("Success", successfulSent,
                          Icons.check_circle, Colors.green)),
                  const SizedBox(width: 10),
                  Expanded(
                      child: _buildStatContainer(
                          "Failures", failedSent, Icons.cancel, Colors.red)),
                  const SizedBox(width: 10),
                  Expanded(
                      child: _buildStatContainer("Ongoing", PendingSent,
                          Icons.hourglass_empty, Colors.orange)),
                ],
              ),
              const SizedBox(height: 20),

              // Campaign message
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12.0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: backgroundColor, width: 1),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.message, color: backgroundColor, size: 24),
                        const SizedBox(width: 10),
                        const Text(
                          "Campaign Message:",
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Text(
                      campaignMessage,
                      style:
                          const TextStyle(fontSize: 16, color: Colors.black87),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Contact list
              const Text(
                "Contact List and Status:",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              ...contacts.map((contact) {
                String status = contact['status'];
                Color color = status == 'Sent'
                    ? Colors.green
                    : status == 'Failed'
                        ? Colors.red
                        : Colors.orange;

                IconData icon = status == 'Sent'
                    ? Icons.check_circle
                    : status == 'Failed'
                        ? Icons.cancel
                        : Icons.hourglass_empty;

                return Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 8.0, horizontal: 10),
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border(
                          bottom:
                              BorderSide(color: Colors.grey[300]!, width: 1)),
                    ),
                    child: Row(
                      children: [
                        Icon(icon, color: color),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(contact['name'] ?? '',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              Text(contact['phoneNumber'] ?? '',
                                  style: TextStyle(color: Colors.grey[600])),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatContainer(
      String label, int value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(height: 5),
          Text('$value',
              style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold, color: color)),
          Text(label,
              style: const TextStyle(fontSize: 14, color: Colors.black87)),
        ],
      ),
    );
  }
}
