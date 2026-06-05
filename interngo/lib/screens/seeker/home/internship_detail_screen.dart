import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme.dart';
import '../../../providers/internship_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../models/internship_model.dart';
import '../../../services/api_service.dart';
import '../../../widgets/custom_button.dart';

class InternshipDetailScreen extends StatefulWidget {
  const InternshipDetailScreen({super.key});

  @override
  State<InternshipDetailScreen> createState() => _InternshipDetailScreenState();
}

class _InternshipDetailScreenState extends State<InternshipDetailScreen> {
  bool _applying = false;

  Future<void> _apply(BuildContext context, Internship internship) async {
    if (internship.isApplied) return;
    setState(() => _applying = true);

    final auth = context.read<AuthProvider>();
    final user = auth.currentUser;

    final result = await ApiService.applyToInternship({
      'internship_id': internship.id,
      'internship_title': internship.title,
      'company': internship.company,
      'applicant_name': user?.name ?? '',
      'applicant_email': user?.email ?? '',
      'applicant_role': user?.university != null
          ? 'Student @ ${user!.university}'
          : 'Student',
    });

    if (!mounted) return;

    // Mark applied locally
    context.read<InternshipProvider>().applyInternship(internship.id);

    setState(() => _applying = false);
    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result['error'] == null
              ? 'Applied successfully to ${internship.title}!'
              : 'Application saved locally.',
          style: GoogleFonts.poppins(),
        ),
        backgroundColor: AppTheme.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 1. Grab raw incoming arguments securely
    final args = ModalRoute.of(context)?.settings.arguments;
    final provider = context.watch<InternshipProvider>();
    
    // 2. Identify the active ID from the arguments
    String? id;
    if (args is String) {
      id = args;
    } else if (args is Internship) {
      id = args.id;
    }

    // 3. Dual-Layer Fallback: Try live reactive provider lookup first. 
    // This ensures that when you press "Favorite", the UI updates instantly.
    Internship? internship;
    if (id != null) {
      internship = provider.getById(id);
    }
    
    // 4. If provider lists aren't ready yet, seamlessly fall back to static args object.
    if (internship == null && args is Internship) {
      internship = args;
    }

    if (internship == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Internship Details')),
        body: const Center(child: Text('Internship not found')),
      );
    }

    final cardColor =
        AppTheme.cardColors[internship.colorIndex % AppTheme.cardColors.length];

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: cardColor,
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
                child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 20),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.share_rounded, color: Colors.white),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text('Link copied!', style: GoogleFonts.poppins()),
                    backgroundColor: AppTheme.success,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ));
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft, end: Alignment.bottomRight,
                    colors: [cardColor, cardColor.withOpacity(0.7)],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 60, height: 60,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: Colors.white.withOpacity(0.4)),
                              ),
                              child: Center(
                                child: Text(internship!.companyInitials,
                                    style: GoogleFonts.poppins(
                                        color: Colors.white, fontWeight: FontWeight.w800, fontSize: 20)),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(internship.company,
                                      style: GoogleFonts.poppins(
                                          color: Colors.white.withOpacity(0.9), fontSize: 13)),
                                  Text(internship.title,
                                      style: GoogleFonts.poppins(color: Colors.white,
                                          fontSize: 19, fontWeight: FontWeight.w800, height: 1.2)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _InfoRow(internship: internship),
                  const SizedBox(height: 20),
                  _ActionButtons(internship: internship),
                  const SizedBox(height: 28),
                  _Section(
                    title: 'About the Role',
                    child: Text(internship.description,
                        style: GoogleFonts.poppins(
                            fontSize: 14, color: AppTheme.textSecondary, height: 1.7)),
                  ),
                  const SizedBox(height: 24),
                  _Section(
                    title: 'Requirements',
                    child: Column(
                      children: internship.requirements.map((r) => _BulletItem(text: r)).toList(),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _Section(
                    title: 'Skills Required',
                    child: Wrap(
                      spacing: 8, runSpacing: 8,
                      children: internship.skills.map((s) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                        decoration: BoxDecoration(
                          color: cardColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: cardColor.withOpacity(0.3)),
                        ),
                        child: Text(s,
                            style: GoogleFonts.poppins(
                                fontSize: 13, color: cardColor, fontWeight: FontWeight.w600)),
                      )).toList(),
                    ),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(20, 12, 20, 12 + MediaQuery.of(context).padding.bottom),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06),
              blurRadius: 16, offset: const Offset(0, -4))],
        ),
        child: CustomButton(
          label: internship.isApplied ? 'Already Applied ✓' : 'Apply Now',
          isLoading: _applying,
          onPressed: internship.isApplied ? null : () => _apply(context, internship!),
          color: internship.isApplied ? AppTheme.success : AppTheme.primary,
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final Internship internship;
  const _InfoRow({required this.internship});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05),
              blurRadius: 10, offset: const Offset(0, 2))]),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _InfoItem(icon: Icons.location_on_outlined, label: 'Location', value: internship.location),
          _VDiv(),
          _InfoItem(icon: Icons.schedule_rounded, label: 'Duration', value: internship.duration),
          _VDiv(),
          _InfoItem(icon: Icons.attach_money_rounded, label: 'Salary', value: internship.salary),
        ],
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  final IconData icon; final String label; final String value;
  const _InfoItem({required this.icon, required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: AppTheme.primary, size: 20),
        const SizedBox(height: 4),
        Text(label, style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textLight)),
        const SizedBox(height: 2),
        Text(value,
            style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
            overflow: TextOverflow.ellipsis),
      ],
    );
  }
}

class _VDiv extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      Container(width: 1, height: 40, color: AppTheme.divider);
}

class _ActionButtons extends StatelessWidget {
  final Internship internship;
  const _ActionButtons({required this.internship});
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _IconBtn(
          icon: internship.isSaved ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded,
          label: internship.isSaved ? 'Saved' : 'Save',
          color: internship.isSaved ? AppTheme.primary : AppTheme.textSecondary,
          onTap: () => context.read<InternshipProvider>().toggleSaved(internship.id),
        ),
        const SizedBox(width: 8),
        _IconBtn(
          icon: internship.isFavorite ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
          label: internship.isFavorite ? 'Favorited' : 'Favorite',
          color: internship.isFavorite ? AppTheme.error : AppTheme.textSecondary,
          onTap: () => context.read<InternshipProvider>().toggleFavorite(internship.id),
        ),
      ],
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon; final String label; final Color color; final VoidCallback onTap;
  const _IconBtn({required this.icon, required this.label, required this.color, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.2)),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Text(label, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: color)),
          ]),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title; final Widget child;
  const _Section({required this.title, required this.child});
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
      const SizedBox(height: 12), child,
    ]);
  }
}

class _BulletItem extends StatelessWidget {
  final String text;
  const _BulletItem({required this.text});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(width: 6, height: 6,
            margin: const EdgeInsets.only(top: 6, right: 10),
            decoration: const BoxDecoration(color: AppTheme.primary, shape: BoxShape.circle)),
        Expanded(child: Text(text,
            style: GoogleFonts.poppins(fontSize: 14, color: AppTheme.textSecondary, height: 1.5))),
      ]),
    );
  }
}