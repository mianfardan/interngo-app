import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:interngo/models/application_model.dart';
import 'package:provider/provider.dart';
import '../../../core/theme.dart';
import '../../../core/routes.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/provider_listings_provider.dart';
import '../../../widgets/app_drawer.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProviderListingsProvider>().loadAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth   = context.watch<AuthProvider>();
    final prov   = context.watch<ProviderListingsProvider>();
    final user   = auth.currentUser;

    final stats = [
      {'label': 'Active Listings', 'value': '${prov.listings.length}',
       'icon': Icons.work_rounded, 'color': AppTheme.primary},
      {'label': 'Total Applicants', 'value': '${prov.totalApplicants}',
       'icon': Icons.people_rounded, 'color': AppTheme.success},
      {'label': 'Pending Review', 'value': '${prov.receivedApplications.where((a) => a.status.name == 'pending').length}',
       'icon': Icons.pending_rounded, 'color': AppTheme.warning},
      {'label': 'Drafts', 'value': '${prov.totalDrafts}',
       'icon': Icons.drafts_rounded, 'color': AppTheme.accent},
    ];

    return Scaffold(
      backgroundColor: AppTheme.background,
      drawer: const AppDrawer(role: 'provider'),
      appBar: AppBar(
        leading: Builder(
          builder: (ctx) => IconButton(
            icon: const Icon(Icons.menu_rounded, color: AppTheme.textPrimary),
            onPressed: () => Scaffold.of(ctx).openDrawer(),
          ),
        ),
        title: Text('Dashboard',
            style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Container(
              width: 36, height: 36,
              decoration: const BoxDecoration(color: AppTheme.primary, shape: BoxShape.circle),
              child: Center(
                child: Text(user?.name.substring(0, 1).toUpperCase() ?? 'C',
                    style: GoogleFonts.poppins(
                        color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.addInternship),
        backgroundColor: AppTheme.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text('Post Internship',
            style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
      body: prov.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Welcome card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppTheme.primary, AppTheme.primaryLight],
                        begin: Alignment.topLeft, end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Welcome back,',
                            style: GoogleFonts.poppins(
                                color: Colors.white.withOpacity(0.85), fontSize: 14)),
                        Text(user?.name ?? 'Provider',
                            style: GoogleFonts.poppins(color: Colors.white,
                                fontSize: 22, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 8),
                        Text('Manage your internship listings and applicants.',
                            style: GoogleFonts.poppins(
                                color: Colors.white.withOpacity(0.8), fontSize: 13)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text('Overview',
                      style: GoogleFonts.poppins(
                          fontSize: 17, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                  const SizedBox(height: 12),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2, crossAxisSpacing: 12,
                      mainAxisSpacing: 12, childAspectRatio: 1.5,
                    ),
                    itemCount: stats.length,
                    itemBuilder: (context, i) {
                      final s = stats[i];
                      return _AnalyticsCard(
                        label: s['label'] as String,
                        value: s['value'] as String,
                        icon: s['icon'] as IconData,
                        color: s['color'] as Color,
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  Text('Quick Actions',
                      style: GoogleFonts.poppins(
                          fontSize: 17, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _QuickAction(
                          icon: Icons.add_circle_rounded,
                          label: 'Post Internship',
                          color: AppTheme.primary,
                          onTap: () => Navigator.pushNamed(context, AppRoutes.addInternship),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _QuickAction(
                          icon: Icons.refresh_rounded,
                          label: 'Refresh Data',
                          color: AppTheme.accent,
                          onTap: () => context
                              .read<ProviderListingsProvider>()
                              .loadAll(forceRefresh: true),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  if (prov.receivedApplications.isNotEmpty) ...[
                    Text('Recent Applications',
                        style: GoogleFonts.poppins(
                            fontSize: 17, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                    const SizedBox(height: 12),
                    ...prov.receivedApplications.take(3).map((app) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04),
                            blurRadius: 8, offset: const Offset(0, 2))],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40, height: 40,
                            decoration: BoxDecoration(
                                color: AppTheme.primary.withOpacity(0.1),
                                shape: BoxShape.circle),
                            child: Center(
                              child: Text(
                                app.applicantName.isNotEmpty
                                    ? app.applicantName[0].toUpperCase()
                                    : 'A',
                                style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w700, color: AppTheme.primary),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(app.applicantName,
                                    style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w600, fontSize: 13)),
                                Text(app.internshipTitle,
                                    style: GoogleFonts.poppins(
                                        fontSize: 11, color: AppTheme.textSecondary)),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppTheme.warning.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(app.status.label,
                                style: GoogleFonts.poppins(
                                    fontSize: 11, color: AppTheme.warning,
                                    fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),
                    )),
                  ],
                  const SizedBox(height: 100),
                ],
              ),
            ),
    );
  }
}

class _AnalyticsCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _AnalyticsCard(
      {required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05),
            blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
                color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 18),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value,
                  style: GoogleFonts.poppins(
                      fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
              Text(label,
                  style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _QuickAction(
      {required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 6),
            Text(label,
                style: GoogleFonts.poppins(
                    fontSize: 12, fontWeight: FontWeight.w600, color: color)),
          ],
        ),
      ),
    );
  }
}
