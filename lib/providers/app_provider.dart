import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../services/schedule_generator.dart';

class AppProvider extends ChangeNotifier {
  List<Subject> _subjects = [];
  List<ScheduleSlot> _schedule = [];
  List<Task> _tasks = [];
  List<ExtraQuestion> _extraQuestions = [];
  String _grade = '9';
  bool _isLoaded = false;

  List<Subject> get subjects => _subjects;
  List<ScheduleSlot> get schedule => _schedule;
  List<Task> get tasks => _tasks;
  List<ExtraQuestion> get extraQuestions => _extraQuestions;
  String get grade => _grade;
  bool get isLoaded => _isLoaded;

  // Convenience
  Subject? subjectById(String id) =>
      _subjects.where((s) => s.id == id).isNotEmpty
      ? _subjects.firstWhere((s) => s.id == id)
      : null;

  List<ScheduleSlot> slotsForDay(int dayIndex) =>
      _schedule.where((s) => s.dayIndex == dayIndex).toList()
        ..sort((a, b) => a.period.compareTo(b.period));

  List<Task> get pendingTasks => _tasks.where((t) => !t.isCompleted).toList();
  List<Task> get completedTasks => _tasks.where((t) => t.isCompleted).toList();

  int extraQuestionsForSubject(String subjectId) => _extraQuestions
      .where((q) => q.subjectId == subjectId)
      .fold(0, (sum, q) => sum + q.count);

  int get totalExtraQuestions =>
      _extraQuestions.fold(0, (sum, q) => sum + q.count);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _grade = prefs.getString('grade') ?? '9';

    final subjectsJson = prefs.getString('subjects');
    if (subjectsJson != null) {
      final list = jsonDecode(subjectsJson) as List;
      _subjects = list.map((e) => Subject.fromJson(e)).toList();
    }

    final scheduleJson = prefs.getString('schedule');
    if (scheduleJson != null) {
      final list = jsonDecode(scheduleJson) as List;
      _schedule = list.map((e) => ScheduleSlot.fromJson(e)).toList();
    }

    final tasksJson = prefs.getString('tasks');
    if (tasksJson != null) {
      final list = jsonDecode(tasksJson) as List;
      _tasks = list.map((e) => Task.fromJson(e)).toList();
    }

    final eqJson = prefs.getString('extraQuestions');
    if (eqJson != null) {
      final list = jsonDecode(eqJson) as List;
      _extraQuestions = list.map((e) => ExtraQuestion.fromJson(e)).toList();
    }

    _isLoaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('grade', _grade);
    await prefs.setString(
      'subjects',
      jsonEncode(_subjects.map((s) => s.toJson()).toList()),
    );
    await prefs.setString(
      'schedule',
      jsonEncode(_schedule.map((s) => s.toJson()).toList()),
    );
    await prefs.setString(
      'tasks',
      jsonEncode(_tasks.map((t) => t.toJson()).toList()),
    );
    await prefs.setString(
      'extraQuestions',
      jsonEncode(_extraQuestions.map((q) => q.toJson()).toList()),
    );
  }

  // GRADE
  Future<void> setGrade(String grade) async {
    _grade = grade;
    await _save();
    notifyListeners();
  }

  // SUBJECTS
  Future<void> addSubject(Subject subject) async {
    _subjects.add(subject);
    await _save();
    notifyListeners();
  }

  Future<void> updateSubject(Subject subject) async {
    final idx = _subjects.indexWhere((s) => s.id == subject.id);
    if (idx != -1) {
      _subjects[idx] = subject;
      await _save();
      notifyListeners();
    }
  }

  Future<void> removeSubject(String id) async {
    _subjects.removeWhere((s) => s.id == id);
    _schedule.removeWhere((s) => s.subjectId == id);
    await _save();
    notifyListeners();
  }

  Future<void> setSubjects(List<Subject> subjects) async {
    _subjects = subjects;
    await _save();
    notifyListeners();
  }

  // SCHEDULE
  Future<void> generateSchedule() async {
    _schedule = ScheduleGenerator.generate(subjects: _subjects, grade: _grade);
    await _save();
    notifyListeners();
  }

  Future<void> setSchedule(List<ScheduleSlot> schedule) async {
    _schedule = schedule;
    await _save();
    notifyListeners();
  }

  Future<void> addSlot(ScheduleSlot slot) async {
    _schedule.add(slot);
    await _save();
    notifyListeners();
  }

  Future<void> removeSlot(String id) async {
    _schedule.removeWhere((s) => s.id == id);
    await _save();
    notifyListeners();
  }

  // TASKS
  Future<void> addTask(Task task) async {
    _tasks.insert(0, task);
    await _save();
    notifyListeners();
  }

  Future<void> toggleTask(String id) async {
    final idx = _tasks.indexWhere((t) => t.id == id);
    if (idx != -1) {
      _tasks[idx] = _tasks[idx].copyWith(isCompleted: !_tasks[idx].isCompleted);
      await _save();
      notifyListeners();
    }
  }

  Future<void> removeTask(String id) async {
    _tasks.removeWhere((t) => t.id == id);
    await _save();
    notifyListeners();
  }

  // EXTRA QUESTIONS
  Future<void> addExtraQuestions(ExtraQuestion eq) async {
    _extraQuestions.add(eq);
    await _save();
    notifyListeners();
  }

  Future<void> removeExtraQuestion(String id) async {
    _extraQuestions.removeWhere((q) => q.id == id);
    await _save();
    notifyListeners();
  }

  // SETUP: Set grade and subjects, generate schedule
  Future<void> setup({
    required String grade,
    required List<Subject> subjects,
  }) async {
    _grade = grade;
    _subjects = subjects;
    _schedule = ScheduleGenerator.generate(subjects: subjects, grade: grade);
    await _save();
    notifyListeners();
  }
}
