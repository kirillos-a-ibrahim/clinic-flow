class Prescription {
  const Prescription({
    required this.id,
    required this.medicationName,
    required this.date,
    this.fileUrl,
    this.notes,
  });

  final String id;
  final String medicationName;
  final DateTime date;
  final String? fileUrl;
  final String? notes;
}

class LabReport {
  const LabReport({
    required this.id,
    required this.title,
    required this.date,
    this.fileUrl,
    this.notes,
  });

  final String id;
  final String title;
  final DateTime date;
  final String? fileUrl;
  final String? notes;
}

class Patient {
  const Patient({
    required this.id,
    required this.code,
    required this.name,
    required this.age,
    this.gender = '',
    required this.bloodType,
    this.condition,
    this.avatarUrl,
    this.isActiveConsultation = false,
    this.consultationRoom,
    this.isCoverageVerified = false,
    this.prescriptions = const [],
    this.labReports = const [],
  });

  final String id;
  final String code;
  final String name;
  final int age;
  final String gender;
  final String bloodType;
  final String? condition;
  final String? avatarUrl; 
  final bool isActiveConsultation;
  final String? consultationRoom;
  final bool isCoverageVerified;
  final List<Prescription> prescriptions;
  final List<LabReport> labReports;

  int get prescriptionsCount => prescriptions.length;
  int get labsCount => labReports.length;

  String get initials {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '?';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return (parts[0][0] + parts[1][0]).toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }
}