import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../services/schedule_generator.dart';
import '../theme/app_theme.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0; // 0 = grade, 1 = subjects
  String _selectedGrade = '9';
  final List<String> _selectedSubjects = [];
  bool _isLoading = false;

  final grades = [
    '1',
    '2',
    '3',
    '4',
    '5',
    '6',
    '7',
    '8',
    '9',
    '10',
    '11',
    '12',
  ];

  List<String> get _suggestedSubjects =>
      ScheduleGenerator.gradeDefaults[_selectedGrade] ?? [];

  Future<void> _finish() async {
    setState(() => _isLoading = true);
    final subjects = _selectedSubjects
        .asMap()
        .entries
        .map(
          (e) => Subject(
            name: e.value,
            colorIndex: e.key % AppColors.subjectColors.length,
          ),
        )
        .toList();
    await context.read<AppProvider>().setup(
      grade: _selectedGrade,
      subjects: subjects,
    );
    if (mounted) {
      Navigator.of(context).pushReplacementNamed('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.05, 0),
                  end: Offset.zero,
                ).animate(anim),
                child: child,
              ),
            ),
            child: _step == 0
                ? _GradeStep(
                    key: const ValueKey('grade'),
                    grades: grades,
                    selected: _selectedGrade,
                    onChanged: (g) => setState(() => _selectedGrade = g),
                    onNext: () => setState(() => _step = 1),
                  )
                : _SubjectsStep(
                    key: const ValueKey('subjects'),
                    suggested: _suggestedSubjects,
                    selected: _selectedSubjects,
                    grade: _selectedGrade,
                    onToggle: (s) {
                      setState(() {
                        if (_selectedSubjects.contains(s)) {
                          _selectedSubjects.remove(s);
                        } else {
                          _selectedSubjects.add(s);
                        }
                      });
                    },
                    onBack: () => setState(() => _step = 0),
                    onFinish: _finish,
                    isLoading: _isLoading,
                  ),
          ),
        ),
      ),
    );
  }
}

class _GradeStep extends StatelessWidget {
  final List<String> grades;
  final String selected;
  final ValueChanged<String> onChanged;
  final VoidCallback onNext;

  const _GradeStep({
    super.key,
    required this.grades,
    required this.selected,
    required this.onChanged,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 60),
        Text('🦊', style: const TextStyle(fontSize: 56)).animate().scale(
          delay: 100.ms,
          duration: 600.ms,
          curve: Curves.elasticOut,
        ),
        const SizedBox(height: 20),
        Text(
              'Foxus\'a\nHoş Geldin!',
              style: Theme.of(context).textTheme.displayLarge,
            )
            .animate()
            .fadeIn(delay: 200.ms, duration: 500.ms)
            .slideY(begin: 0.2, end: 0),
        const SizedBox(height: 8),
        Text(
          'Sınıfını seç, senin için en uygun\nders programını hazırlayalım.',
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary),
        ).animate().fadeIn(delay: 350.ms, duration: 500.ms),
        const SizedBox(height: 40),
        Text(
          'Kaçıncı sınıfsın?',
          style: Theme.of(context).textTheme.titleLarge,
        ).animate().fadeIn(delay: 400.ms),
        const SizedBox(height: 16),
        Expanded(
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.1,
            ),
            itemCount: grades.length,
            itemBuilder: (ctx, i) {
              final g = grades[i];
              final isSelected = g == selected;
              return GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onChanged(g);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.accent : AppColors.bgCard,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: AppColors.accent.withOpacity(0.3),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ]
                            : [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                      ),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$g.',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              'Sınıf',
                              style: TextStyle(
                                fontSize: 11,
                                color: isSelected
                                    ? Colors.white.withOpacity(0.8)
                                    : AppColors.textTertiary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                  .animate()
                  .fadeIn(delay: (400 + i * 40).ms)
                  .scale(
                    begin: const Offset(0.8, 0.8),
                    end: const Offset(1, 1),
                  );
            },
          ),
        ),
        _NextButton(onTap: onNext, label: 'Devam Et'),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _SubjectsStep extends StatefulWidget {
  final List<String> suggested;
  final List<String> selected;
  final String grade;
  final ValueChanged<String> onToggle;
  final VoidCallback onBack;
  final VoidCallback onFinish;
  final bool isLoading;

  const _SubjectsStep({
    super.key,
    required this.suggested,
    required this.selected,
    required this.grade,
    required this.onToggle,
    required this.onBack,
    required this.onFinish,
    required this.isLoading,
  });

  @override
  State<_SubjectsStep> createState() => _SubjectsStepState();
}

class _SubjectsStepState extends State<_SubjectsStep> {
  final TextEditingController _customController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Auto-select all suggested on first load
    if (widget.selected.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        for (final s in widget.suggested) {
          if (!widget.selected.contains(s)) {
            widget.onToggle(s);
          }
        }
      });
    }
  }

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  void _addCustom() {
    final name = _customController.text.trim();
    if (name.isNotEmpty && !widget.selected.contains(name)) {
      widget.onToggle(name);
      _customController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final allSubjects = [...widget.suggested];
    for (final s in widget.selected) {
      if (!allSubjects.contains(s)) allSubjects.add(s);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 40),
        GestureDetector(
          onTap: widget.onBack,
          child: Row(
            children: [
              const Icon(
                Icons.chevron_left_rounded,
                color: AppColors.accent,
                size: 22,
              ),
              Text('Geri', style: Theme.of(context).textTheme.labelLarge),
            ],
          ),
        ).animate().fadeIn(duration: 300.ms),
        const SizedBox(height: 20),
        Text(
          '${widget.grade}. Sınıf\nDerslerin',
          style: Theme.of(context).textTheme.displayMedium,
        ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.2, end: 0),
        const SizedBox(height: 6),
        Text(
          '${widget.grade}. sınıf için önerilen dersler seçili. İstediğini değiştirebilirsin.',
          style: Theme.of(context).textTheme.bodyMedium,
        ).animate().fadeIn(delay: 200.ms),
        const SizedBox(height: 24),
        Expanded(
          child: ListView(
            children: [
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: allSubjects.asMap().entries.map((e) {
                  final s = e.value;
                  final isSelected = widget.selected.contains(s);
                  return GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      widget.onToggle(s);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.accent : AppColors.bgCard,
                        borderRadius: BorderRadius.circular(100),
                        boxShadow: [
                          BoxShadow(
                            color: isSelected
                                ? AppColors.accent.withOpacity(0.25)
                                : Colors.black.withOpacity(0.04),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isSelected) ...[
                            const Icon(
                              Icons.check_rounded,
                              color: Colors.white,
                              size: 14,
                            ),
                            const SizedBox(width: 6),
                          ],
                          Text(
                            s,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ).animate().fadeIn(delay: (e.key * 40).ms);
                }).toList(),
              ),
              const SizedBox(height: 20),
              // Custom subject input
              Container(
                decoration: BoxDecoration(
                  color: AppColors.bgCard,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                    ),
                  ],
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _customController,
                        decoration: InputDecoration(
                          hintText: 'Özel ders ekle...',
                          hintStyle: TextStyle(
                            color: AppColors.textTertiary,
                            fontSize: 14,
                          ),
                          border: InputBorder.none,
                        ),
                        onSubmitted: (_) => _addCustom(),
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: _addCustom,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.accent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.add_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 400.ms),
            ],
          ),
        ),
        _NextButton(
          onTap: widget.selected.isNotEmpty ? widget.onFinish : null,
          label: 'Programı Oluştur 🚀',
          isLoading: widget.isLoading,
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _NextButton extends StatelessWidget {
  final VoidCallback? onTap;
  final String label;
  final bool isLoading;

  const _NextButton({
    required this.onTap,
    required this.label,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap != null
          ? () {
              HapticFeedback.mediumImpact();
              onTap!();
            }
          : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          gradient: onTap != null
              ? const LinearGradient(
                  colors: [AppColors.accent, AppColors.accentLight],
                )
              : null,
          color: onTap == null ? AppColors.bgTertiary : null,
          borderRadius: BorderRadius.circular(18),
          boxShadow: onTap != null
              ? [
                  BoxShadow(
                    color: AppColors.accent.withOpacity(0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : [],
        ),
        child: Center(
          child: isLoading
              ? const CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                )
              : Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
        ),
      ),
    ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.2, end: 0);
  }
}
