import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme.dart';
import '../../../core/routes.dart';
import '../../../providers/application_provider.dart';
import '../../../providers/internship_provider.dart';
import '../../../widgets/status_chip.dart';
import '../../../widgets/empty_state.dart';

class AppliedScreen extends StatefulWidget {
  const AppliedScreen({super.key});

  @override
  State<AppliedScreen> createState() => _AppliedScreenState();
}

class _AppliedScreenState extends State<AppliedScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ApplicationProvider>().fetchMyApplications();
    });
  }

  @override
  Widget build(BuildContext context) {
    final appProv = context.watch<ApplicationProvider>();
    final list = appProv.applications;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('My Applications'),
        automaticallyImplyLeading: false,
        actions: [
          if (list.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text('${list.length} Applied',
                      style: GoogleFonts.poppins(
                          fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.primary)),
                ),
              ),
            ),
        ],
      ),
      body: appProv.isLoading
          ? const Center(child: CircularProgressIndicator())
          : list.isEmpty
              ? const EmptyState(
                  icon: Icons.send_rounded,
                  title: 'No Applications Yet',
                  subtitle: 'Start applying to internships and track your progress here.',
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final item = list[i];
                    final internship = context
                        .read<InternshipProvider>()
                        .getById(item.internshipId);
                    final colorIndex = internship?.colorIndex ?? (i % 8);
                    final cardColor =
                        AppTheme.cardColors[colorIndex % AppTheme.cardColors.length];
                    final initials = item.internshipTitle.isNotEmpty
                        ? item.internshipTitle[0].toUpperCase()
                        : 'I';

                    return GestureDetector(
                      onTap: internship != null
                          ? () => Navigator.pushNamed(context, AppRoutes.internshipDetail,
                              arguments: item.internshipId)
                          : null,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.05),
                                blurRadius: 12, offset: const Offset(0, 4))
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 52, height: 52,
                              decoration: BoxDecoration(
                                  color: cardColor, borderRadius: BorderRadius.circular(12)),
                              child: Center(
                                child: Text(initials,
                                    style: GoogleFonts.poppins(color: Colors.white,
                                        fontWeight: FontWeight.w700, fontSize: 16)),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.internshipTitle,
                                      style: GoogleFonts.poppins(fontSize: 14,
                                          fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                                      overflow: TextOverflow.ellipsis),
                                  const SizedBox(height: 2),
                                  Text(item.company,
                                      style: GoogleFonts.poppins(
                                          fontSize: 12, color: AppTheme.textSecondary)),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Icon(Icons.calendar_today_outlined,
                                          size: 12, color: AppTheme.textLight),
                                      const SizedBox(width: 3),
                                      Text(
                                        'Applied ${_formatDate(item.appliedDate)}',
                                        style: GoogleFonts.poppins(
                                            fontSize: 11, color: AppTheme.textLight),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                StatusChip(status: item.status.name),
                                const SizedBox(height: 6),
                                Icon(Icons.chevron_right_rounded,
                                    color: AppTheme.textLight, size: 18),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  String _formatDate(DateTime d) {
    final diff = DateTime.now().difference(d).inDays;
    if (diff == 0) return 'today';
    if (diff == 1) return 'yesterday';
    return '$diff days ago';
  }
}
