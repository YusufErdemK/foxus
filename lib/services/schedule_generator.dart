import '../models/models.dart';

/// Auto-generates a weekly schedule based on grade level and subjects.
/// Applies pedagogical best practices (e.g., core subjects in mornings).
class ScheduleGenerator {
  /// Grade-level subject recommendations
  static Map<String, List<String>> gradeDefaults = {
    '1': [
      'Türkçe',
      'Matematik',
      'Hayat Bilgisi',
      'Görsel Sanatlar',
      'Beden Eğitimi',
      'Müzik',
    ],
    '2': [
      'Türkçe',
      'Matematik',
      'Hayat Bilgisi',
      'Görsel Sanatlar',
      'Beden Eğitimi',
      'Müzik',
    ],
    '3': [
      'Türkçe',
      'Matematik',
      'Fen Bilimleri',
      'Sosyal Bilgiler',
      'Görsel Sanatlar',
      'Beden Eğitimi',
      'Müzik',
    ],
    '4': [
      'Türkçe',
      'Matematik',
      'Fen Bilimleri',
      'Sosyal Bilgiler',
      'İngilizce',
      'Görsel Sanatlar',
      'Beden Eğitimi',
    ],
    '5': [
      'Türkçe',
      'Matematik',
      'Fen Bilimleri',
      'Sosyal Bilgiler',
      'İngilizce',
      'Din Kültürü',
      'Beden Eğitimi',
      'Müzik',
    ],
    '6': [
      'Türkçe',
      'Matematik',
      'Fen Bilimleri',
      'Sosyal Bilgiler',
      'İngilizce',
      'Din Kültürü',
      'Beden Eğitimi',
      'Görsel Sanatlar',
    ],
    '7': [
      'Türkçe',
      'Matematik',
      'Fen Bilimleri',
      'Sosyal Bilgiler',
      'İngilizce',
      'Din Kültürü',
      'Beden Eğitimi',
      'Müzik',
    ],
    '8': [
      'Türkçe',
      'Matematik',
      'Fen Bilimleri',
      'İnkılap Tarihi',
      'İngilizce',
      'Din Kültürü',
      'Beden Eğitimi',
    ],
    '9': [
      'Türk Dili ve Edebiyatı',
      'Matematik',
      'Fizik',
      'Kimya',
      'Biyoloji',
      'Tarih',
      'Coğrafya',
      'İngilizce',
      'Beden Eğitimi',
    ],
    '10': [
      'Türk Dili ve Edebiyatı',
      'Matematik',
      'Fizik',
      'Kimya',
      'Biyoloji',
      'Tarih',
      'Coğrafya',
      'İngilizce',
      'Felsefe',
    ],
    '11': [
      'Türk Dili ve Edebiyatı',
      'Matematik',
      'Fizik',
      'Kimya',
      'Biyoloji',
      'Tarih',
      'Coğrafya',
      'İngilizce',
      'Felsefe',
    ],
    '12': [
      'Türk Dili ve Edebiyatı',
      'Matematik',
      'Fizik',
      'Kimya',
      'Biyoloji',
      'Tarih',
      'Coğrafya',
      'İngilizce',
    ],
  };

  /// Weekly periods per subject priority level
  static Map<String, int> _subjectWeeklyLoad(String grade, String subject) {
    final isHighSchool = int.tryParse(grade) != null && int.parse(grade) >= 9;
    // Core academic subjects get more periods
    final coreSubjects = [
      'Matematik',
      'Türkçe',
      'Türk Dili ve Edebiyatı',
      'Fizik',
      'Kimya',
      'Biyoloji',
      'Fen Bilimleri',
    ];
    final mediumSubjects = [
      'İngilizce',
      'Tarih',
      'Coğrafya',
      'Sosyal Bilgiler',
      'İnkılap Tarihi',
    ];
    if (coreSubjects.any((s) => subject.contains(s.split(' ').first))) {
      return {'periods': isHighSchool ? 4 : 5};
    } else if (mediumSubjects.any(
      (s) => subject.contains(s.split(' ').first),
    )) {
      return {'periods': isHighSchool ? 3 : 2};
    }
    return {'periods': 1};
  }

  static List<ScheduleSlot> generate({
    required List<Subject> subjects,
    required String grade,
    int periodsPerDay = 8,
  }) {
    final slots = <ScheduleSlot>[];
    // 5 days: Mon-Fri
    const days = 5;

    // Build a load map
    final loadMap = <String, int>{};
    for (final s in subjects) {
      final load = _subjectWeeklyLoad(grade, s.name);
      loadMap[s.id] = load['periods']!;
    }

    // Create a grid: [day][period] = subjectId?
    final grid = List.generate(
      days,
      (_) => List<String?>.filled(periodsPerDay, null),
    );

    // Sort subjects: core first
    final coreNames = [
      'Matematik',
      'Türkçe',
      'Türk Dili',
      'Fizik',
      'Kimya',
      'Biyoloji',
      'Fen',
    ];
    final sortedSubjects = [...subjects]
      ..sort((a, b) {
        final aIsCore = coreNames.any((c) => a.name.contains(c)) ? 0 : 1;
        final bIsCore = coreNames.any((c) => b.name.contains(c)) ? 0 : 1;
        return aIsCore.compareTo(bIsCore);
      });

    // Assign periods
    for (final subject in sortedSubjects) {
      int remaining = loadMap[subject.id] ?? 1;
      for (int d = 0; d < days && remaining > 0; d++) {
        for (int p = 0; p < periodsPerDay && remaining > 0; p++) {
          if (grid[d][p] == null) {
            grid[d][p] = subject.id;
            remaining--;
          }
        }
      }
    }

    // Convert grid to slots
    for (int d = 0; d < days; d++) {
      for (int p = 0; p < periodsPerDay; p++) {
        if (grid[d][p] != null) {
          slots.add(
            ScheduleSlot(subjectId: grid[d][p]!, dayIndex: d, period: p + 1),
          );
        }
      }
    }

    return slots;
  }
}
