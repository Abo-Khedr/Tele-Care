import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tele_care/features/chat/presentation/cubit/chat_cubit.dart';
import 'package:tele_care/features/chat/data/models/chat_model.dart';
import '../../../../core/theme/app_colors.dart';
import 'package:easy_localization/easy_localization.dart';

class PinnedMessageBar extends StatelessWidget {
  final String chatId;
  final ChatRoom chatRoom;

  const PinnedMessageBar({
    super.key,
    required this.chatId,
    required this.chatRoom,
  });

  @override
  Widget build(BuildContext context) {
    if (chatRoom.pinnedMessageId == null || chatRoom.pinnedMessageId!.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
      ),
      child: Row(
        children: [
          const Icon(Icons.push_pin, size: 16, color: AppColors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  context.tr('pinned_message'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Text(
                  chatRoom.pinnedMessageText ?? '',
                  style: Theme.of(context).textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 18),
            onPressed: () => context.read<ChatCubit>().unpinMessage(chatId),
          ),
        ],
      ),
    );
  }
}
