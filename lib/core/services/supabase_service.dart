import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static final SupabaseService instance = SupabaseService._internal();

  SupabaseService._internal();

  final SupabaseClient client = Supabase.instance.client;

  // Stream of auth state shifts
  Stream<AuthState> get authStateChanges => client.auth.onAuthStateChange;

  User? get currentUser => client.auth.currentUser;

  bool get isAuthenticated => currentUser != null;

  /// Decode Roll Number to extract Year and Branch
  Map<String, dynamic> decodeRollNumber(String rollNumber) {
    final cleanRoll = rollNumber.trim().toUpperCase();
    String branch = 'Computer';
    int year = 1;

    if (cleanRoll.length >= 5) {
      // Decode Enrollment Year
      try {
        final yearDigits = int.parse(cleanRoll.substring(2, 4));
        final now = DateTime.now();
        int currentYearDigits = now.year % 100;
        if (now.month >= 7) {
          currentYearDigits += 1;
        }
        final diff = currentYearDigits - yearDigits;
        
        if (diff <= 0) {
          year = 1;
        } else if (diff >= 4) {
          year = 4;
        } else {
          year = diff;
        }
      } catch (_) {}

      // Decode Branch
      final branchDigit = cleanRoll.substring(4, 5);
      switch (branchDigit) {
        case '1':
          branch = 'Civil';
          break;
        case '2':
          branch = 'Mechanical';
          break;
        case '3':
          branch = 'Computer';
          break;
        case '4':
          branch = 'Electronics';
          break;
        default:
          branch = 'Computer';
          break;
      }
    }
    return {'branch': branch, 'year': year};
  }

  // ==========================================
  // AUTHENTICATION
  // ==========================================

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
    required String rollNumber,
    required String branch,
    required int semester,
  }) async {
    // 1. Auth signup (triggers public.profiles creation)
    final response = await client.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': fullName},
    );

    final user = response.user;
    if (user != null) {
      // Decode year from roll number
      final decoded = decodeRollNumber(rollNumber);
      final int year = decoded['year'];

      // 2. Perform client-side update on profiles for academic details
      await client.from('profiles').update({
        'roll_number': rollNumber,
        'branch': branch,
        'current_semester': semester,
        'year': year,
      }).eq('id', user.id);

      // 3. Initialize academic semesters (1 to 8)
      await bootstrapSemesters(user.id);
      
      // 4. Pre-populate subjects for their active semester
      await bootstrapSubjectsForSemester(user.id, semester, branch);

      // 5. Auto-sync real grades from eAkadamik portal for all completed semesters
      _syncAllGradesInBackground(rollNumber, semester);
    }

    return response;
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    final response = await client.auth.signInWithPassword(
      email: email,
      password: password,
    );
    
    final user = response.user;
    if (user != null) {
      // Ensure semesters are bootstrapped if not done already
      await bootstrapSemesters(user.id);
      
      // Fetch profile to see current semester
      final profile = await getProfile(user.id);
      if (profile != null && profile['current_semester'] != null) {
        final sem = profile['current_semester'] as int;
        final branch = profile['branch'] ?? 'Computer';
        await bootstrapSubjectsForSemester(user.id, sem, branch);

        // Auto-sync grades if roll number is available and no grades exist yet
        final rollNumber = profile['roll_number'] as String?;
        if (rollNumber != null && rollNumber.isNotEmpty) {
          final semesters = await getSemesters(user.id);
          final hasGrades = semesters.any((s) => s['gpa'] != null);
          if (!hasGrades) {
            _syncAllGradesInBackground(rollNumber, sem);
          }
        }
      }
    }
    
    return response;
  }

  Future<void> signOut() async {
    await client.auth.signOut();
  }

  // ==========================================
  // PROFILE METADATA & ONBOARDING
  // ==========================================

  Future<Map<String, dynamic>?> getProfile(String userId) async {
    try {
      final data = await client
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle()
          .timeout(const Duration(seconds: 3));
      return data;
    } catch (e) {
      if (kDebugMode) print('Error fetching profile: $e');
      // If the fetch fails or times out (which occurs if the session token is rejected 
      // or the user was deleted from the backend but remains cached locally), 
      // clear the cached session by signing out, which triggers navigation to the LoginScreen.
      try {
        await client.auth.signOut();
      } catch (_) {}
      return null;
    }
  }

  Future<void> completeOnboarding({
    required String userId,
    required String rollNumber,
    required String branch,
    required int semester,
  }) async {
    final decoded = decodeRollNumber(rollNumber);
    final int year = decoded['year'];

    // Update profile
    await client.from('profiles').update({
      'roll_number': rollNumber,
      'branch': branch,
      'current_semester': semester,
      'year': year,
    }).eq('id', userId);

    // Bootstrap semesters
    await bootstrapSemesters(userId);

    // Bootstrap subjects for the active semester
    await bootstrapSubjectsForSemester(userId, semester, branch);

    // Auto-sync real grades from eAkadamik portal in background if not done already
    final semesters = await getSemesters(userId);
    final hasGrades = semesters.any((s) => s['gpa'] != null);
    if (!hasGrades) {
      _syncAllGradesInBackground(rollNumber, semester);
    }
  }

  // ==========================================
  // ACADEMIC BOOTSTRAPPING
  // ==========================================

  /// Create semesters 1 through 8 in the database for the user if they don't exist
  Future<void> bootstrapSemesters(String userId) async {
    try {
      // Fetch user's current semester first
      final profile = await client.from('profiles').select('current_semester').eq('id', userId).maybeSingle();
      final int currentSemester = (profile != null && profile['current_semester'] != null)
          ? profile['current_semester'] as int
          : 1;

      // Check existing semesters
      final existing = await client.from('semesters').select('number').eq('user_id', userId);
      final existingNums = (existing as List).map((row) => row['number'] as int).toSet();

      final List<Map<String, dynamic>> newSemesters = [];

      for (int i = 1; i <= 8; i++) {
        if (!existingNums.contains(i)) {
          // GPA and rank are null until real grades are synced from the portal
          newSemesters.add({
            'user_id': userId,
            'number': i,
            'label': 'Semester $i',
            'gpa': null,
            'rank': null,
            'is_current': i == currentSemester,
          });
        }
      }

      if (newSemesters.isNotEmpty) {
        await client.from('semesters').insert(newSemesters);
      }

      // Always reconcile is_current for ALL rows to match profiles.current_semester.
      // This ensures the flag stays in sync even when the profile is updated externally
      // (e.g. via Supabase Dashboard, admin tool, or a future "edit profile" feature).
      await client
          .from('semesters')
          .update({'is_current': false})
          .eq('user_id', userId)
          .neq('number', currentSemester);

      await client
          .from('semesters')
          .update({'is_current': true})
          .eq('user_id', userId)
          .eq('number', currentSemester);
    } catch (e) {
      if (kDebugMode) print('Error bootstrapping semesters: $e');
    }
  }

  /// Populate user subjects for a semester from official branch_subjects lookup table
  Future<void> bootstrapSubjectsForSemester(String userId, int semesterNumber, String branch) async {
    try {
      // Fetch semesters row to get semester_id
      final semesterRow = await client
          .from('semesters')
          .select('id')
          .eq('user_id', userId)
          .eq('number', semesterNumber)
          .maybeSingle();

      if (semesterRow == null) return;
      final String semesterId = semesterRow['id'];

      // Check if user already has subjects loaded for this semester
      final existingSubjects = await client
          .from('subjects')
          .select('code')
          .eq('user_id', userId)
          .eq('semester_id', semesterId);

      if ((existingSubjects as List).isNotEmpty) return; // Already bootstrapped

      // Query canonical subjects for this branch and semester
      final canonical = await client
          .from('branch_subjects')
          .select()
          .eq('branch', branch)
          .eq('semester_number', semesterNumber);

      final List<Map<String, dynamic>> subjectsToInsert = [];

      for (var row in canonical as List) {
        // Icon mapping helper (fallback to a default book icon)
        final String iconName = row['icon_name'] ?? 'school_rounded';

        // Subjects are bootstrapped empty — real grades come from the portal sync
        subjectsToInsert.add({
          'user_id': userId,
          'semester_id': semesterId,
          'name': row['name'],
          'code': row['code'],
          'instructor': _getInstructorForSubject(row['name']),
          'icon_name': iconName,
          'total_score': null,
          'max_total': 100,
          'sort_order': row['sort_order'] ?? 0,
          'credits': row['credits'] != null ? double.tryParse(row['credits'].toString()) : null,
          'letter_grade': null,
        });
      }

      if (subjectsToInsert.isNotEmpty) {
        await client.from('subjects').insert(subjectsToInsert);
      }
    } catch (e) {
      if (kDebugMode) print('Error bootstrapping subjects: $e');
    }
  }

  // ==========================================
  // TASKS MANAGEMENT
  // ==========================================

  Future<List<Map<String, dynamic>>> getTasks(String userId) async {
    final response = await client
        .from('tasks')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: true);
    return List<Map<String, dynamic>>.from(response);
  }

  Future<Map<String, dynamic>> addTask({
    required String userId,
    required String title,
    required String badge,
    required String badgeStyle,
  }) async {
    final response = await client
        .from('tasks')
        .insert({
          'user_id': userId,
          'title': title,
          'badge': badge,
          'badge_style': badgeStyle,
          'is_checked': false,
        })
        .select()
        .single();
    return response;
  }

  Future<void> toggleTask(String taskId, bool isChecked) async {
    await client.from('tasks').update({'is_checked': isChecked}).eq('id', taskId);
  }

  Future<void> deleteTask(String taskId) async {
    await client.from('tasks').delete().eq('id', taskId);
  }

  // ==========================================
  // GRADES SCREEN DATA
  // ==========================================

  Future<List<Map<String, dynamic>>> getSemesters(String userId) async {
    final response = await client
        .from('semesters')
        .select()
        .eq('user_id', userId)
        .order('number', ascending: true);
    return List<Map<String, dynamic>>.from(response);
  }

  Future<List<Map<String, dynamic>>> getSubjectsWithBreakdown(String userId, String semesterId) async {
    final subjects = await client
        .from('subjects')
        .select('*, subject_score_breakdown(*)')
        .eq('user_id', userId)
        .eq('semester_id', semesterId)
        .order('sort_order', ascending: true);
    return List<Map<String, dynamic>>.from(subjects);
  }

  Future<List<Map<String, dynamic>>> getAllSubjects(String userId) async {
    final response = await client
        .from('subjects')
        .select()
        .eq('user_id', userId);
    return List<Map<String, dynamic>>.from(response);
  }

  Future<void> updateProfileCgpa(String userId, double cgpa) async {
    try {
      await client
          .from('profiles')
          .update({'cgpa': cgpa})
          .eq('id', userId);
    } catch (e) {
      if (kDebugMode) print('Error updating profile CGPA: $e');
    }
  }

  // ==========================================
  // NOTES & FOLDERS MANAGEMENT
  // ==========================================

  Future<List<Map<String, dynamic>>> getNotesFolders(String userId) async {
    final response = await client
        .from('notes_folders')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: true);
    return List<Map<String, dynamic>>.from(response);
  }

  Future<void> bootstrapFoldersIfEmpty(String userId, int semesterNumber, String branch) async {
    try {
      final existing = await getNotesFolders(userId);
      if (existing.isNotEmpty) return;

      // Bootstraps 3 default folders corresponding to current semester subjects
      final semesterRow = await client
          .from('semesters')
          .select('id')
          .eq('user_id', userId)
          .eq('number', semesterNumber)
          .maybeSingle();

      if (semesterRow == null) return;
      final String semesterId = semesterRow['id'];

      final subjects = await client
          .from('subjects')
          .select()
          .eq('user_id', userId)
          .eq('semester_id', semesterId)
          .limit(3);

      final List<Map<String, dynamic>> foldersToInsert = [];
      final List<String> folderStyles = ['primary', 'secondary', 'tertiary'];
      int idx = 0;

      for (var sub in subjects as List) {
        foldersToInsert.add({
          'user_id': userId,
          'subject_id': sub['id'],
          'name': sub['name'],
          'code': '${sub['code'] ?? 'GEN'} • ${sub['instructor'] ?? 'TBD'}',
          'icon_name': sub['icon_name'] ?? 'folder_rounded',
          'color_style': folderStyles[idx % folderStyles.length],
          'sort_order': idx,
        });
        idx++;
      }

      if (foldersToInsert.isNotEmpty) {
        await client.from('notes_folders').insert(foldersToInsert);
      }
    } catch (e) {
      if (kDebugMode) print('Error bootstrapping folders: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getNotes(String userId, String folderId) async {
    final response = await client
        .from('notes')
        .select()
        .eq('user_id', userId)
        .eq('folder_id', folderId)
        .order('is_pinned', ascending: false)
        .order('updated_at', ascending: false);
    return List<Map<String, dynamic>>.from(response);
  }

  Future<Map<String, dynamic>> createNote({
    required String userId,
    required String folderId,
    required String title,
    required String body,
    required String tag,
    required String tagStyle,
  }) async {
    final preview = body.length > 100 ? '${body.substring(0, 97)}...' : body;
    final response = await client
        .from('notes')
        .insert({
          'user_id': userId,
          'folder_id': folderId,
          'title': title,
          'body': body,
          'preview': preview,
          'tag': tag,
          'tag_style': tagStyle,
          'is_pinned': false,
        })
        .select()
        .single();
    return response;
  }

  Future<void> updateNote({
    required String noteId,
    required String title,
    required String body,
    required String tag,
  }) async {
    final preview = body.length > 100 ? '${body.substring(0, 97)}...' : body;
    await client.from('notes').update({
      'title': title,
      'body': body,
      'preview': preview,
      'tag': tag,
    }).eq('id', noteId);
  }

  Future<void> toggleNotePin(String noteId, bool isPinned) async {
    await client.from('notes').update({'is_pinned': isPinned}).eq('id', noteId);
  }

  Future<void> deleteNote(String noteId) async {
    await client.from('notes').delete().eq('id', noteId);
  }

  // ==========================================
  // SCHEDULE EVENTS
  // ==========================================

  Future<List<Map<String, dynamic>>> getScheduleEvents(String userId, String kind) async {
    final response = await client
        .from('schedule_events')
        .select()
        .eq('user_id', userId)
        .eq('schedule_kind', kind)
        .order('sort_order', ascending: true);
    return List<Map<String, dynamic>>.from(response);
  }

  // ==========================================
  // GRADE SYNC FROM eAKADAMIK PORTAL
  // ==========================================

  /// Sync grades from the eAkadamik portal for a specific semester.
  /// Calls the `fetch-grades` Supabase Edge Function which uses a headless
  /// browser to scrape the student's real results.
  Future<Map<String, dynamic>?> syncGradesFromPortal({
    required String rollNumber,
    required int semester,
  }) async {
    try {
      if (kDebugMode) print('[GradeSync] Syncing semester $semester for $rollNumber...');

      final response = await client.functions.invoke(
        'fetch-grades',
        body: {
          'username': rollNumber,
          'password': rollNumber, // eAkadamik uses roll number as password
          'semester': semester,
        },
      );

      if (response.status != 200) {
        if (kDebugMode) print('[GradeSync] Edge function returned status ${response.status}');
        return null;
      }

      final data = response.data as Map<String, dynamic>?;
      if (data != null && data['success'] == true) {
        if (kDebugMode) {
          final subjects = (data['data']?['subjects'] as List?)?.length ?? 0;
          final sgpa = data['data']?['summary']?['sgpa'];
          print('[GradeSync] Semester $semester synced: $subjects subjects, SGPA=$sgpa');
        }
        return data;
      } else {
        if (kDebugMode) print('[GradeSync] Sync failed: ${data?['error']}');
        return null;
      }
    } catch (e) {
      if (kDebugMode) print('[GradeSync] Error syncing semester $semester: $e');
      return null;
    }
  }

  /// Fire-and-forget: sync grades for all completed semesters in the background.
  /// This runs asynchronously without blocking the signup/login flow.
  void _syncAllGradesInBackground(String rollNumber, int currentSemester) {
    // Sync only completed semesters (strictly before current) — current semester grades aren't published yet
    Future<void>.microtask(() async {
      for (int sem = 1; sem < currentSemester; sem++) {
        try {
          await syncGradesFromPortal(rollNumber: rollNumber, semester: sem);
          // Small delay between requests to avoid hammering the portal
          await Future.delayed(const Duration(seconds: 1));
        } catch (e) {
          if (kDebugMode) print('[GradeSync] Background sync failed for sem $sem: $e');
        }
      }
      if (kDebugMode) print('[GradeSync] Background sync completed for all semesters.');
    });
  }

  // ==========================================
  // PRIVATE ACADEMIC LOOKUP HELPERS
  // ==========================================

  String _getInstructorForSubject(String subjectName) {
    final nameLower = subjectName.toLowerCase();
    if (nameLower.contains('math') || nameLower.contains('calculus') || nameLower.contains('probability')) {
      return 'Dr. Bell';
    } else if (nameLower.contains('physics') || nameLower.contains('chemistry')) {
      return 'Prof. Carter';
    } else if (nameLower.contains('algorithm') || nameLower.contains('programming') || nameLower.contains('structure')) {
      return 'Dr. Aris';
    } else if (nameLower.contains('operating') || nameLower.contains('network') || nameLower.contains('hardware')) {
      return 'Prof. Miller';
    } else if (nameLower.contains('database') || nameLower.contains('data')) {
      return 'Dr. Watson';
    } else if (nameLower.contains('concrete') || nameLower.contains('structural') || nameLower.contains('fluid')) {
      return 'Prof. Davis';
    }
    return 'Dr. Harris';
  }
}
