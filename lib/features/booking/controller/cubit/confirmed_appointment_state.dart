enum ConfirmedStatus { loading, loaded, empty, error }

class AppointmentInfo {
  final String id;
  final String doctorName;
  final String specialty;
  final String doctorPhoto;
  final String status;
  final DateTime time;

  const AppointmentInfo({
    required this.id,
    required this.doctorName,
    required this.specialty,
    this.doctorPhoto = '',
    this.status = 'waiting',
    required this.time,
  });
}

class ConfirmedAppointmentState {
  final ConfirmedStatus status;
  final AppointmentInfo? appointment;
  final bool isBusy;
  final String? message;
  final String patientName;
  final String patientPhoto;
  final bool hasUnreadNotifications;

  const ConfirmedAppointmentState({
    this.status = ConfirmedStatus.loading,
    this.appointment,
    this.isBusy = false,
    this.message,
    this.patientName = '',
    this.patientPhoto = '',
    this.hasUnreadNotifications = false,
  });

  ConfirmedAppointmentState copyWith({
    ConfirmedStatus? status,
    AppointmentInfo? appointment,
    bool clearAppointment = false,
    bool? isBusy,
    String? message,
    bool clearMessage = false,
    String? patientName,
    String? patientPhoto,
    bool? hasUnreadNotifications,
  }) {
    return ConfirmedAppointmentState(
      status: status ?? this.status,
      appointment: clearAppointment ? null : (appointment ?? this.appointment),
      isBusy: isBusy ?? this.isBusy,
      message: clearMessage ? null : (message ?? this.message),
      patientName: patientName ?? this.patientName,
      patientPhoto: patientPhoto ?? this.patientPhoto,
      hasUnreadNotifications:
          hasUnreadNotifications ?? this.hasUnreadNotifications,
    );
  }
}
