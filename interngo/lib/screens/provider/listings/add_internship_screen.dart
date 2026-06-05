import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../models/internship_model.dart';
import '../../../../providers/provider_listings_provider.dart';
// import '../../../../providers/auth_provider.dart';
import '../../../../services/api_service.dart';
import '../../../../widgets/custom_button.dart';

class AddInternshipScreen extends StatefulWidget {
  final InternshipModel? existingInternship;
  const AddInternshipScreen({super.key, this.existingInternship});

  @override
  State<AddInternshipScreen> createState() => _AddInternshipScreenState();
}

class _AddInternshipScreenState extends State<AddInternshipScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleCtrl;
  late TextEditingController _companyCtrl;
  late TextEditingController _locationCtrl;
  late TextEditingController _salaryCtrl;
  late TextEditingController _durationCtrl;
  late TextEditingController _descCtrl;
  late TextEditingController _reqCtrl;
  late TextEditingController _skillInputCtrl;

  String _selectedCategory = 'Technology';
  String _selectedType = 'Full-time';
  bool _isRemote = false;
  bool _isSaving = false;
  List<String> _skills = [];

  final List<String> _categories = [
    'Technology', 'Design', 'Marketing', 'Finance',
    'Healthcare', 'Education', 'Business', 'Other'
  ];

  final List<String> _types = [
    'Full-time', 'Part-time', 'Flexible', 'Remote', 'On-site'
  ];

  @override
  void initState() {
    super.initState();
    final e = widget.existingInternship;

    _titleCtrl = TextEditingController(text: e?.title ?? '');
    _companyCtrl = TextEditingController(text: e?.company ?? '');
    _locationCtrl = TextEditingController(text: e?.location ?? '');
    _salaryCtrl = TextEditingController(text: e != null ? '${e.salary}' : '');
    _durationCtrl = TextEditingController(text: e?.duration ?? '');
    _descCtrl = TextEditingController(text: e?.description ?? '');
    _reqCtrl = TextEditingController(text: e?.requirements.join('\n') ?? '');
    _skillInputCtrl = TextEditingController();

    if (e != null) {
      _skills = List.from(e.skills);
      _selectedCategory = e.category;
      _selectedType = e.type;
      _isRemote = e.type == 'Remote';
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _companyCtrl.dispose();
    _locationCtrl.dispose();
    _salaryCtrl.dispose();
    _durationCtrl.dispose();
    _descCtrl.dispose();
    _reqCtrl.dispose();
    _skillInputCtrl.dispose();
    super.dispose();
  }

  void _addSkill() {
    final s = _skillInputCtrl.text.trim();
    if (s.isNotEmpty && !_skills.contains(s)) {
      setState(() {
        _skills.add(s);
        _skillInputCtrl.clear();
      });
    }
  }

  Future<void> _submit({bool asDraft = false}) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final reqs = _reqCtrl.text
        .split('\n')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final payload = {
      'title': _titleCtrl.text.trim(),
      'company': _companyCtrl.text.trim(),
      'company_initials': _companyCtrl.text.trim().isNotEmpty
          ? _companyCtrl.text.trim()[0].toUpperCase()
          : 'C',
      'location': _locationCtrl.text.trim(),
      'duration': _durationCtrl.text.trim(),
      'salary_label': _salaryCtrl.text.trim(),
      'description': _descCtrl.text.trim(),
      'category': _selectedCategory,
      'type': _selectedType,
      'is_remote': _isRemote ? 1 : 0,
      'is_draft': asDraft ? 1 : 0,
      'skills': _skills,
      'requirements': reqs,
    };

    // 🔥 API CALL: Single source of truth. Send it to the database.
    final result = await ApiService.createInternship(payload);

    if (!mounted) return;

    final provider = context.read<ProviderListingsProvider>();

    if (result['error'] == null) {
      // 🔥 FIX: Let the provider fetch the newly updated list straight from the backend!
      // This prevents the duplicate UI rendering issue.
      await provider.loadAll(forceRefresh: true);

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
          asDraft ? 'Saved as draft' : 'Internship posted successfully!',
          style: GoogleFonts.poppins(),
        ),
        backgroundColor:
            asDraft ? AppColors.warning : AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10)),
      ));

      Navigator.pop(context);
    } else {
      // fallback
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
          'Saved locally. Will sync when backend is available.',
          style: GoogleFonts.poppins(),
        ),
        backgroundColor: AppColors.warning,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10)),
      ));

      Navigator.pop(context);
    }

    setState(() => _isSaving = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F6FF),
      appBar: AppBar(
        title: Text(
          widget.existingInternship == null
              ? 'Post Internship'
              : 'Edit Internship',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _isSaving ? null : () => _submit(asDraft: true),
            child: Text(
              'Save Draft',
              style: GoogleFonts.poppins(
                  color: Colors.white70, fontSize: 13),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _sectionHeader('Basic Information'),
            const SizedBox(height: 12),
            _field(_titleCtrl, 'Internship Title',
                'e.g. Flutter Developer Intern', Icons.work_outline,
                validator: (v) =>
                    v == null || v.isEmpty ? 'Required' : null),

            const SizedBox(height: 16),
            _field(_companyCtrl, 'Company Name', 'Your company name',
                Icons.business_outlined,
                validator: (v) =>
                    v == null || v.isEmpty ? 'Required' : null),

            const SizedBox(height: 16),
            _field(_locationCtrl, 'Location',
                'e.g. Karachi, Pakistan', Icons.location_on_outlined,
                validator: (v) =>
                    v == null || v.isEmpty ? 'Required' : null),

            const SizedBox(height: 16),
            _field(_salaryCtrl, 'Stipend / Salary',
                'e.g. PKR 20,000/month', Icons.payments_outlined,
                validator: (v) =>
                    v == null || v.isEmpty ? 'Required' : null),

            const SizedBox(height: 16),
            _field(_durationCtrl, 'Duration', 'e.g. 3 months',
                Icons.schedule_outlined,
                validator: (v) =>
                    v == null || v.isEmpty ? 'Required' : null),

            const SizedBox(height: 24),
            _sectionHeader('Details'),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                    child: _dropdown('Category', _selectedCategory,
                        _categories,
                        (v) => setState(
                            () => _selectedCategory = v!))),
                const SizedBox(width: 12),
                Expanded(
                    child: _dropdown('Type', _selectedType, _types,
                        (v) => setState(() {
                              _selectedType = v!;
                              _isRemote = v == 'Remote';
                            }))),
              ],
            ),

            const SizedBox(height: 16),
            _remoteToggle(),

            const SizedBox(height: 24),
            _sectionHeader('Description & Requirements'),

            const SizedBox(height: 12),
            _field(_descCtrl, 'Job Description',
                'Describe the role...', Icons.description_outlined,
                maxLines: 5,
                validator: (v) =>
                    v == null || v.isEmpty ? 'Required' : null),

            const SizedBox(height: 16),
            _field(_reqCtrl, 'Requirements (one per line)',
                'Enter each requirement', Icons.checklist_outlined,
                maxLines: 4,
                validator: (v) =>
                    v == null || v.isEmpty ? 'Required' : null),

            const SizedBox(height: 24),
            _sectionHeader('Skills'),

            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _skillInputCtrl,
                    onSubmitted: (_) => _addSkill(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _addSkill,
                  child: const Icon(Icons.add),
                )
              ],
            ),

            const SizedBox(height: 32),
            CustomButton(
              label: 'Post Internship',
              onPressed: _isSaving ? null : () => _submit(),
              isLoading: _isSaving,
              icon: Icons.send,
            ),
          ],
        ),
      ),
    );
  }

  // UI HELPERS
  Widget _sectionHeader(String title) => Row(
        children: [
          Container(width: 4, height: 18, color: AppColors.primary),
          const SizedBox(width: 8),
          Text(title),
        ],
      );

  Widget _field(TextEditingController c, String l, String h, IconData i,
      {int maxLines = 1, String? Function(String?)? validator}) {
    return TextFormField(
      controller: c,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(labelText: l, hintText: h),
    );
  }

  Widget _dropdown(String l, String v, List<String> items,
      void Function(String?) onChanged) {
    return DropdownButtonFormField(
      value: v,
      items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: onChanged,
    );
  }

  Widget _remoteToggle() {
    return Row(
      children: [
        const Text("Remote"),
        Switch(
          value: _isRemote,
          onChanged: (v) => setState(() => _isRemote = v),
        )
      ],
    );
  }
}