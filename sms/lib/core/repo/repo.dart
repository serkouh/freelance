import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sms/core/model/Contact.dart';
import 'package:sms/core/model/user_model.dart';
import 'package:http/http.dart' as http;
import 'package:sms/core/repo/notification.dart';
import 'package:telephony/telephony.dart';

void processAndSendPendingMessages(BuildContext context) async {
  final Telephony telephony = Telephony.instance;
  PermissionStatus permissionStatus = await Permission.sms.request();
  if (permissionStatus != PermissionStatus.granted) {
    ToastServices.showError(context, "SMS permission not granted!");
    return; // Exit the function if permission is not granted
  }
  print("Fetching all campaigns...");
  final campaigns = await DatabaseHelper.getAllCampaigns();

  for (var campaign in campaigns) {
    final campaignId = campaign['id'];
    final message =
        campaign['message']; // Assuming message is stored in campaign
    print("Processing campaign ID: $campaignId");

    final contacts = await DatabaseHelper.getCampaignContacts(campaignId);
    print("Found ${contacts.length} contacts for campaign $campaignId");
    for (var contact in contacts) {
      print("Campaign ID: ${contact['campaignId']}, Contact: $contact");
    }
    for (var contact in contacts) {
      final contactId = contact['id'];
      final phoneNumber = contact['phoneNumber'];
      final status = contact['status'];
      print(status);
      if (status == 'Pending') {
        print("Sending SMS to contact ID: $contactId, Number: $phoneNumber");

        try {
          // Update the status to "Sending" in the database before sending
          await DatabaseHelper.updateContactStatus(
              campaignId, contactId, 'Sending');

          final SmsSendStatusListener listener = (SendStatus sendStatus) async {
            if (sendStatus == SendStatus.SENT ||
                sendStatus == SendStatus.DELIVERED) {
              ToastServices.showSuccess(
                  context, "Message sent to $phoneNumber");

              // Update status to Sent
              await DatabaseHelper.updateContactStatus(
                  campaignId, contactId, 'Sent');
            } else {
              ToastServices.showError(
                  context, "Failed to send SMS to $phoneNumber");

              // Optionally revert to Pending or mark as Failed
              await DatabaseHelper.updateContactStatus(
                  campaignId, contactId, 'Failed');
            }
          };

          // Send the SMS
          await telephony.sendSms(
            to: phoneNumber,
            message: message,
            statusListener: listener,
            isMultipart: true,
          );

          // Small delay between sends
          await Future.delayed(Duration(milliseconds: 200));
        } catch (e) {
          print("Error sending to $phoneNumber: ${e.toString()}");
          ToastServices.showError(
              context, "Failed to send SMS to $phoneNumber");

          // Mark as Failed
          await DatabaseHelper.updateContactStatus(
              campaignId, contactId, 'Failed');
        }
      }
    }
  }

  print("Finished processing all campaigns.");
}
