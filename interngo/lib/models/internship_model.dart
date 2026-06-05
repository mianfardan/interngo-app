class Internship {
  final String id;
  final String title;
  final String company;
  final String companyInitials;
  final String location;
  final String duration;
  final String salary;
  final String description;
  final List<String> requirements;
  final List<String> skills;
  final String category;
  final bool isRemote;
  final String type;
  final int colorIndex;

  bool isSaved;
  bool isFavorite;
  bool isApplied;
  bool isDraft;

  Internship({
    required this.id,
    required this.title,
    required this.company,
    required this.companyInitials,
    required this.location,
    required this.duration,
    required this.salary,
    required this.description,
    required this.requirements,
    required this.skills,
    required this.category,
    this.isRemote = false,
    this.type = 'Full-time',
    this.colorIndex = 0,
    this.isSaved = false,
    this.isFavorite = false,
    this.isApplied = false,
    this.isDraft = false,
  });

  Internship copyWith({
    String? id,
    String? title,
    String? company,
    String? companyInitials,
    String? location,
    String? duration,
    String? salary,
    String? description,
    List<String>? requirements,
    List<String>? skills,
    String? category,
    bool? isRemote,
    String? type,
    int? colorIndex,
    bool? isSaved,
    bool? isFavorite,
    bool? isApplied,
    bool? isDraft,
  }) {
    return Internship(
      id: id ?? this.id,
      title: title ?? this.title,
      company: company ?? this.company,
      companyInitials: companyInitials ?? this.companyInitials,
      location: location ?? this.location,
      duration: duration ?? this.duration,
      salary: salary ?? this.salary,
      description: description ?? this.description,
      requirements: requirements ?? List.from(this.requirements),
      skills: skills ?? List.from(this.skills),
      category: category ?? this.category,
      isRemote: isRemote ?? this.isRemote,
      type: type ?? this.type,
      colorIndex: colorIndex ?? this.colorIndex,
      isSaved: isSaved ?? this.isSaved,
      isFavorite: isFavorite ?? this.isFavorite,
      isApplied: isApplied ?? this.isApplied,
      isDraft: isDraft ?? this.isDraft,
    );
  }
}

/// Extended model used by provider-side screens.
class InternshipModel {
  final String id;
  final String title;
  final String company;
  final String companyLogo;
  final String location;
  final double salary;
  final String salaryFormatted;
  final String duration;
  final String category;
  final String type;
  final String description;
  final List<String> requirements;
  final List<String> skills;
  final DateTime postedDate;
  final DateTime deadline;
  final int applicantsCount;
  final bool isActive;
  final bool isFeatured;
  final bool isDraft;

  final String companyInitials;
  final int colorIndex;

  InternshipModel({
    required this.id,
    required this.title,
    required this.company,
    this.companyLogo = '',
    required this.location,
    this.salary = 0,
    this.salaryFormatted = '',
    required this.duration,
    required this.category,
    this.type = 'Full-time',
    required this.description,
    required this.requirements,
    required this.skills,
    required this.postedDate,
    required this.deadline,
    this.applicantsCount = 0,
    this.isActive = true,
    this.isFeatured = false,
    this.isDraft = false,
    this.companyInitials = '',
    this.colorIndex = 0,
  });

  InternshipModel copyWith({
    String? id,
    String? title,
    String? company,
    String? companyLogo,
    String? location,
    double? salary,
    String? salaryFormatted,
    String? duration,
    String? category,
    String? type,
    String? description,
    List<String>? requirements,
    List<String>? skills,
    DateTime? postedDate,
    DateTime? deadline,
    int? applicantsCount,
    bool? isActive,
    bool? isFeatured,
    bool? isDraft,
    String? companyInitials,
    int? colorIndex,
  }) {
    return InternshipModel(
      id: id ?? this.id,
      title: title ?? this.title,
      company: company ?? this.company,
      companyLogo: companyLogo ?? this.companyLogo,
      location: location ?? this.location,
      salary: salary ?? this.salary,
      salaryFormatted: salaryFormatted ?? this.salaryFormatted,
      duration: duration ?? this.duration,
      category: category ?? this.category,
      type: type ?? this.type,
      description: description ?? this.description,
      requirements: requirements ?? List.from(this.requirements),
      skills: skills ?? List.from(this.skills),
      postedDate: postedDate ?? this.postedDate,
      deadline: deadline ?? this.deadline,
      applicantsCount: applicantsCount ?? this.applicantsCount,
      isActive: isActive ?? this.isActive,
      isFeatured: isFeatured ?? this.isFeatured,
      isDraft: isDraft ?? this.isDraft,
      companyInitials: companyInitials ?? this.companyInitials,
      colorIndex: colorIndex ?? this.colorIndex,
    );
  }

  /// Convert from basic Internship model
  static InternshipModel fromInternship(Internship i) {
    final now = DateTime.now();

    return InternshipModel(
      id: i.id,
      title: i.title,
      company: i.company,
      companyLogo: '',
      location: i.location,
      salary: 0,
      salaryFormatted: i.salary,
      duration: i.duration,
      category: i.category,
      type: i.type,
      description: i.description,
      requirements: i.requirements,
      skills: i.skills,
      postedDate: now.subtract(const Duration(days: 5)),
      deadline: now.add(const Duration(days: 25)),
      applicantsCount: 0,
      isActive: !i.isDraft,
      isFeatured: false,
      isDraft: i.isDraft,
      companyInitials: i.companyInitials,
      colorIndex: i.colorIndex,
    );
  }
}