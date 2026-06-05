import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../models/application_model.dart';
import '../../../../providers/provider_listings_provider.dart';

class ApplicationsReceivedScreen extends StatefulWidget {
  const ApplicationsReceivedScreen({super.key});

  @override
  State<ApplicationsReceivedScreen> createState() =>
      _ApplicationsReceivedScreenState();
}

class _ApplicationsReceivedScreenState
    extends State<ApplicationsReceivedScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final List<String> _tabs = ['All', 'Pending', 'Shortlisted', 'Accepted', 'Rejected'];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: _tabs.length, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProviderListingsProvider>().loadAll();
    });
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  List<ApplicationModel> _filtered(List<ApplicationModel> all, String tab) {
    if (tab == 'All') return all;
    return all.where((a) {
      switch (tab) {
        case 'Pending':     return a.status == ApplicationStatus.pending;
        case 'Shortlisted': return a.status == ApplicationStatus.shortlisted;
        case 'Accepted':    return a.status == ApplicationStatus.accepted;
        case 'Rejected':    return a.status == ApplicationStatus.rejected;
        default: return true;
      }
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<ProviderListingsProvider>();
    final apps = prov.receivedApplications;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        automaticallyImplyLeading: false,
        title: Text('Applications Received',
            style: GoogleFonts.poppins(
                color: Colors.white, fontWeight: FontWeight.w600)),
        bottom: TabBar(
          controller: _tabCtrl,
          isScrollable: true,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          labelStyle:
              GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 12),
          unselectedLabelStyle: GoogleFonts.poppins(fontSize: 12),
          tabs: _tabs.map((t) => Tab(text: t)).toList(),
        ),
      ),
      body: prov.isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabCtrl,
              children: _tabs.map((tab) {
                final filtered = _filtered(apps.toList(), tab);
                if (filtered.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inbox_rounded, size: 64, color: Colors.grey[300]),
                        const SizedBox(height: 12),
                        Text('No applications here',
                            style: GoogleFonts.poppins(
                                color: Colors.grey, fontSize: 15)),
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final app = filtered[index];
                    return _ApplicantCard(
                      application: app,
                      onAccept: () => prov.updateApplicationStatus(
                          app.id, ApplicationStatus.accepted),
                      onReject: () => prov.updateApplicationStatus(
                          app.id, ApplicationStatus.rejected),
                      onShortlist: () => prov.updateApplicationStatus(
                          app.id, ApplicationStatus.shortlisted),
                    );
                  },
                );
              }).toList(),
            ),
    );
  }
}

class _ApplicantCard extends StatelessWidget {
  final ApplicationModel application;
  final VoidCallback onAccept;
  final VoidCallback onReject;
  final VoidCallback onShortlist;

  const _ApplicantCard({
    required this.application,
    required this.onAccept,
    required this.onReject,
    required this.onShortlist,
  });

  Color get _statusColor {
    switch (application.status) {
      case ApplicationStatus.accepted:    return AppColors.success;
      case ApplicationStatus.rejected:    return AppColors.error;
      case ApplicationStatus.shortlisted: return AppColors.shortlisted;
      case ApplicationStatus.reviewed:    return AppColors.info;
      default:                            return AppColors.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 3)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Applicant info row ───────────────────────────────────────
            Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: AppColors.primary.withOpacity(0.12),
                  child: Text(
                    application.applicantName.isNotEmpty
                        ? application.applicantName[0].toUpperCase()
                        : 'A',
                    style: GoogleFonts.poppins(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 16),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        application.applicantName,
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: AppColors.textPrimary),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        application.internshipTitle,
                        style: GoogleFonts.poppins(
                            fontSize: 11, color: Colors.grey[600]),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                // Status badge
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _statusColor.withOpacity(0.3)),
                  ),
                  child: Text(
                    application.status.label,
                    style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: _statusColor),
                  ),
                ),
              ],
            ),

            // ── Cover letter (if any) ────────────────────────────────────
            if (application.coverLetter.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text('Cover Letter',
                  style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[500])),
              const SizedBox(height: 4),
              Text(
                application.coverLetter,
                style:
                    GoogleFonts.poppins(fontSize: 12, color: Colors.grey[700]),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],

            const SizedBox(height: 8),
            Text(
              'Applied: ${_formatDate(application.appliedDate)}  •  ${application.applicantRole}',
              style:
                  GoogleFonts.poppins(fontSize: 11, color: Colors.grey[500]),
            ),
            const Divider(height: 16),

            // FIX 9: Changed 4-in-a-row to 2x2 grid to prevent overflow on small screens
            Row(
              children: [
                Expanded(
                  child: _ActionBtn(
                    label: 'Resume',
                    icon: Icons.description_rounded,
                    color: Colors.grey[600]!,
                    onTap: () => _showResumeDialog(context),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ActionBtn(
                    label: 'Shortlist',
                    icon: Icons.star_rounded,
                    color: AppColors.shortlisted,
                    onTap: onShortlist,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _ActionBtn(
                    label: 'Accept',
                    icon: Icons.check_circle_rounded,
                    color: AppColors.success,
                    onTap: onAccept,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ActionBtn(
                    label: 'Reject',
                    icon: Icons.cancel_rounded,
                    color: AppColors.error,
                    onTap: onReject,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime d) =>
      '${d.day}/${d.month}/${d.year}';

  void _showResumeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Resume — ${application.applicantName}',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        content: Text(
          'Resume preview is not available in demo mode.\n\nIn production, this would display the applicant\'s uploaded resume.',
          style:
              GoogleFonts.poppins(fontSize: 13, color: Colors.grey[700]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Close', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionBtn({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 6),
            Text(
              label,
              style: GoogleFonts.poppins(
                  color: color, fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
