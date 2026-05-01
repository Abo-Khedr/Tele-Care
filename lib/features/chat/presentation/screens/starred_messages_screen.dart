import 'package:tele_care/core/cubits/auth/auth_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tele_care/features/chat/presentation/cubit/chat_cubit.dart';
import 'package:tele_care/features/chat/data/models/chat_model.dart';
import '../../../../core/theme/app_colors.dart';
import '../widgets/message_bubble.dart';
import 'package:easy_localization/easy_localization.dart';

class StarredMessagesScreen extends StatelessWidget {
  final String chatId;

  const StarredMessagesScreen({super.key, required this.chatId});

  @override
  Widget build(BuildContext context) {
    final chatCubit = context.read<ChatCubit>();
    final currentUser = context.read<AuthCubit>().state.currentUser;

    if (currentUser == null) return const SizedBox();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text(context.tr('starred_messages')),
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.surface),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: StreamBuilder<List<ChatMessage>>(
        stream: chatCubit.getChatMessages(chatId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final allMessages = snapshot.data ?? [];
          final starredMessages = allMessages.where((m) => m.isStarred).toList();

          if (starredMessages.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.star_border, size: 64, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  Text(
                    context.tr('no_starred_messages'),
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: starredMessages.length,
            itemBuilder: (context, index) {
              final message = starredMessages[index];
              final isMe = message.senderId == currentUser.uid;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: MessageBubble(
                  message: message,
                  isMe: isMe,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
