import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tele_care/features/chat/presentation/cubit/chat_cubit.dart';
import 'package:tele_care/core/cubits/auth/auth_cubit.dart';
import 'package:tele_care/features/doctor/presentation/cubit/doctor_cubit.dart'; // Add this
import 'package:tele_care/features/chat/data/models/chat_model.dart';
import '../../../../../widgets/custom_app_bar.dart';
import '../widgets/chat_list_item.dart';
import 'chat_detail_screen.dart';
import 'archived_chats_screen.dart';
import '../../../../core/theme/app_colors.dart';

class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    final chatCubit = context.read<ChatCubit>();
    final currentUser = authState.currentUser;

    if (currentUser == null) {
      return Center(child: CircularProgressIndicator());
    }

    final doctorState = context.watch<DoctorCubit>().state;
    final isDoctor = currentUser.role == 'doctor';
    
    // Always use the authenticated user's UID for fetching chats to satisfy Firestore security rules
    final String chatUserId = currentUser.uid;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: CustomAppBar(
        title: context.tr('chat'),
        showBackButton: true,
        actions: [
          IconButton(
            icon: Icon(Icons.archive_outlined, color: AppColors.surface),
            onPressed: () => Navigator.push(
              context, 
              MaterialPageRoute(builder: (_) => const ArchivedChatsScreen())
            ),
            tooltip: context.tr('stay_tuned'), // Or specific "Archived" if I had it
          ),
        ],
      ),
      body: StreamBuilder<List<ChatRoom>>(
        stream: chatCubit.getUserChats(chatUserId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    context.tr('no_data'),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  if (chatUserId != currentUser.uid)
                     Padding(
                       padding: const EdgeInsets.only(top: 8.0),
                       child: Text('Debug: ID used $chatUserId', style: Theme.of(context).textTheme.bodySmall),
                     ),
                ],
              ),
            );
          }

          final allChats = snapshot.data!;
          final chats = allChats.where((chat) => !chat.archivedBy.contains(currentUser.uid)).toList();

          if (chats.isEmpty) {
             return Center(child: Text(context.tr('no_data'), style: TextStyle(color: Colors.grey)));
          }

          return ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: chats.length,
            itemBuilder: (context, index) {
              final chat = chats[index];
              // isDoctor is already defined above
              
              // Determine other party info
              final otherName = isDoctor ? chat.patientName : chat.doctorName;
              final otherImage = isDoctor ? chat.patientImage : chat.doctorImage;
              final unreadCount = chat.unreadCounts[currentUser.uid] ?? 0;

              return ChatListItem(
                otherName: otherName,
                otherImage: otherImage,
                lastMessage: chat.lastMessage,
                lastMessageTime: chat.lastMessageTime,
                unreadCount: unreadCount,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ChatDetailScreen(
                        chatId: chat.id,
                        otherName: otherName,
                        otherImage: otherImage,
                        otherId: isDoctor ? chat.patientId : chat.doctorId,
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
