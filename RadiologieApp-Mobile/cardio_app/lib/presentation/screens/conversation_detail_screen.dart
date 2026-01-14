import 'package:radiologieapp/backend/ConversationManager.dart';
import 'package:radiologieapp/backend/allchat.dart';
import 'package:radiologieapp/backend/messages.dart';
import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:radiologieapp/config/theme/input_styles.dart';
import 'package:radiologieapp/config/theme/paddings.dart';
import 'package:radiologieapp/config/theme/spacing.dart';
import 'package:radiologieapp/presentation/widgets/message_card.dart';
import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';

class ConversationDetailScreen extends StatefulWidget {
  ConversationDetailScreen({
    super.key,
    this.isForCabinetView = false,
    required this.id,
  });
  Chat id;
  final bool isForCabinetView;

  @override
  State<ConversationDetailScreen> createState() =>
      _ConversationDetailScreenState();
}

class _ConversationDetailScreenState extends State<ConversationDetailScreen> {
  bool sending = false;
  final inputController = TextEditingController();
  bool isEmpty = true;
  List<Message> messages = [];
  @override
  void initState() {
    inputController.addListener(() {
      if (isEmpty != inputController.text.isEmpty) {
        setState(() {
          isEmpty = inputController.text.isEmpty;
        });
      }
    });
    fetchdata();
    super.initState();
  }

  @override
  void dispose() {
    inputController.dispose();
    super.dispose();
  }

  fetchdata() async {
    Conversation? conv = await ConversationManager()
        .fetchAndStoreConversation(widget.id.user2Id.toString());
    if (conv != null) {
      messages = conv.messages;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _appBar(),
            Expanded(
              child: _messagesList(),
            ),
            _chatInput(),
          ],
        ),
      ),
    );
  }

  Widget _messagesList() {
    return ListView.builder(
      padding: EdgeInsets.only(
        top: Paddings.base,
      ),
      // reverse: true,
      itemCount: messages.length,
      itemBuilder: (context, index) {
        //  var reversedMessages = messages.reversed.toList();
        return MessageCard(
          /// isMe means if the message is from the current authenticated user
          isMe: messages[index].isme,

          /// isAfterMe means if the next message in the list is from the same user how sent the current message
          isAfterMe: index - 1 >= 0
              ? messages[index - 1].isme == messages[index].isme
              : false,
          message: messages[index].content,
        );
      },
    );
  }

  Widget _chatInput() {
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: Spacing.xxsmall,
        horizontal: Paddings.base,
      ),
      decoration: BoxDecoration(
        color: AppColors.primaryWhite,
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryGray.withOpacity(0.5),
            blurRadius: 5,
            offset: Offset(0, -2),
          ),
        ],
        border: const Border(
          top: BorderSide(
            color: AppColors.primaryGray,
          ),
        ),
      ),
      child: Stack(
        children: [
          TextField(
            controller: inputController,
            decoration: InputStyles.primaryInputDecoration(
              hintText: 'Type votre message...',
              paddingLeft: Paddings.large,
              paddingRight: Paddings.large,
            ).copyWith(
              border: const OutlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: BorderRadius.all(Radius.circular(10)),
              ),
              focusedBorder: const OutlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: BorderRadius.all(Radius.circular(10)),
              ),
            ),
          ),
          Positioned(
            right: 0,
            child: IconButton(
              style: ButtonStyle(
                shape: MaterialStateProperty.all(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                backgroundColor: MaterialStateProperty.all(isEmpty || sending
                    ? Colors.transparent
                    : AppColors.primaryGreen),
              ),
              icon: Icon(
                Remix.send_plane_2_line,
                size: FontSizes.xl2,
                color:
                    isEmpty || sending ? Colors.grey : AppColors.primaryWhite,
              ),
              onPressed: () {
                sendMessage();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _appBar() {
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: Spacing.xxsmall,
      ),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: AppColors.primaryGray,
          ),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(
              Remix.arrow_left_line,
              size: FontSizes.xl4,
            ),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
          SizedBox(width: Spacing.base),
          CircleAvatar(
            radius: 22.0,
            backgroundColor: AppColors.primaryGray,
            backgroundImage: NetworkImage(
              widget.id.image,
            ),
          ),
          SizedBox(width: Spacing.base),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.id.name,
                style: TextStyle(
                  fontSize: FontSizes.lg,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(
              Remix.phone_line,
              size: FontSizes.xl2,
            ),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(
              Remix.more_fill,
              size: FontSizes.xl2,
            ),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Future<void> sendMessage() async {
    String text = inputController.text.trim();
    if (text.isNotEmpty && sending == false) {
      setState(() {
        sending = true;
      });
      await ConversationManager()
          .SendMessage(iduser: widget.id.user2Id.toString(), message: text);
      await fetchdata();
      setState(() {
        sending = false;
        inputController.clear();
      });
    }
  }
}
