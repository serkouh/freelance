import 'package:radiologieapp/backend/allchat.dart';
import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:radiologieapp/config/theme/paddings.dart';
import 'package:radiologieapp/config/theme/spacing.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:radiologieapp/presentation/screens/conversation_detail_screen.dart';

class ConversationCard extends StatelessWidget {
  ConversationCard({
    super.key,
    this.color = AppColors.primaryGreen,
    required this.chat,
  });
  Chat chat;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => ConversationDetailScreen(
                    id: chat,
                  )),
        );
        /*context.pushNamed(
          'conversation_detail',
          pathParameters: {
            'id': '1',
          },
        );*/
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: Paddings.base,
          vertical: Spacing.xsmall,
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 27,
              backgroundColor: AppColors.primaryGray,
              backgroundImage: NetworkImage(
                chat.image,
              ),
            ),
            SizedBox(width: Spacing.base),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    chat.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: FontSizes.lg,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    chat.message,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: Spacing.xxsmall),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  chat.lastMessageTime,
                  style: TextStyle(
                    color: Colors.black54,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    chat.unseenCount.toString(),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: FontSizes.xs,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
