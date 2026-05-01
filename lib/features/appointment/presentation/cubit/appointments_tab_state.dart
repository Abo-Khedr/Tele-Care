import 'package:equatable/equatable.dart';
import 'package:tele_care/features/appointment/data/models/appointment.dart';

enum AppointmentsTabStatus { initial, loading, success, failure }

class AppointmentsTabState extends Equatable {
  final AppointmentsTabStatus status;
  final List<Appointment> appointments;
  final int selectedTab; // 0 for Upcoming, 1 for Past
  final bool hasMore;
  final bool isLoadingMore;
  final String? errorMessage;
  final int upcomingCount;
  final int pastCount;

  const AppointmentsTabState({
    this.status = AppointmentsTabStatus.initial,
    this.appointments = const [],
    this.selectedTab = 0,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.errorMessage,
    this.upcomingCount = 0,
    this.pastCount = 0,
  });

  AppointmentsTabState copyWith({
    AppointmentsTabStatus? status,
    List<Appointment>? appointments,
    int? selectedTab,
    bool? hasMore,
    bool? isLoadingMore,
    String? errorMessage,
    int? upcomingCount,
    int? pastCount,
  }) {
    return AppointmentsTabState(
      status: status ?? this.status,
      appointments: appointments ?? this.appointments,
      selectedTab: selectedTab ?? this.selectedTab,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorMessage: errorMessage ?? this.errorMessage,
      upcomingCount: upcomingCount ?? this.upcomingCount,
      pastCount: pastCount ?? this.pastCount,
    );
  }

  @override
  List<Object?> get props => [
        status,
        appointments,
        selectedTab,
        hasMore,
        isLoadingMore,
        errorMessage,
        upcomingCount,
        pastCount,
      ];
}
