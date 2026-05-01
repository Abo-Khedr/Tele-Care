import 'package:equatable/equatable.dart';

class PatientHomeState extends Equatable {
  final int selectedIndex;
  final bool isInitializing;
  final String? errorMessage;

  const PatientHomeState({
    this.selectedIndex = 0,
    this.isInitializing = false,
    this.errorMessage,
  });

  PatientHomeState copyWith({
    int? selectedIndex,
    bool? isInitializing,
    String? errorMessage,
  }) {
    return PatientHomeState(
      selectedIndex: selectedIndex ?? this.selectedIndex,
      isInitializing: isInitializing ?? this.isInitializing,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [selectedIndex, isInitializing, errorMessage];
}
