import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../core/routes.dart';
import '../models/internship_model.dart';
import '../providers/auth_provider.dart';
import '../providers/internship_provider.dart';

class InternshipCard extends StatelessWidget {
  final Internship internship;
  final bool compact;

  const InternshipCard({
    super.key,
    required this.internship,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final cardColor =
        AppTheme.cardColors[internship.colorIndex % AppTheme.cardColors.length];
    return GestureDetector(
      onTap: () => Navigator.pushNamed(
        context, 
        AppRoutes.internshipDetail,
        arguments: internship, // FIX: Passing the full object is safer and faster
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ──────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor.withOpacity(0.08),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        internship.companyInitials,
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          internship.company,
                          style: GoogleFonts.poppins(
                              fontSize: 12, color: AppTheme.textSecondary),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          internship.title,
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  _FavoriteButton(
                    internshipId: internship.id,
                    isFavorite: internship.isFavorite,
                  ),
                ],
              ),
            ),
            // ── Body ─────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _InfoChip(
                        icon: Icons.location_on_outlined,
                        label: internship.location,
                        color: cardColor,
                      ),
                      _InfoChip(
                        icon: Icons.schedule_rounded,
                        label: internship.duration,
                        color: cardColor,
                      ),
                      _InfoChip(
                        icon: Icons.attach_money_rounded,
                        label: internship.salary,
                        color: cardColor,
                      ),
                      if (internship.isRemote)
                        _InfoChip(
                          icon: Icons.wifi_rounded,
                          label: 'Remote',
                          color: AppTheme.success,
                        ),
                    ],
                  ),
                  if (!compact) ...[
                    const SizedBox(height: 12),
                    if (internship.skills.isNotEmpty)
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: internship.skills
                            .take(3)
                            .map((s) => _SkillTag(skill: s))
                            .toList(),
                      ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(child: _SaveButton(internship: internship)),
                        const SizedBox(width: 8),
                        Expanded(child: _ApplyButton(internship: internship)),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FavoriteButton extends StatelessWidget {
  final String internshipId;
  final bool isFavorite;
  const _FavoriteButton(
      {required this.internshipId, required this.isFavorite});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () =>
          context.read<InternshipProvider>().toggleFavorite(internshipId),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: Icon(
          isFavorite
              ? Icons.favorite_rounded
              : Icons.favorite_outline_rounded,
          key: ValueKey(isFavorite),
          color: isFavorite ? AppTheme.error : AppTheme.textLight,
          size: 22,
          ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _InfoChip(
      {required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 3),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 120),
          child: Text(
            label,
            style: GoogleFonts.poppins(
                fontSize: 12, color: AppTheme.textSecondary),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _SkillTag extends StatelessWidget {
  final String skill;
  const _SkillTag({required this.skill});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        skill,
        style: GoogleFonts.poppins(
          fontSize: 11,
          color: AppTheme.primary,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _SaveButton extends StatelessWidget {
  final Internship internship;
  const _SaveButton({required this.internship});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () =>
          context.read<InternshipProvider>().toggleSaved(internship.id),
      icon: Icon(
        internship.isSaved
            ? Icons.bookmark_rounded
            : Icons.bookmark_outline_rounded,
        size: 16,
      ),
      label: Text(
        internship.isSaved ? 'Saved' : 'Save',
        style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600),
        overflow: TextOverflow.ellipsis,
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor:
            internship.isSaved ? AppTheme.primary : AppTheme.textSecondary,
        side: BorderSide(
            color: internship.isSaved ? AppTheme.primary : AppTheme.divider),
        padding: const EdgeInsets.symmetric(vertical: 8),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}

class _ApplyButton extends StatelessWidget {
  final Internship internship;
  const _ApplyButton({required this.internship});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: internship.isApplied
          ? null
          : () {
              final user = context.read<AuthProvider>().currentUser;
              context.read<InternshipProvider>().applyInternship(
                    internship.id,
                    applicantName: user?.name ?? '',
                    applicantEmail: user?.email ?? '',
                    applicantRole:
                        user?.university != null ? 'Student' : 'Professional',
                  );
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Applied to ${internship.title}!',
                      style: GoogleFonts.poppins()),
                  backgroundColor: AppTheme.success,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              );
            },
      style: ElevatedButton.styleFrom(
        backgroundColor:
            internship.isApplied ? AppTheme.success : AppTheme.primary,
        padding: const EdgeInsets.symmetric(vertical: 8),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Text(
        internship.isApplied ? 'Applied ✓' : 'Apply',
        style: GoogleFonts.poppins(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}