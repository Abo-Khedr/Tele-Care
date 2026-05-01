import 'package:equatable/equatable.dart';
import 'package:tele_care/features/doctor/data/models/doctor.dart';

class ChatMessage extends Equatable {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({
    required this.text, 
    required this.isUser,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  @override
  List<Object?> get props => [text, isUser, timestamp];
}

class AiTriageState extends Equatable {
  final List<ChatMessage> messages;
  final bool isTyping;
  final List<Doctor> suggestedDoctors;
  final String? error;

  const AiTriageState({
    this.messages = const [],
    this.isTyping = false,
    this.suggestedDoctors = const [],
    this.error,
  });

  AiTriageState copyWith({
    List<ChatMessage>? messages,
    bool? isTyping,
    List<Doctor>? suggestedDoctors,
    String? error,
    bool clearError = false,
  }) {
    return AiTriageState(
      messages: messages ?? this.messages,
      isTyping: isTyping ?? this.isTyping,
      suggestedDoctors: suggestedDoctors ?? this.suggestedDoctors,
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props => [messages, isTyping, suggestedDoctors, error];
}
