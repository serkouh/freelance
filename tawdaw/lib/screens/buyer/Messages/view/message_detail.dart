import 'package:custom_clippers/custom_clippers.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tawdaw/screens/buyer/Languages/controller/languages_controller.dart';

import 'package:tawdaw/widgets/app_bar.dart';
import 'package:tawdaw/widgets/msg_input.dart';

import '../../../../utils/colors.dart';
import '../../../../widgets/spaces.dart';

class MessagesDetail extends StatelessWidget {
  MessagesDetail({key, required this.title});
  String writtenMessage = '';
  String title;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: MsgInputWidget(writtenMessage: (value) {
        writtenMessage = value;
      }, onSuffixClick: () async {
        if (writtenMessage != '') {
          // _sendMessage(writtenMessage);
          /*    controllerMsg.clear();
                _scrollController
       .jumpTo(_scrollController.position.maxScrollExtent);
               */
        }
      }),
      body: SafeArea(
        child: Scaffold(
          appBar: MyAppBar(
            title: "Tawdaw",
            leading: true,
          ),
          body: GestureDetector(
              onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
              child: Container(
                alignment: Alignment.topCenter,
                color: Colors.white,
                width: double.infinity,
                height: MediaQuery.of(context).size.height,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      kSpaceVert20,
                      MessagesBuilder(
                        type: "unread",
                      ),
                    ],
                  ),
                ),
              )),
        ),
      ),
    );
  }
}

class MessagesBuilder extends StatefulWidget {
  MessagesBuilder({key, this.type});
  String? type;

  @override
  State<MessagesBuilder> createState() => _MessagesBuilderState();
}

class _MessagesBuilderState extends State<MessagesBuilder> {
  final LanguageController languageController = Get.find();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ClipPath(
                  clipper: UpperNipMessageClipper(
                    MessageType.RECEIVE,
                    sizeRatio: 16,
                    bubbleRadius: 30,
                    sizeOfNip: 10,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      //  color: Color.fromARGB(255, 217, 230, 250),
                      color: widget.type == "read"
                          ? Colors.white
                          : const Color.fromARGB(255, 217, 230, 250),
                      boxShadow: const [
                        BoxShadow(
                          color: Color.fromARGB(255, 206, 201, 201),
                          spreadRadius: 1,
                          blurRadius: 1,
                          offset: Offset(1, 1),
                        )
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        kSpaceVert10,
                        Text(
                          '${languageController.translationService.toString() == "fr" ? "Bienvenue au service client Comment pouvons-nous vous aider ?" : "مرحبا بكم في خدمة العملاء كيف يمكننا مساعدتك؟"}',
                          style: TextStyle(
                            fontFamily: "Poppins",
                            fontWeight: FontWeight.w600,
                            fontSize: 12.0,
                            color: MyColors.darkBlue.withOpacity(0.6),
                          ),
                        ),
                        kSpaceVert10,
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          kSpaceVert10,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(),
              Text('Jan 12 at 12:02',
                  style: TextStyle(
                    fontFamily: "Poppins",
                    fontWeight: FontWeight.w600,
                    fontSize: 10.0,
                    color: MyColors.darkGray,
                  )),
            ],
          ),
        ],
      ),
    );
  }
}
