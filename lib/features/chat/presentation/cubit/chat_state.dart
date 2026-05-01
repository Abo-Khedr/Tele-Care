import 'package:equatable/equatable.dart';
import 'package:tele_care/features/chat/data/models/chat_model.dart';

class ChatState extends Equatable {
  final bool isLoading;
  final String? errorMessage;
  final List<ChatMessage> searchResults;

  const ChatState({
    this.isLoading = false,
    this.errorMessage,
    this.searchResults = const [],
  });

  ChatState copyWith({
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    List<ChatMessage>? searchResults,
  }) {
    return ChatState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      searchResults: searchResults ?? this.searchResults,
    );
  }

  @override
  List<Object?> get props => [isLoading, errorMessage, searchResults];
}
