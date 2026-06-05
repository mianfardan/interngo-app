class UserModel {
  final String id;
  final String name;
  final String email;
  final String role;
  final String? phone;
  final String? bio;
  final String? university;
  final String? company;
  final List<String> skills;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.phone,
    this.bio,
    this.university,
    this.company,
    this.skills = const [],
  });

  // FIX 1: Added initials getter (was missing, caused crash in provider_profile_screen)
  String get initials {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'U';
    final parts = trimmed.split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return trimmed[0].toUpperCase();
  }
}
