import 'package:flutter/material.dart';
import '../models/application_model.dart';
import '../services/api_service.dart';

class ApplicationProvider extends ChangeNotifier {
  List<ApplicationModel> _applications = [];

  bool _isLoading = false;
  bool _loaded = false;

  List<ApplicationModel> get applications =>
      List.unmodifiable(_applications);

  bool get isLoading => _isLoading;

  int get totalApplications => _applications.length;

  int get pendingCount => _applications
      .where((a) => a.status == ApplicationStatus.pending)
      .length;

  int get acceptedCount => _applications
      .where((a) => a.status == ApplicationStatus.accepted)
      .length;

  // ─────────────────────────────────────────────
  // FETCH FROM MYSQL ONLY (NO DUMMY DATA)
  // ─────────────────────────────────────────────
  Future<void> fetchMyApplications({bool forceRefresh = false}) async {
    if (_loaded && !forceRefresh) return;

    _isLoading = true;
    notifyListeners();

    try {
      final raw = await ApiService.getMyApplications();

      _applications = raw.map<ApplicationModel>((json) {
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
      debugPrint("Application fetch error: $e");
    }

    _isLoading = false;
    notifyListeners();
  }

  // ─────────────────────────────────────────────
  // UPDATE STATUS (OPTIMISTIC + MYSQL SYNC)
  // ─────────────────────────────────────────────
  Future<void> updateStatus(
    String id,
    ApplicationStatus status,
  ) async {
    final idx = _applications.indexWhere((a) => a.id == id);

    if (idx != -1) {
      _applications[idx] =
          _applications[idx].copyWith(status: status);
      notifyListeners();
    }

    try {
      await ApiService.updateApplicationStatus(id, status.name);
    } catch (e) {
      debugPrint("Status update failed: $e");
    }
  }

  // ─────────────────────────────────────────────
  // STATUS PARSER
  // ─────────────────────────────────────────────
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
}