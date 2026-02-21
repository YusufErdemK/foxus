import 'package:uuid/uuid.dart';

const _uuid = Uuid();

class Subject {
  final String id;
  final String name;
  final int colorIndex;
  final String? teacher;
  final String? room;

  Subject({
    String? id,
    required this.name,
    this.colorIndex = 0,
    this.teacher,
    this.room,
  }) : id = id ?? _uuid.v4();

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'colorIndex': colorIndex,
    'teacher': teacher,
    'room': room,
  };

  factory Subject.fromJson(Map<String, dynamic> json) => Subject(
    id: json['id'],
    name: json['name'],
    colorIndex: json['colorIndex'] ?? 0,
    teacher: json['teacher'],
    room: json['room'],
  );

  Subject copyWith({
    String? name,
    int? colorIndex,
    String? teacher,
    String? room,
  }) => Subject(
    id: id,
    name: name ?? this.name,
    colorIndex: colorIndex ?? this.colorIndex,
    teacher: teacher ?? this.teacher,
    room: room ?? this.room,
  );
}

class ScheduleSlot {
  final String id;
  final String subjectId;
  final int dayIndex; // 0 = Monday
  final int period; // 1-indexed
  final String? note;

  ScheduleSlot({
    String? id,
    required this.subjectId,
    required this.dayIndex,
    required this.period,
    this.note,
  }) : id = id ?? _uuid.v4();

  Map<String, dynamic> toJson() => {
    'id': id,
    'subjectId': subjectId,
    'dayIndex': dayIndex,
    'period': period,
    'note': note,
  };

  factory ScheduleSlot.fromJson(Map<String, dynamic> json) => ScheduleSlot(
    id: json['id'],
    subjectId: json['subjectId'],
    dayIndex: json['dayIndex'],
    period: json['period'],
    note: json['note'],
  );
}

class Task {
  final String id;
  final String title;
  final String? subjectId;
  final bool isCompleted;
  final DateTime createdAt;
  final DateTime? dueDate;
  final String? note;

  Task({
    String? id,
    required this.title,
    this.subjectId,
    this.isCompleted = false,
    DateTime? createdAt,
    this.dueDate,
    this.note,
  }) : id = id ?? _uuid.v4(),
       createdAt = createdAt ?? DateTime.now();

  Task copyWith({
    String? title,
    String? subjectId,
    bool? isCompleted,
    DateTime? dueDate,
    String? note,
  }) => Task(
    id: id,
    title: title ?? this.title,
    subjectId: subjectId ?? this.subjectId,
    isCompleted: isCompleted ?? this.isCompleted,
    createdAt: createdAt,
    dueDate: dueDate ?? this.dueDate,
    note: note ?? this.note,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'subjectId': subjectId,
    'isCompleted': isCompleted,
    'createdAt': createdAt.toIso8601String(),
    'dueDate': dueDate?.toIso8601String(),
    'note': note,
  };

  factory Task.fromJson(Map<String, dynamic> json) => Task(
    id: json['id'],
    title: json['title'],
    subjectId: json['subjectId'],
    isCompleted: json['isCompleted'] ?? false,
    createdAt: DateTime.parse(json['createdAt']),
    dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate']) : null,
    note: json['note'],
  );
}

class ExtraQuestion {
  final String id;
  final String subjectId;
  final int count;
  final DateTime date;
  final String? note;

  ExtraQuestion({
    String? id,
    required this.subjectId,
    required this.count,
    DateTime? date,
    this.note,
  }) : id = id ?? _uuid.v4(),
       date = date ?? DateTime.now();

  Map<String, dynamic> toJson() => {
    'id': id,
    'subjectId': subjectId,
    'count': count,
    'date': date.toIso8601String(),
    'note': note,
  };

  factory ExtraQuestion.fromJson(Map<String, dynamic> json) => ExtraQuestion(
    id: json['id'],
    subjectId: json['subjectId'],
    count: json['count'] ?? 0,
    date: DateTime.parse(json['date']),
    note: json['note'],
  );
}
