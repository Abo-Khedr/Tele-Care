import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tele_care/features/chat/presentation/cubit/chat_cubit.dart';
import 'package:tele_care/core/cubits/auth/auth_cubit.dart';
import 'package:tele_care/features/doctor/presentation/cubit/doctor_cubit.dart';
import 'package:tele_care/features/chat/data/models/chat_model.dart';
import '../../../../../widgets/custom_app_bar.dart';
import '../widgets/chat_list_item.dart';
import 'chat_detail_screen.dart';

class ArchivedChatsScreen extends StatelessWidget {
  const ArchivedChatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    final chatCubit = context.read<ChatCubit>();
    final currentUser = authState.currentUser;

    if (currentUser == null) return const SizedBox();

    final isDoctor = currentUser.role == 'doctor';
    final doctorState = context.watch<DoctorCubit>().state;
    
    // Always use the authenticated user's UID for fetching chats to satisfy Firestore security rules
    final String chatUserId = currentUser.uid;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: const CustomAppBar(
        title: 'المحادثات المؤرشفة',
        showBackButton: true,
      ),
      body: StreamBuilder<List<ChatRoom>>(
        stream: chatCubit.getUserChats(chatUserId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final allChats = snapshot.data ?? [];
          final chats = allChats.where((chat) => chat.archivedBy.contains(currentUser.uid)).toList();

          if (chats.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.archive_outlined, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text('لا توجد محادثات مؤرشفة', style: Theme.of(context).textTheme.bodyLarge),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: chats.length,
            itemBuilder: (context, index) {
              final chat = chats[index];
              final otherName = isDoctor ? chat.patientName : chat.doctorName;
              final otherImage = isDoctor ? chat.patientImage : chat.doctorImage;

              return ChatListItem(
                otherName: otherName,
                otherImage: otherImage,
                lastMessage: chat.lastMessage,
                lastMessageTime: chat.lastMessageTime,
                unreadCount: 0, // Usually unread not relevant for archived or we show it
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
