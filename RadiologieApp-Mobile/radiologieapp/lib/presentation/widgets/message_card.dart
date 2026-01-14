import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:radiologieapp/config/theme/paddings.dart';
import 'package:radiologieapp/config/theme/spacing.dart';
import 'package:flutter/material.dart';

class MessageCard extends StatelessWidget {
  const MessageCard({
    super.key,
    required this.isMe,
    required this.message,
    required this.isAfterMe,
    this.color = AppColors.primaryGreen,
  });

  final bool isMe;
  final String message;
  final bool isAfterMe;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(
        bottom: isAfterMe ? 4 : 12,
        top: 0,
        left: 12,
        right: 12,
      ),
      child: Row(
        children: [
          if (!isMe && !isAfterMe) ...[
            const CircleAvatar(
              radius: 20,
              backgroundColor: AppColors.primaryLightGray,
              backgroundImage: NetworkImage(
                'https://img.freepik.com/premium-vector/man-professional-doctor-avatar-vector-illustration-design_24877-18176.jpg',
              ),
            ),
          ],
          if (!isMe && isAfterMe) const SizedBox(width: 40),
          SizedBox(width: isMe ? Spacing.doubleExtraLarge : 8),
          Expanded(
            child: Align(
              alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
              child: Stack(
                children: [
                  Container(
                    padding: EdgeInsets.only(
                      top: Paddings.base,
                      bottom: 20,
                      left: Paddings.base,
                      right: Paddings.base,
                    ),
                    decoration: BoxDecoration(
                      color: isMe
                          ? color.withOpacity(0.7)
                          : AppColors.primaryLightGray,
                      borderRadius: BorderRadius.only(
                        bottomLeft: const Radius.circular(16),
                        bottomRight: const Radius.circular(16),
                        topLeft: isMe ? const Radius.circular(16) : Radius.zero,
                        topRight:
                            isMe ? Radius.zero : const Radius.circular(16),
                      ),
                    ),
                    child: Text(
                      message,
                      style: TextStyle(
                        color: isMe ? Colors.white : Colors.black,
                      ),
                    ),
                  ),

                  /// time
                  Positioned(
                    bottom: 4,
                    right: 8,
                    child: Text(
                      '2:02 PM',
                      style: TextStyle(
                        color: isMe ? Colors.white : Colors.black,
                        fontSize: FontSizes.xxs,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
