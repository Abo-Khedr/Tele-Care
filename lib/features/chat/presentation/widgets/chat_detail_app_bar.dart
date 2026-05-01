import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tele_care/features/chat/presentation/cubit/chat_cubit.dart';
import 'package:tele_care/features/doctor/presentation/cubit/doctor_cubit.dart';
import 'package:tele_care/core/cubits/auth/auth_cubit.dart';
import 'package:tele_care/features/chat/data/models/chat_model.dart';
import '../../../../widgets/user_avatar.dart';
import '../../../clinical/presentation/screens/medical_record_screen.dart';
import '../screens/starred_messages_screen.dart';
import '../widgets/chat_search_delegate.dart';

class ChatDetailAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String chatId;
  final String otherName;
  final String? otherImage;
  final String otherId;
  final String? otherSpecialization;
  final ChatRoom? chatRoom;

  const ChatDetailAppBar({
    super.key,
    required this.chatId,
    required this.otherName,
    this.otherImage,
    required this.otherId,
    this.otherSpecialization,
    this.chatRoom,
  });

  @override
  Widget build(BuildContext context) {
    final currentUser = context.watch<AuthCubit>().state.currentUser;
    if (currentUser == null) return AppBar();

    final isBlocked = chatRoom?.status == 'blocked';
    final isClosed = chatRoom?.status == 'closed';
    final isActive = chatRoom?.status == 'active';
    final isDoctor = currentUser.role == 'doctor';

    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.surface),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: Row(
        children: [
          UserAvatar(
            name: otherName,
            imageUrl: otherImage,
            size: 36,
            fontSize: 14,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  otherName,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.surface,
                        fontWeight: FontWeight.w700,
                      ),
                  overflow: TextOverflow.ellipsis,
                ),
                if (isBlocked)
                  Text(
                    context.tr('rejected'),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.surface.withValues(alpha: 0.8),
                        ),
                  )
                else if (isClosed)
                  Text(
                    context.tr('consultation_closed'),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.surface.withValues(alpha: 0.8),
                        ),
                  )
                else if (isActive)
                  Text(
                    context.tr('consultation_active'),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.surface.withValues(alpha: 0.8),
                        ),
                  ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        if (isActive || isClosed || chatRoom?.archivedBy.contains(currentUser.uid) == true)
          _buildPopupMenu(context, isDoctor, isActive, isClosed, currentUser.uid),
        IconButton(
          icon: const Icon(Icons.history_edu, color: AppColors.surface),
          onPressed: () => _navigateToMedicalRecords(context, isDoctor, currentUser.uid),
          tooltip: context.tr('medical_file'),
        ),
        IconButton(
          icon: const Icon(Icons.search, color: AppColors.surface),
          onPressed: () => _showSearch(context),
        ),
      ],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.headerGradient,
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(20),
            bottomRight: Radius.circular(20),
          ),
        ),
      ),
    );
  }

  Widget _buildPopupMenu(
    BuildContext context,
    bool isDoctor,
    bool isActive,
    bool isClosed,
    String currentUserId,
  ) {
    return PopupMenuButton<String>(
      onSelected: (value) => _handleMenuAction(context, value, currentUserId),
      icon: const Icon(Icons.more_vert, color: AppColors.surface),
      itemBuilder: (context) {
        final isArchived = chatRoom?.archivedBy.contains(currentUserId) ?? false;
        return [
          if (isDoctor && isActive) ...[
            PopupMenuItem(
              value: 'close',
              child: Row(
                children: [
                  const Icon(Icons.done_all, color: Colors.green, size: 20),
                  const SizedBox(width: 8),
                  Text(context.tr('end_chat')),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'block',
              child: Row(
                children: [
                  const Icon(Icons.block, color: Colors.red, size: 20),
                  const SizedBox(width: 8),
                  Text(context.tr('block_patient')),
                ],
              ),
            ),
          ],
          if (isDoctor && isClosed)
            PopupMenuItem(
              value: 'reopen',
              child: Row(
                children: [
                  const Icon(Icons.refresh, color: AppColors.primary, size: 20),
                  const SizedBox(width: 8),
                  Text(context.tr('reopen_chat')),
                ],
              ),
            ),
          if (!isArchived)
            PopupMenuItem(
              value: 'archive',
              child: Row(
                children: [
                  const Icon(Icons.archive_outlined, color: Colors.orange, size: 20),
                  const SizedBox(width: 8),
                  Text(context.tr('archive')),
                ],
              ),
            )
          else
            PopupMenuItem(
              value: 'unarchive',
              child: Row(
                children: [
                  const Icon(Icons.unarchive_outlined, color: AppColors.primary, size: 20),
                  const SizedBox(width: 8),
                  Text(context.tr('unarchive')),
                ],
              ),
            ),
          PopupMenuItem(
            value: 'starred',
            child: Row(
              children: [
                const Icon(Icons.star, color: Colors.orange, size: 20),
                const SizedBox(width: 8),
                Text(context.tr('starred_messages')),
              ],
            ),
          ),
        ];
      },
    );
  }

  Future<void> _handleMenuAction(
    BuildContext context,
    String action,
    String currentUserId,
  ) async {
    final chatCubit = context.read<ChatCubit>();

    switch (action) {
      case 'close':
        final confirm = await _showConfirmDialog(
          context,
          context.tr('end_chat'),
          context.tr('end_chat_confirm'),
        );
        if (confirm == true) {
          chatCubit.updateStatus(chatId, 'closed');
        }
        break;

      case 'reopen':
        final confirm = await _showConfirmDialog(
          context,
          context.tr('reopen_chat'),
          context.tr('reopen_chat_confirm'),
        );
        if (confirm == true) {
          chatCubit.updateStatus(chatId, 'active');
        }
        break;

      case 'block':
        final confirm = await _showConfirmDialog(
          context,
          context.tr('block_patient'),
          context.tr('block_patient_confirm'),
        );
        if (confirm == true) {
          chatCubit.updateStatus(chatId, 'blocked', blockedBy: currentUserId);
        }
        break;

      case 'archive':
        chatCubit.archiveChat(chatId, currentUserId);
        Navigator.pop(context);
        break;

      case 'unarchive':
        chatCubit.unarchiveChat(chatId, currentUserId);
        break;

      case 'starred':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => StarredMessagesScreen(chatId: chatId),
          ),
        );
        break;
    }
  }

  void _navigateToMedicalRecords(BuildContext context, bool isDoctor, String currentUserId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MedicalRecordScreen(
          patientId: chatRoom?.patientId ?? otherId,
          doctorId: chatRoom?.doctorId ?? currentUserId,
          patientName: chatRoom?.patientName ?? otherName,
          specialization: isDoctor
              ? (context.read<DoctorCubit>().state.mainDoctor?.specialization ?? '')
              : (otherSpecialization ?? ''),
          isDoctor: isDoctor,
        ),
      ),
    );
  }

  void _showSearch(BuildContext context) {
    showSearch(
      context: context,
      delegate: ChatSearchDelegate(
        chatId: chatId,
        chatCubit: context.read<ChatCubit>(),
      ),
    );
  }

  Future<bool?> _showConfirmDialog(
    BuildContext context,
    String title,
    String content,
  ) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.tr('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              context.tr('confirm'),
              style: const TextStyle(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

