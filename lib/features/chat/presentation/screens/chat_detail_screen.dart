import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';

import 'package:tele_care/features/chat/presentation/cubit/chat_cubit.dart';
import 'package:tele_care/core/cubits/auth/auth_cubit.dart';
import 'package:tele_care/features/chat/data/models/chat_model.dart';
import 'package:tele_care/features/chat/presentation/widgets/chat_search_delegate.dart';
import '../../../../../widgets/user_avatar.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_styles.dart';

import '../widgets/message_bubble.dart';
import '../widgets/message_input.dart';
import '../widgets/pinned_message_bar.dart';
import '../widgets/typing_indicator.dart';

class ChatDetailScreen extends StatefulWidget {
  final String chatId;
  final String otherName;
  final String? otherImage;
  final String otherId;

  const ChatDetailScreen({
    super.key,
    required this.chatId,
    required this.otherName,
    this.otherImage,
    required this.otherId,
  });

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  ChatMessage? _replyingTo;
  bool _isMarkingAsRead = false;

  @override
  void initState() {
    super.initState();
    _markAsRead();
  }

  void _markAsRead() {
    if (_isMarkingAsRead) return;
    _isMarkingAsRead = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authState = context.read<AuthCubit>().state;
      if (authState.currentUser != null) {
        context.read<ChatCubit>().markAsRead(widget.chatId, authState.currentUser!.uid);
      }
      _isMarkingAsRead = false;
    });
  }

  // Media pick removed per user request


  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;

    final authState = context.read<AuthCubit>().state;
    final chatCubit = context.read<ChatCubit>();
    final currentUser = authState.currentUser;

    if (currentUser != null) {
      chatCubit.sendMessage(
        chatId: widget.chatId,
        senderId: currentUser.uid,
        text: _messageController.text.trim(),
        receiverId: widget.otherId,
        senderName: currentUser.name,
      );
      
      _messageController.clear();
      setState(() => _replyingTo = null);
      
      if (_scrollController.hasClients) {
        _scrollController.animateTo(0, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    final chatCubit = context.read<ChatCubit>();
    final currentUser = authState.currentUser;

    if (currentUser == null) return const SizedBox.shrink();

    return StreamBuilder<ChatRoom?>(
      stream: chatCubit.getChatRoom(widget.chatId),
      builder: (context, chatSnapshot) {
        final chatRoom = chatSnapshot.data;
        final isActive = chatRoom?.status == 'active';


        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: _buildAppBar(context, chatRoom, currentUser),
          body: Column(
            children: [
              // Pinned Message Bar
              if (chatRoom != null) 
                PinnedMessageBar(chatId: widget.chatId, chatRoom: chatRoom),

              // Chat Messages
              Expanded(
                child: StreamBuilder<List<ChatMessage>>(
                  stream: chatCubit.getChatMessages(widget.chatId),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final messages = snapshot.data ?? [];
                    if (messages.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Iconsax.message_text, size: 64, color: AppColors.border),
                            const SizedBox(height: 16),
                            Text(context.tr('no_data'), style: AppTextStyles.bodyMedium),
                          ],
                        ),
                      );
                    }

                        if (messages.isNotEmpty && messages.first.senderId != currentUser.uid && !messages.first.isRead) {
                          _markAsRead();
                        }

                        return ListView.builder(
                          controller: _scrollController,
                          reverse: true,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                          itemCount: messages.length,
                          itemBuilder: (context, index) {
                            final message = messages[index];
                            final isMe = message.senderId == currentUser.uid;
                            return MessageBubble(
                              message: message,
                              isMe: isMe,
                              onLongPress: () => _showLongPressMenu(context, message, isMe, chatRoom),
                            );
                          },
                        );
                  },
                ),
              ),

              // Typing Indicator Bar (Restored Feature)
              _buildTypingIndicator(currentUser.uid),

              // Reply Preview UI
              if (_replyingTo != null) _buildReplyBar(),

              // Input Area
              if (isActive)
                SafeArea(
                  child: MessageInput(
                    controller: _messageController,
                    onSend: _sendMessage,
                    onAttach: null, // Removed per user request
                  ),
                )
              else
                _buildClosedBanner(chatRoom?.status == 'blocked'),
            ],
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, ChatRoom? chatRoom, var currentUser) {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.transparent,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.headerGradient,
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(24),
            bottomRight: Radius.circular(24),
          ),
        ),
      ),
      leading: IconButton(
        icon: const Icon(Iconsax.arrow_left_2, color: AppColors.surface),
        onPressed: () => Navigator.pop(context),
      ),
      title: Row(
        children: [
          UserAvatar(name: widget.otherName, imageUrl: widget.otherImage, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.otherName,
                  style: GoogleFonts.cairo(color: AppColors.surface, fontSize: 16, fontWeight: FontWeight.w700),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  chatRoom?.status == 'active' ? context.tr('consultation_active') : context.tr('consultation_closed'),
                  style: TextStyle(color: AppColors.surface.withValues(alpha: 0.7), fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Iconsax.search_normal, color: AppColors.surface, size: 20),
          onPressed: () => showSearch(
            context: context,
            delegate: ChatSearchDelegate(chatId: widget.chatId, chatCubit: context.read<ChatCubit>()),
          ),
        ),
        _buildActionMenu(chatRoom, currentUser),
      ],
    );
  }

  Widget _buildActionMenu(ChatRoom? chatRoom, var currentUser) {
    final isDoctor = currentUser.role == 'doctor';
    return PopupMenuButton<String>(
      icon: const Icon(Iconsax.more, color: AppColors.surface),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onSelected: (val) => _handleMenuAction(val, chatRoom, currentUser),
      itemBuilder: (context) {
        final isArchived = chatRoom?.archivedBy.contains(currentUser.uid) ?? false;
        return [
          PopupMenuItem(
            value: isArchived ? 'unarchive' : 'archive', 
            child: Row(children: [
              Icon(isArchived ? Iconsax.archive_minus : Iconsax.archive_add), 
              const SizedBox(width: 8), 
              Text(isArchived ? context.tr('unarchive') : context.tr('archive'))
            ])
          ),
          PopupMenuItem(value: 'starred', child: Row(children: [const Icon(Iconsax.star), const SizedBox(width: 8), Text(context.tr('starred_messages'))])),
          if (isDoctor) ...[
            PopupMenuItem(value: 'close', child: Row(children: [const Icon(Iconsax.forbidden), const SizedBox(width: 8), Text(context.tr('close_chat'))])),
          ],
        ];
      },
    );
  }

  Widget _buildTypingIndicator(String currentUid) {
    // In catalog: "Typing Indicator"
    return StreamBuilder<bool>(
      stream: context.read<ChatCubit>().isOtherTyping(widget.chatId, currentUid),
      builder: (context, snapshot) {
        if (snapshot.data == true) {
          return const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Row(
              children: [
                TypingIndicator(),
              ],
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildReplyBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: AppColors.grey100,
      child: Row(
        children: [
          const Icon(Iconsax.undo, color: AppColors.primary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.tr('reply_to'), style: AppTextStyles.labelSmall.copyWith(color: AppColors.primary)),
                Text(_replyingTo!.text, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.bodySmall),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 20),
            onPressed: () => setState(() => _replyingTo = null),
          ),
        ],
      ),
    );
  }

  Widget _buildClosedBanner(bool isBlocked) {
    return Container(
      width: double.infinity,
      color: AppColors.surface,
      padding: const EdgeInsets.all(20),
      child: SafeArea(
        child: Text(
          isBlocked ? context.tr('chat_blocked_msg') : context.tr('chat_closed_msg'),
          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  void _showLongPressMenu(BuildContext context, ChatMessage message, bool isMe, ChatRoom? chatRoom) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Iconsax.undo),
              title: Text(context.tr('reply')),
              onTap: () {
                Navigator.pop(context);
                setState(() => _replyingTo = message);
              },
            ),
            ListTile(
              leading: Icon(chatRoom?.pinnedMessageId == message.id ? Iconsax.message_remove : Iconsax.message_2),
              title: Text(chatRoom?.pinnedMessageId == message.id ? context.tr('unpin') : context.tr('pin')),
              onTap: () {
                Navigator.pop(context);
                if (chatRoom?.pinnedMessageId == message.id) {
                  context.read<ChatCubit>().unpinMessage(widget.chatId);
                } else {
                  context.read<ChatCubit>().pinMessage(widget.chatId, message.id, message.text);
                }
              },
            ),
            ListTile(
              leading: Icon(message.isStarred ? Iconsax.star_slash : Iconsax.star),
              title: Text(message.isStarred ? context.tr('unstar') : context.tr('star')),
              onTap: () {
                Navigator.pop(context);
                context.read<ChatCubit>().toggleStarMessage(widget.chatId, message.id, !message.isStarred);
              },
            ),
            if (isMe)
              ListTile(
                leading: const Icon(Iconsax.trash, color: Colors.red),
                title: Text(context.tr('delete'), style: const TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  context.read<ChatCubit>().deleteMessage(widget.chatId, message.id);
                },
              ),
          ],
        ),
      ),
    );
  }

  void _handleMenuAction(String val, ChatRoom? chatRoom, var currentUser) {
     if (val == 'archive') {
       context.read<ChatCubit>().archiveChat(widget.chatId, currentUser.uid);
       Navigator.pop(context);
     } else if (val == 'unarchive') {
       context.read<ChatCubit>().unarchiveChat(widget.chatId, currentUser.uid);
     } else if (val == 'starred') {
       // Search for starred
     }
  }
}
