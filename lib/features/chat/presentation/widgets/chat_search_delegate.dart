import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tele_care/features/chat/presentation/cubit/chat_cubit.dart';
import 'package:tele_care/features/chat/presentation/cubit/chat_state.dart';

import 'message_bubble.dart';

class ChatSearchDelegate extends SearchDelegate {
  final String chatId;
  final ChatCubit chatCubit;

  ChatSearchDelegate({
    required this.chatId,
    required this.chatCubit,
  });

  @override
  String get searchFieldLabel => 'بحث في الرسائل...';

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
          chatCubit.clearSearch();
        },
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back_ios_new_rounded),
      onPressed: () {
        close(context, null);
        chatCubit.clearSearch();
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    if (query.trim().isEmpty) return const SizedBox();
    
    chatCubit.searchMessages(chatId, query);

    return BlocBuilder<ChatCubit, ChatState>(
      bloc: chatCubit,
      builder: (context, state) {
        if (state.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final results = state.searchResults;

        if (results.isEmpty) {
          return const Center(child: Text('لا توجد نتائج'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: results.length,
          itemBuilder: (context, index) {
            final message = results[index];
            return MessageBubble(
              message: message,
              isMe: true, // Fixed for preview in search
            );
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return const Center(
      child: Text('ابحث عن نص رسالة أو اسم ملف'),
    );
  }
}
