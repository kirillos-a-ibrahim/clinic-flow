class Prescription {
  const Prescription({
    required this.id,
    required this.medicationName,
    required this.date,
  });

  final String id;
  final String medicationName;
  final DateTime date;
}

class LabReport {
  const LabReport({required this.id, required this.title, required this.date});

  final String id;
  final String title;
  final DateTime date;
}

class Patient {
  // Adapter for the team's existing in-memory directory. This is not a
  // Firestore document parser: missing clinical facts stay unrecorded.
  factory Patient.fromDirectory(
    Map<String, dynamic> data, {
    bool? isActiveConsultation,
  }) => Patient(
    id: (data['uid'] ?? data['id'] ?? '').toString(),
    code: (data['code'] ?? 'Not recorded').toString(),
    name: data['name'] as String,
    age: int.parse(data['age'].toString()),
    gender: (data['gender'] ?? 'Not recorded').toString(),
    bloodType: (data['bloodGroup'] ?? 'Not recorded').toString(),
    avatarUrl: data['avatar'] as String?,
    isActiveConsultation: isActiveConsultation ?? data['isActive'] == true,
    consultationRoom: data['consultationRoom'] as String?,
    hasLoadedDocuments: false,
  );

  const Patient({
    required this.id,
    required this.code,
    required this.name,
    required this.age,
    required this.gender,
    required this.bloodType,
    this.condition,
    this.avatarUrl,
    this.isActiveConsultation = false,
    this.consultationRoom,
    this.isCoverageVerified = false,
    this.prescriptions = const [],
    this.labReports = const [],
    this.hasLoadedDocuments = true,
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
  final bool hasLoadedDocuments;

  int get prescriptionsCount => prescriptions.length;
  int get labsCount => labReports.length;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }
}
