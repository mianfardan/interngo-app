import 'package:flutter/material.dart';
import '../models/internship_model.dart';
import '../models/application_model.dart';
import '../services/api_service.dart';

class ProviderListingsProvider extends ChangeNotifier {
  List<InternshipModel> _listings = [];
  List<InternshipModel> _drafts = [];
  List<ApplicationModel> _applications = [];

  bool _isLoading = false;
  bool _loaded = false;

  List<InternshipModel> get listings => List.unmodifiable(_listings);
  List<InternshipModel> get drafts => List.unmodifiable(_drafts);
  List<ApplicationModel> get receivedApplications =>
      List.unmodifiable(_applications);

  bool get isLoading => _isLoading;

  int get totalApplicants => _applications.length;
  int get totalDrafts => _drafts.length;

  // ─────────────────────────────────────────────
  // LOAD ALL DATA FROM MYSQL (FIXED)
  // ─────────────────────────────────────────────
  Future<void> loadAll({bool forceRefresh = false}) async {
    if (_loaded && !forceRefresh) return;

    _isLoading = true;
    notifyListeners();

    try {
      final rawListings = await ApiService.getProviderListings();

      _listings = rawListings
          .where((j) => j['is_draft'] != 1 && j['is_draft'] != true)
          .map<InternshipModel>((json) => _fromJson(json, isDraft: false))
          .toList();

      _drafts = rawListings
          .where((j) => j['is_draft'] == 1 || j['is_draft'] == true)
          .map<InternshipModel>((json) => _fromJson(json, isDraft: true))
          .toList();

      final rawApps = await ApiService.getProviderApplications();

      _applications = rawApps.map<ApplicationModel>((json) {
        return ApplicationModel(
          id: json['id']?.toString() ?? '',
          internshipId: json['internship_id']?.toString() ?? '',
          internshipTitle: json['internship_title']?.toString() ?? '',
          company: json['company']?.toString() ?? '',
          applicantName: json['applicant_name']?.toString() ?? '',
          applicantEmail: json['applicant_email']?.toString() ?? '',
          applicantRole: json['applicant_role']?.toString() ?? 'Student',
          status: _parseStatus(json['status']?.toString()),
          appliedDate: DateTime.tryParse(
                json['applied_date']?.toString() ?? '',
              ) ??
              DateTime.now(),
        );
      }).toList();

      _loaded = true;
    } catch (e) {
      debugPrint("Provider load error: $e");
    }

    _isLoading = false;
    notifyListeners();
  }

  // ─────────────────────────────────────────────
  // ADD INTERNSHIP (FIXED SYNC ISSUE)
  // ─────────────────────────────────────────────
  Future<void> addListing(InternshipModel internship) async {
    try {
      await ApiService.createInternship({
        "title": internship.title,
        "company": internship.company,
        "location": internship.location,
        "salary": internship.salary,
        "duration": internship.duration,
        "category": internship.category,
        "type": internship.type,
        "description": internship.description,
      });

      // IMPORTANT: refresh immediately so UI updates
      await loadAll(forceRefresh: true);
    } catch (e) {
      debugPrint("Add listing error: $e");
    }
  }

  // ─────────────────────────────────────────────
  // DELETE INTERNSHIP (FIXED UI SYNC)
  // ─────────────────────────────────────────────
  Future<void> removeListing(String id) async {
    try {
      await ApiService.deleteInternship(id);

      _listings.removeWhere((l) => l.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint("Delete error: $e");
    }
  }

  // ─────────────────────────────────────────────
  // UPDATE INTERNSHIP (FIXED API CALL)
  // ─────────────────────────────────────────────
  Future<void> updateListing(InternshipModel updated) async {
    try {
      await ApiService.updateInternship({
        "id": updated.id,
        "title": updated.title,
        "company": updated.company,
        "location": updated.location,
        "salary": updated.salary,
        "duration": updated.duration,
        "category": updated.category,
        "type": updated.type,
        "description": updated.description,
      });

      await loadAll(forceRefresh: true);
    } catch (e) {
      debugPrint("Update error: $e");
    }
  }

  // ─────────────────────────────────────────────
  // DRAFTS (UNCHANGED BUT SAFE)
  // ─────────────────────────────────────────────
  void saveDraft(InternshipModel draft) {
    final idx = _drafts.indexWhere((d) => d.id == draft.id);

    if (idx != -1) {
      _drafts[idx] = draft;
    } else {
      _drafts.add(draft);
    }

    notifyListeners();
  }

  void deleteDraft(String id) {
    _drafts.removeWhere((d) => d.id == id);
    notifyListeners();
  }

  void clearDrafts() {
    _drafts.clear();
    notifyListeners();
  }

  void publishDraft(String draftId) {
    final idx = _drafts.indexWhere((d) => d.id == draftId);

    if (idx != -1) {
      final published = _drafts[idx].copyWith(isDraft: false);

      _drafts.removeAt(idx);
      _listings.add(published);

      notifyListeners();
    }
  }

  // ─────────────────────────────────────────────
  // APPLICATION STATUS
  // ─────────────────────────────────────────────
  void updateApplicationStatus(String appId, ApplicationStatus status) {
    final idx = _applications.indexWhere((a) => a.id == appId);

    if (idx != -1) {
      _applications[idx] =
          _applications[idx].copyWith(status: status);

      notifyListeners();

      ApiService.updateApplicationStatus(appId, status.name);
    }
  }

  List<ApplicationModel> getApplicationsForListing(String internshipId) {
    return _applications
        .where((a) => a.internshipId == internshipId)
        .toList();
  }

  // ─────────────────────────────────────────────
  // JSON MAPPER
  // ─────────────────────────────────────────────
  static InternshipModel _fromJson(Map<String, dynamic> json,
      {bool isDraft = false}) {
    final now = DateTime.now();

    return InternshipModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      company: json['company']?.toString() ?? '',
      location: json['location']?.toString() ?? '',
      duration: json['duration']?.toString() ?? '',
      category: json['category']?.toString() ?? 'Technology',
      type: json['type']?.toString() ?? 'Full-time',
      description: json['description']?.toString() ?? '',
      requirements: _toList(json['requirements']),
      skills: _toList(json['skills']),
      salary: double.tryParse(json['salary']?.toString() ?? '0') ?? 0,
      postedDate: DateTime.tryParse(json['posted_date']?.toString() ?? '') ?? now,
      deadline: DateTime.tryParse(json['deadline']?.toString() ?? '') ??
          now.add(const Duration(days: 30)),
      applicantsCount:
          int.tryParse(json['applicants_count']?.toString() ?? '0') ?? 0,
      isActive: json['is_active'] == 1 || json['is_active'] == true,
      isDraft: isDraft,
    );
  }

  static List<String> _toList(dynamic value) {
    if (value == null) return [];
    if (value is List) return value.map((e) => e.toString()).toList();

    if (value is String) {
      return value
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
    }

    return [];
  }

  static ApplicationStatus _parseStatus(String? s) {
    switch (s) {
      case 'reviewed':
        return ApplicationStatus.reviewed;
      case 'shortlisted':
        return ApplicationStatus.shortlisted;
      case 'accepted':
        return ApplicationStatus.accepted;
      case 'rejected':
        return ApplicationStatus.rejected;
      default:
        return ApplicationStatus.pending;
    }
  }

  void toggleActive(String id) {
    // optional implementation
  }
}