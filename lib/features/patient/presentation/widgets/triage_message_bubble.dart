import 'package:easy_localization/easy_localization.dart';
import 'package:tele_care/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tele_care/core/localization/app_localizations.dart';

class TriageMessageBubble extends StatelessWidget {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  const TriageMessageBubble({
    super.key,
    required this.text,
    required this.isUser,
    required this.timestamp,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isUser ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.8),
        decoration: BoxDecoration(
          color: isUser ? AppColors.primary : AppColors.surfaceOf(context),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: isUser ? const Radius.circular(20) : const Radius.circular(4),
            bottomRight: isUser ? const Radius.circular(4) : const Radius.circular(20),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.textPrimaryOf(context).withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildContent(context),
            const SizedBox(height: 4),
            Text(
              DateFormat('hh:mm a', Localizations.localeOf(context).languageCode).format(timestamp),
              style: GoogleFonts.cairo(
                fontSize: 10,
                color: isUser ? AppColors.surface.withValues(alpha: 0.7) : AppColors.textLightOf(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    if (isUser) {
      return Text(
        text,
        style: GoogleFonts.cairo(
          color: AppColors.surface,
          fontSize: 15,
          height: 1.5,
        ),
      );
    }

    // Bot message parsing for localization
    if (text.contains('|')) {
      final parts = text.split('|');
      if (parts[0] == 'ai_specialty_suggestion') {
        final specialty = parts[1];
        return RichText(
          text: TextSpan(
            style: GoogleFonts.cairo(
              color: AppColors.textPrimaryOf(context),
              fontSize: 15,
              height: 1.5,
            ),
            children: [
              TextSpan(text: '${context.tr('ai_specialty_suggestion')} '),
              TextSpan(
                text: context.trSpecialty(specialty),
                style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
              ),
              TextSpan(text: context.tr('ai_specialty_suggestion_suffix')),
            ],
          ),
        );
      }
    }

    // Regular direct translation keys or plain text
    final translated = context.tr(text);
    return Text(
      translated,
      style: GoogleFonts.cairo(
        color: AppColors.textPrimaryOf(context),
        fontSize: 15,
        height: 1.5,
      ),
    );
  }
}

