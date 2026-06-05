import 'package:flutter/material.dart';
import '../models/internship_model.dart';
import '../services/api_service.dart';

class InternshipProvider extends ChangeNotifier {
  List<Internship> _internships = [];
  List<Internship> _providerListings = [];

  String _selectedCategory = 'All';
  String _searchQuery = '';

  bool _isLoading = false;
  bool _initialLoaded = false;

  List<Internship> get allInternships => _internships;
  bool get isLoading => _isLoading;

  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;

  // ─────────────────────────────────────────────
  // FILTERED LIST
  // ─────────────────────────────────────────────
  List<Internship> get filteredInternships {
    List<Internship> list = List.from(_internships);

    if (_selectedCategory != 'All') {
      list = list.where((i) => i.category == _selectedCategory).toList();
    }

    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();

      list = list.where((i) {
        return i.title.toLowerCase().contains(q) ||
            i.company.toLowerCase().contains(q) ||
            i.category.toLowerCase().contains(q);
      }).toList();
    }

    return list;
  }

  List<Internship> get favorites =>
      _internships.where((i) => i.isFavorite).toList();

  List<Internship> get applied =>
      _internships.where((i) => i.isApplied).toList();

  // ✔ FIX: provider listings properly exposed
  List<Internship> get providerListings =>
      _providerListings.where((i) => !i.isDraft).toList();

  List<Internship> get drafts =>
      _providerListings.where((i) => i.isDraft).toList();

  // ─────────────────────────────────────────────
  // FETCH FROM MYSQL
  // ─────────────────────────────────────────────
  Future<void> fetchInternships({bool forceRefresh = false}) async {
    if (_initialLoaded && !forceRefresh) return;

    _isLoading = true;
    notifyListeners();

    try {
      final raw = await ApiService.getInternships(
        category: _selectedCategory == 'All' ? null : _selectedCategory,
        search: _searchQuery.isEmpty ? null : _searchQuery,
      );

      _internships = raw.map<Internship>((json) {
        return Internship(
          id: json['id']?.toString() ?? '',
          title: json['title']?.toString() ?? '',
          company: json['company']?.toString() ?? '',
          companyInitials: json['company'] != null &&
                  json['company'].toString().isNotEmpty
              ? json['company'].toString()[0].toUpperCase()
              : 'C',
          location: json['location']?.toString() ?? '',
          duration: json['duration']?.toString() ?? '',
          salary: json['salary_label']?.toString() ?? 'Unpaid',
          description: json['description']?.toString() ?? '',
          requirements: _toStringList(json['requirements']),
          skills: _toStringList(json['skills']),
          category: json['category']?.toString() ?? 'Technology',
          isRemote: json['is_remote'] == 1 || json['is_remote'] == true,
          type: json['type']?.toString() ?? 'Full-time',
          colorIndex: (json['color_index'] as int?) ?? 0,
          isFavorite: false,
          isSaved: false,
          isApplied: false,
          isDraft: json['is_draft'] == 1 || json['is_draft'] == true,
        );
      }).toList();

      // ✔ FIX: sync provider listings too
      _providerListings = List.from(_internships);

    } catch (e) {
      debugPrint("Internship fetch error: $e");
      _internships = [];
      _providerListings = [];
    }

    _initialLoaded = true;
    _isLoading = false;
    notifyListeners();
  }

  // ─────────────────────────────────────────────
  // CATEGORY + SEARCH
  // ─────────────────────────────────────────────
  void setCategory(String category) {
    _selectedCategory = category;
    _initialLoaded = false;
    fetchInternships(forceRefresh: true);
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _initialLoaded = false;
    fetchInternships(forceRefresh: true);
  }

  // ─────────────────────────────────────────────
  // FAVORITE
  // ─────────────────────────────────────────────
  void toggleFavorite(String id) {
    final idx = _internships.indexWhere((i) => i.id == id);

    if (idx != -1) {
      _internships[idx].isFavorite = !_internships[idx].isFavorite;
      notifyListeners();
    }
  }

  // ─────────────────────────────────────────────
  // SAVE
  // ─────────────────────────────────────────────
  void toggleSaved(String id) {
    final idx = _internships.indexWhere((i) => i.id == id);

    if (idx != -1) {
      _internships[idx].isSaved = !_internships[idx].isSaved;
      notifyListeners();
    }
  }

  // ─────────────────────────────────────────────
  // APPLY (FIXED: wait for API first)
  // ─────────────────────────────────────────────
  Future<bool> applyInternship(
    String id, {
    String applicantName = '',
    String applicantEmail = '',
    String applicantRole = 'Student',
  }) async {
    final idx = _internships.indexWhere((i) => i.id == id);

    if (idx == -1 || _internships[idx].isApplied) return false;

    final internship = _internships[idx];

    final result = await ApiService.applyToInternship({
      'internship_id': id,
      'internship_title': internship.title,
      'company': internship.company,
      'applicant_name': applicantName,
      'applicant_email': applicantEmail,
      'applicant_role': applicantRole,
    });

    // ✔ FIX: only mark applied if API success
    if (result['error'] == null) {
      _internships[idx].isApplied = true;
      notifyListeners();
      return true;
    }

    return false;
  }

  // ─────────────────────────────────────────────
  // PROVIDER LISTINGS (FIXED SYNC)
  // ─────────────────────────────────────────────
  void addListing(Internship internship) {
    _providerListings.add(internship);
    _internships.add(internship); // ✔ important sync
    notifyListeners();
  }

  void deleteListing(String id) {
    _providerListings.removeWhere((i) => i.id == id);
    _internships.removeWhere((i) => i.id == id);
    notifyListeners();
  }

  void publishDraft(String id) {
    final idx = _providerListings.indexWhere((i) => i.id == id);

    if (idx != -1) {
      _providerListings[idx].isDraft = false;
      notifyListeners();
    }
  }

  // ─────────────────────────────────────────────
  // GET BY ID (FIXED SAFE)
  // ─────────────────────────────────────────────
  Internship? getById(String id) {
    try {
      return _internships.firstWhere((i) => i.id == id);
    } catch (_) {
      return null;
    }
  }

  // ─────────────────────────────────────────────
  // HELPERS
  // ─────────────────────────────────────────────
  static List<String> _toStringList(dynamic value) {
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
}

