import 'package:radiologieapp/backend/ConversationManager.dart';
import 'package:radiologieapp/backend/GeneralController.dart';
import 'package:radiologieapp/backend/allchat.dart';
import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:radiologieapp/config/theme/paddings.dart';
import 'package:radiologieapp/config/theme/spacing.dart';
import 'package:radiologieapp/presentation/widgets/conversation_card.dart';
import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  _MessagesScreenState createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  List<Chat> allchat = [];
  fetchdata() async {
    List<Chat>? allchats = await ConversationManager().fetchallconversation();
    if (allchats != null) {
      allchat = allchats;
    }
    setState(() {});
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    fetchdata();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          _appBar(),
          Expanded(
            child: _conversationList(),
          ),
        ],
      ),
    );
  }

  Widget _conversationList() {
    if (allchat.length > 0) {
      return ListView.builder(
        shrinkWrap: true,
        itemCount: allchat.length,
        itemBuilder: (context, index) {
          return Column(
            children: [
              ConversationCard(chat: allchat[index]),
              Divider(height: 0, thickness: 1, color: AppColors.primaryGray)
            ],
          );
        },
      );
    } else {
      return buildUnavailableContent("Votre boîte de réception est vide");
    }
  }

  Widget _appBar() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: Paddings.base,
        vertical: Spacing.base,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Messages',
            style: TextStyle(
              fontSize: FontSizes.xl3,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: Spacing.xsmall),
          _searchBar(),
        ],
      ),
    );
  }

  Widget _searchBar() {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Paddings.base,
        vertical: 0,
      ),
      decoration: BoxDecoration(
        color: AppColors.primaryGray,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          const Icon(
            Remix.search_line,
            color: AppColors.primaryBlack,
          ),
          SizedBox(width: Spacing.xsmall),
          const Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Rechercher',
                border: InputBorder.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
