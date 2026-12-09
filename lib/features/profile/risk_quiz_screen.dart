import '../../l10n/app_locale.dart';
import '../../l10n/generated/app_localizations.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/providers.dart';

import '../../shared/theme.dart';
import '../../shared/widgets.dart';

/// Deterministic risk-profile score calculation (5..16).
int calculateRiskScore(List<String?> answers) {
  if (answers.length < 5) return 5;
  var score = 0;
  score += switch (answers[0]) {
    'wait' => 1,
    '1-3years' => 2,
    '3-5years' => 3,
    '5plus' => 4,
    _ => 1,
  };
  score += switch (answers[1]) {
    'none' => 1,
    'some' => 2,
    'experienced' => 3,
    _ => 1,
  };
  score += switch (answers[2]) {
    'sell' => 1,
    'hold' => 2,
    'buy' => 3,
    _ => 1,
  };
  score += switch (answers[3]) {
    'small' => 1,
    'moderate' => 2,
    'large' => 3,
    _ => 1,
  };
  score += switch (answers[4]) {
    'preserve' => 1,
    'balance' => 2,
    'growth' => 3,
    _ => 1,
  };
  return score;
}

/// Maps numeric score to a risk profile identifier.
String riskProfileFromScore(int score) {
  if (score <= 7) return 'conservative';
  if (score <= 11) return 'moderate';
  return 'growth';
}

class RiskQuizScreen extends ConsumerStatefulWidget {
  const RiskQuizScreen({super.key, this.startQuizDirectly = false});

  final bool startQuizDirectly;

  @override
  ConsumerState<RiskQuizScreen> createState() => _RiskQuizScreenState();
}

class _RiskQuizScreenState extends ConsumerState<RiskQuizScreen> {
  int _step = 0;
  final List<String?> _answers = List.filled(5, null);
  late bool _showingResult;
  String? _completedProfile;
  int? _lastScore;

  @override
  void initState() {
    super.initState();
    final auth = ref.read(authServiceProvider);
    final existing = auth.getRiskProfile();
    if (!widget.startQuizDirectly && existing != null) {
      _showingResult = true;
      _completedProfile = existing;
    } else {
      _showingResult = false;
    }
  }

  List<_QuizQuestion> _questions(AppLocalizations l10n) => [
    _QuizQuestion(
      question: l10n.riskQuizQ1,
      options: [
        ('wait', l10n.riskQuizQ1O1),
        ('1-3years', l10n.riskQuizQ1O2),
        ('3-5years', l10n.riskQuizQ1O3),
        ('5plus', l10n.riskQuizQ1O4),
      ],
    ),
    _QuizQuestion(
      question: l10n.riskQuizQ2,
      options: [
        ('none', l10n.riskQuizQ2O1),
        ('some', l10n.riskQuizQ2O2),
        ('experienced', l10n.riskQuizQ2O3),
      ],
    ),
    _QuizQuestion(
      question: l10n.riskQuizQ3,
      options: [
        ('sell', l10n.riskQuizQ3O1),
        ('hold', l10n.riskQuizQ3O2),
        ('buy', l10n.riskQuizQ3O3),
      ],
    ),
    _QuizQuestion(
      question: l10n.riskQuizQ4,
      options: [
        ('small', l10n.riskQuizQ4O1),
        ('moderate', l10n.riskQuizQ4O2),
        ('large', l10n.riskQuizQ4O3),
      ],
    ),
    _QuizQuestion(
      question: l10n.riskQuizQ5,
      options: [
        ('preserve', l10n.riskQuizQ5O1),
        ('balance', l10n.riskQuizQ5O2),
        ('growth', l10n.riskQuizQ5O3),
      ],
    ),
  ];

  Future<void> _finish() async {
    if (_answers.any((a) => a == null)) return;

    final score = calculateRiskScore(_answers);
    final profile = riskProfileFromScore(score);
    await ref
        .read(authServiceProvider)
        .setRiskQuizComplete(true, profile: profile);

    if (mounted) {
      setState(() {
        _lastScore = score;
        _completedProfile = profile;
        _showingResult = true;
      });
    }
  }

  void _restartQuiz() {
    setState(() {
      _step = 0;
      for (var i = 0; i < _answers.length; i++) {
        _answers[i] = null;
      }
      _showingResult = false;
    });
  }

  (String title, String description) _profileContent(
    AppLocalizations l10n,
    String profile,
  ) => switch (profile) {
    'conservative' => (
      l10n.riskProfileConservativeTitle,
      l10n.riskProfileConservativeDesc,
    ),
    'growth' => (
      l10n.riskProfileGrowthTitle,
      l10n.riskProfileGrowthDesc,
    ),
    _ => (
      l10n.riskProfileModerateTitle,
      l10n.riskProfileModerateDesc,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (_showingResult) {
      final profile = _completedProfile ?? 'moderate';
      final (title, description) = _profileContent(l10n, profile);
      return Scaffold(
        appBar: EditorialHeader(title: Text(l10n.riskProfile)),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
            children: [
              const EducationalDisclaimerBanner(),
              const SizedBox(height: 14),
              RecordGroup(
                color: context.colors.emphasis,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.riskQuizResultTitle,
                      style: TextStyle(
                        color: context.colors.emphasisMuted,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      title,
                      style: TextStyle(
                        color: context.colors.onEmphasis,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (_lastScore != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        l10n.riskProfileScoreLabel(_lastScore!),
                        style: TextStyle(
                          color: context.colors.progress,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              RecordGroup(
                child: Text(
                  description,
                  style: const TextStyle(fontSize: 13, height: 1.45),
                ),
              ),
              const SizedBox(height: 20),
              PrimaryAction(
                label: l10n.gotIt,
                onPressed: () => Navigator.pop(context),
              ),
              const SizedBox(height: 10),
              SecondaryAction(
                label: l10n.retakeRiskQuiz,
                onPressed: _restartQuiz,
              ),
            ],
          ),
        ),
      );
    }

    final questions = _questions(l10n);
    final question = questions[_step];

    return Scaffold(
      appBar: EditorialHeader(
        title: Text(l10n.riskAssessment),
        actions: [
          if (_answers.every((a) => a != null))
            TextButton(
              onPressed: _finish,
              child: Text(
                l10n.finish,
                style: TextStyle(color: context.colors.text),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
          children: [
            const EducationalDisclaimerBanner(),
            const SizedBox(height: 14),
            LinearProgressIndicator(
              value: (_step + 1) / questions.length,
              color: context.colors.text,
              backgroundColor: context.colors.subtleSurface,
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.riskQuizQuestionProgress(_step + 1, questions.length),
              style: TextStyle(color: context.colors.muted, fontSize: 12),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Text(
              question.question,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 20),
            Column(
              children: [
                for (final option in question.options)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _QuizOption(
                      label: option.$2,
                      selected: _answers[_step] == option.$1,
                      onTap: () => setState(() => _answers[_step] = option.$1),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                if (_step > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => setState(() => _step--),
                      child: Text(l10n.back),
                    ),
                  )
                else
                  const Expanded(child: SizedBox()),
                const SizedBox(width: 12),
                Expanded(
                  child: PrimaryAction(
                    label: _step == questions.length - 1
                        ? l10n.finish
                        : l10n.next,
                    onPressed: _answers[_step] != null
                        ? (_step == questions.length - 1
                              ? _finish
                              : () => setState(() => _step++))
                        : null,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuizQuestion {
  const _QuizQuestion({required this.question, required this.options});
  final String question;
  final List<(String, String)> options;
}

class _QuizOption extends StatelessWidget {
  const _QuizOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(16),
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: selected ? context.colors.emphasis : context.colors.surface,
        border: Border.all(
          color: selected ? context.colors.text : context.colors.outline,
          width: selected ? 2 : 1,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: selected ? context.colors.surface : Colors.transparent,
              border: Border.all(
                color: selected
                    ? context.colors.surface
                    : context.colors.outline,
                width: 2,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: selected
                ? Icon(Icons.check, color: context.colors.text, size: 16)
                : null,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: selected
                    ? context.colors.onEmphasis
                    : context.colors.text,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
