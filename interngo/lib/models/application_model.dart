enum ApplicationStatus { pending, reviewed, shortlisted, accepted, rejected }

extension ApplicationStatusX on ApplicationStatus {
  String get label {
    switch (this) {
      case ApplicationStatus.pending:     return 'Pending';
      case ApplicationStatus.reviewed:    return 'Reviewed';
      case ApplicationStatus.shortlisted: return 'Shortlisted';
      case ApplicationStatus.accepted:    return 'Accepted';
      case ApplicationStatus.rejected:    return 'Rejected';
    }
  }
}

class ApplicationModel {
  final String id;
  final String internshipId;
  final String internshipTitle;
  final String company;
  final String applicantName;
  final String applicantEmail;
  final String applicantRole;
  final String coverLetter; // FIX 2: was missing, caused crash in applications_received_screen
  final ApplicationStatus status;
  final DateTime appliedDate;

  const ApplicationModel({
    required this.id,
    required this.internshipId,
    required this.internshipTitle,
    required this.company,
    required this.applicantName,
    required this.applicantEmail,
    this.applicantRole = 'Student',
    this.coverLetter = '',
    this.status = ApplicationStatus.pending,
    required this.appliedDate,
  });

  ApplicationModel copyWith({
    String? id,
    String? internshipId,
    String? internshipTitle,
    String? company,
    String? applicantName,
    String? applicantEmail,
    String? applicantRole,
    String? coverLetter,
    ApplicationStatus? status,
    DateTime? appliedDate,
  }) {
    return ApplicationModel(
      id: id ?? this.id,
      internshipId: internshipId ?? this.internshipId,
      internshipTitle: internshipTitle ?? this.internshipTitle,
      company: company ?? this.company,
      applicantName: applicantName ?? this.applicantName,
      applicantEmail: applicantEmail ?? this.applicantEmail,
      applicantRole: applicantRole ?? this.applicantRole,
      coverLetter: coverLetter ?? this.coverLetter,
      status: status ?? this.status,
      appliedDate: appliedDate ?? this.appliedDate,
    );
  }
}
