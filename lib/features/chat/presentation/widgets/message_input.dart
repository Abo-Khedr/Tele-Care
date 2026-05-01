import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:tele_care/core/theme/app_colors.dart';
import 'package:tele_care/core/theme/app_text_styles.dart';

class MessageInput extends StatefulWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  final VoidCallback? onAttach;

  const MessageInput({
    super.key,
    required this.controller,
    required this.onSend,
    this.onAttach,
  });

  @override
  State<MessageInput> createState() => _MessageInputState();
}

class _MessageInputState extends State<MessageInput> {
  bool _canSend = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    final isNotEmpty = widget.controller.text.trim().isNotEmpty;
    if (isNotEmpty != _canSend) {
      setState(() => _canSend = isNotEmpty);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        boxShadow: AppColors.cardShadowOf(context),
      ),
      child: Row(
        children: [

          // Input Field
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.scaffoldBackground,
                borderRadius: BorderRadius.circular(28),
              ),
              child: TextField(
                controller: widget.controller,
                style: AppTextStyles.bodyLarge.copyWith(fontSize: 13),
                decoration: InputDecoration(
                  hintText: context.tr('type_message_hint'), 
                  hintStyle: AppTextStyles.bodyMedium.copyWith(color: AppColors.textLight),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
                textInputAction: TextInputAction.send,
                onSubmitted: (_) {
                  if (_canSend) widget.onSend();
                },
              ),
            ),
          ),
          const SizedBox(width: 12),
          
          // Send Button
          GestureDetector(
            onTap: _canSend ? widget.onSend : null,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: _canSend ? AppColors.headerGradient : null,
                color: _canSend ? null : AppColors.scaffoldBackground,
                shape: BoxShape.circle,
                boxShadow: _canSend ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ] : null,
              ),
              child: Icon(
                Iconsax.send_1, 
                color: _canSend ? AppColors.surface : AppColors.textLight, 
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
