import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:sms/core/bloc/app_cubit.dart';
import 'package:sms/view/constant/const_list.dart';

import 'package:telephony/telephony.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'dart:async';

import 'view/page/home_page.dart';

final GetIt getIt = GetIt.instance;

void setupLocator() {
  getIt.registerLazySingleton<AppCubit>(() => AppCubit());
}

void main() {
  setupLocator();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(
        primaryColor: backgroundColor,
        scaffoldBackgroundColor: Colors.white,
        floatingActionButtonTheme:
            FloatingActionButtonThemeData(backgroundColor: Colors.cyan[200]),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.white, // Set AppBar background to white
          foregroundColor:
              Colors.black, // Set text and icons in AppBar to black
        ),
        dialogBackgroundColor: Colors.white,
      ),
      home: const HomePage(),
    );
  }
}

class SmsSenderScreen extends StatefulWidget {
  @override
  _SmsSenderScreenState createState() => _SmsSenderScreenState();
}

class _SmsSenderScreenState extends State<SmsSenderScreen> {
  final Telephony telephony = Telephony.instance;
  final TextEditingController numberController = TextEditingController();
  final TextEditingController messageController = TextEditingController();
  List<String> phoneNumbers = [];

  void addNumber() {
    String number = numberController.text.trim();
    if (number.isNotEmpty) {
      setState(() {
        phoneNumbers.add(number);
        numberController.clear();
      });
    }
  }

  void sendMessages() async {
    print(phoneNumbers);
    print(messageController.text);
    if (phoneNumbers.isEmpty || messageController.text.isEmpty) {
      Fluttertoast.showToast(
        msg: "Please provide both phone numbers and a message.",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
      return;
    }

    // Check if the phone has multiple SIM cards

    for (String number in phoneNumbers) {
      await Future.delayed(Duration(milliseconds: 200));

      try {
        final SmsSendStatusListener listener = (SendStatus status) {
          if (status == SendStatus.SENT || status == SendStatus.DELIVERED) {
            Fluttertoast.showToast(
              msg: "Message sent to $number",
              toastLength: Toast.LENGTH_SHORT,
              gravity: ToastGravity.BOTTOM,
            );
          } else {
            Fluttertoast.showToast(
              msg: "Failed to send SMS to $number",
              toastLength: Toast.LENGTH_SHORT,
              gravity: ToastGravity.BOTTOM,
            );
          }
        };

        // Send SMS from the selected SIM card
        await telephony.sendSms(
          to: number,
          message: messageController.text,
          statusListener: listener,
          isMultipart: true,
        );
      } catch (e) {
        print(e.toString());
        Fluttertoast.showToast(
          msg: "Error sending SMS to $number: ${e.toString()}",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Bulk SMS Sender")),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: numberController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: "Enter phone number",
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.add_circle, color: Colors.blue, size: 30),
                  onPressed: addNumber,
                ),
              ],
            ),
            SizedBox(height: 10),
            TextField(
              controller: messageController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: "Enter message",
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: sendMessages,
              child: Text("Send SMS"),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: phoneNumbers.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    title: Text(phoneNumbers[index]),
                    trailing: IconButton(
                      icon: Icon(Icons.delete),
                      onPressed: () {
                        setState(() {
                          phoneNumbers.removeAt(index);
                        });
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
