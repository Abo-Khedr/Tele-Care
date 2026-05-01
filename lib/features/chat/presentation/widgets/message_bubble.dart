import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:iconsax/iconsax.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:tele_care/features/chat/data/models/chat_model.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_styles.dart';
import 'audio_player_widget.dart';

class MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final bool isMe;
  final VoidCallback? onLongPress;
  final VoidCallback? onReplyTap;
  final ChatMessage? repliedMessage;

  const MessageBubble({
    super.key,
    required this.message,
    required this.isMe,
    this.onLongPress,
    this.onReplyTap,
    this.repliedMessage,
  });

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    
    return Align(
      alignment: isMe ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
      child: GestureDetector(
        onLongPress: onLongPress,
        child: Container(
          margin: EdgeInsets.only(
            bottom: 6, 
            left: isMe ? 60 : 16, 
            right: isMe ? 16 : 60,
            top: 6,
          ),
          child: Column(
            crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              // Replied Message Preview
              if (repliedMessage != null) _buildReplyPreview(context),
              
              // Main Message Container
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  gradient: isMe ? AppColors.headerGradient : null,
                  color: isMe ? null : AppColors.surface,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(20),
                    topRight: const Radius.circular(20),
                    bottomLeft: isMe ? const Radius.circular(20) : const Radius.circular(4),
                    bottomRight: isMe ? const Radius.circular(4) : const Radius.circular(20),
                  ),
                  boxShadow: AppColors.cardShadowOf(context),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Content Types
                    if (message.type == 'image' && message.fileUrl != null)
                      _buildImageMessage(context)
                    else if (message.type == 'file' && message.fileUrl != null)
                      _buildFileMessage(context)
                    else if (message.type == 'voice' && message.fileUrl != null)
                      AudioPlayerWidget(url: message.fileUrl!, isMe: isMe)
                    else
                      Text(
                        message.text,
                        style: AppTextStyles.bodyLarge.copyWith(
                          color: isMe ? AppColors.surface : AppColors.textPrimary,
                          fontSize: 14,
                          height: 1.4,
                        ),
                      ),
                    
                    const SizedBox(height: 6),
                    
                    // Metadata Row (Time + Status + Star)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (message.isStarred)
                          const Padding(
                            padding: EdgeInsetsDirectional.only(start: 4, end: 4),
                            child: Icon(Iconsax.star5, color: Colors.amber, size: 12),
                          ),
                        Text(
                          DateFormat('h:mm a', locale).format(message.timestamp),
                          style: AppTextStyles.captionText.copyWith(
                            color: isMe ? AppColors.surface.withValues(alpha: 0.7) : AppColors.textHint,
                          ),
                        ),
                        if (isMe) ...[
                          const SizedBox(width: 4),
                          Icon(
                            message.isRead ? Icons.done_all : Icons.done,
                            size: 14,
                            color: message.isRead ? AppColors.surface : AppColors.surface60,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReplyPreview(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border(
          right: isMe ? const BorderSide(color: AppColors.primary, width: 4) : BorderSide.none,
          left: isMe ? BorderSide.none : const BorderSide(color: AppColors.primary, width: 4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            repliedMessage!.senderId == message.senderId ? context.tr('you') : '...',
            style: AppTextStyles.labelSmall.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold),
          ),
          Text(
            repliedMessage!.text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildImageMessage(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: CachedNetworkImage(
            imageUrl: message.fileUrl!,
            placeholder: (context, url) => Container(
              height: 200,
              width: 200,
              decoration: BoxDecoration(
                color: AppColors.scaffoldBackground,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Center(child: CircularProgressIndicator()),
            ),
            errorWidget: (context, url, error) => const Icon(Icons.broken_image_rounded),
            fit: BoxFit.cover,
          ),
        ),
        if (message.text.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            message.text,
            style: AppTextStyles.bodyMedium.copyWith(
              color: isMe ? AppColors.surface : AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildFileMessage(BuildContext context) {
    return InkWell(
      onTap: () => _launchURL(message.fileUrl!),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isMe ? AppColors.surface.withValues(alpha: 0.15) : AppColors.bgLight,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(color: AppColors.surface, shape: BoxShape.circle),
              child: Icon(Iconsax.document_text, color: isMe ? AppColors.primary : AppColors.secondary, size: 20),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message.fileName ?? context.tr('attachment'),
                    style: AppTextStyles.labelLarge.copyWith(
                      color: isMe ? AppColors.surface : AppColors.textPrimary,
                      decoration: TextDecoration.underline,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'PDF / Document',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _launchURL(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }
}
