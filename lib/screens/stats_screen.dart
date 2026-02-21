import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final totalTasks = provider.tasks.length;
    final completedTasks = provider.completedTasks.length;
    final completionRate = totalTasks > 0 ? (completedTasks / totalTasks) : 0.0;
    final totalExtraQ = provider.totalExtraQuestions;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'İstatistik',
                      style: Theme.of(context).textTheme.displaySmall,
                    ).animate().fadeIn(duration: 400.ms),
                    Text(
                      '${provider.grade}. Sınıf performansın',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ).animate().fadeIn(delay: 100.ms),
                    const SizedBox(height: 24),
                    // Summary cards
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            icon: '✅',
                            label: 'Görev Tamamlama',
                            value:
                                '${(completionRate * 100).toStringAsFixed(0)}%',
                            subtitle: '$completedTasks / $totalTasks',
                            color: AppColors.success,
                          ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child:
                              _StatCard(
                                    icon: '📝',
                                    label: 'Ekstra Soru',
                                    value: '$totalExtraQ',
                                    subtitle: 'toplam soru',
                                    color: AppColors.accent,
                                  )
                                  .animate()
                                  .fadeIn(delay: 300.ms)
                                  .slideY(begin: 0.2, end: 0),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _CompletionBar(
                      rate: completionRate,
                    ).animate().fadeIn(delay: 350.ms),
                    const SizedBox(height: 28),
                    Text(
                      'Ders Bazlı Ekstra Sorular',
                      style: Theme.of(context).textTheme.titleLarge,
                    ).animate().fadeIn(delay: 400.ms),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
          if (provider.subjects.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Text(
                  'Henüz ders eklenmedi',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 100),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate((ctx, i) {
                  final subject = provider.subjects[i];
                  final q = provider.extraQuestionsForSubject(subject.id);
                  final maxQ = provider.subjects.fold<int>(
                    1,
                    (m, s) => provider.extraQuestionsForSubject(s.id) > m
                        ? provider.extraQuestionsForSubject(s.id)
                        : m,
                  );
                  final color =
                      AppColors.subjectColors[subject.colorIndex %
                          AppColors.subjectColors.length];

                  return _SubjectStatRow(
                        name: subject.name,
                        questions: q,
                        maxQuestions: maxQ,
                        color: color,
                      )
                      .animate()
                      .fadeIn(delay: (400 + i * 60).ms)
                      .slideX(begin: 0.05, end: 0);
                }, childCount: provider.subjects.length),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String icon;
  final String label;
  final String value;
  final String subtitle;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(icon, style: const TextStyle(fontSize: 28)),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: color,
              letterSpacing: -0.5,
            ),
          ),
          Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              letterSpacing: 0,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _CompletionBar extends StatelessWidget {
  final double rate;
  const _CompletionBar({required this.rate});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Genel İlerleme',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                '${(rate * 100).toStringAsFixed(0)}%',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(100),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: rate),
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOut,
              builder: (_, value, __) => LinearProgressIndicator(
                value: value,
                minHeight: 10,
                backgroundColor: AppColors.bg,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColors.success,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SubjectStatRow extends StatelessWidget {
  final String name;
  final int questions;
  final int maxQuestions;
  final Color color;

  const _SubjectStatRow({
    required this.name,
    required this.questions,
    required this.maxQuestions,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = maxQuestions > 0 ? questions / maxQuestions : 0.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  name,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$questions soru',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(100),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: ratio.toDouble()),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOut,
              builder: (_, value, __) => LinearProgressIndicator(
                value: value,
                minHeight: 6,
                backgroundColor: AppColors.bg,
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
