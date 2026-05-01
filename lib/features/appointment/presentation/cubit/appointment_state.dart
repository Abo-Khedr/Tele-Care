import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:tele_care/features/appointment/data/models/appointment.dart';

class AppointmentState extends Equatable {
  final List<Appointment> appointments;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final String? errorMessage;
  final String? successMessage;
  final DocumentSnapshot? lastDocument;
  final bool? currentIsUpcoming;

  const AppointmentState({
    this.appointments = const [],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.errorMessage,
    this.successMessage,
    this.lastDocument,
    this.currentIsUpcoming,
    this.todayCount = 0,
    this.pendingCount = 0,
    this.confirmedCount = 0,
  });

  final int todayCount;
  final int pendingCount;
  final int confirmedCount;

  AppointmentState copyWith({
    List<Appointment>? appointments,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    String? errorMessage,
    String? successMessage,
    DocumentSnapshot? lastDocument,
    bool? currentIsUpcoming,
    int? todayCount,
    int? pendingCount,
    int? confirmedCount,
  }) {
    return AppointmentState(
      appointments: appointments ?? this.appointments,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      errorMessage: errorMessage,
      successMessage: successMessage,
      lastDocument: lastDocument ?? this.lastDocument,
      currentIsUpcoming: currentIsUpcoming ?? this.currentIsUpcoming,
      todayCount: todayCount ?? this.todayCount,
      pendingCount: pendingCount ?? this.pendingCount,
      confirmedCount: confirmedCount ?? this.confirmedCount,
    );
  }

  @override
  List<Object?> get props => [
        appointments,
        isLoading,
        isLoadingMore,
        hasMore,
        errorMessage,
        successMessage,
        lastDocument,
        currentIsUpcoming,
        todayCount,
        pendingCount,
        confirmedCount,
      ];
}
