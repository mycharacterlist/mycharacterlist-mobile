import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mycharacterlist/app/widgets/feedback/app_loading_indicator.dart';
import 'package:mycharacterlist/app/widgets/feedback/app_message_view.dart';
import 'package:mycharacterlist/core/errors/app_messages.dart';
import 'package:mycharacterlist/core/theme/app_typography.dart';
import 'package:mycharacterlist/features/characters/character_providers.dart';
import 'package:mycharacterlist/features/compare/compare_providers.dart';
import 'package:mycharacterlist/features/compare/domain/entities/compare_stat.dart';
import 'package:mycharacterlist/features/compare/domain/services/character_compare_service.dart';
import 'package:mycharacterlist/features/compare/presentation/widgets/compare_stat_row.dart';

class CompareStatsList extends ConsumerWidget {
  const CompareStatsList({
    super.key,
    required this.leftCharacterId,
    required this.rightCharacterId,
  });

  final String? leftCharacterId;
  final String? rightCharacterId;

  static const _dimmedColor = Color(0xFF9E9E9E);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final leftId = leftCharacterId;
    final rightId = rightCharacterId;
    final leftAsync =
        leftId == null ? null : ref.watch(compareSubjectProvider(leftId));
    final rightAsync =
        rightId == null ? null : ref.watch(compareSubjectProvider(rightId));
    final definitionsAsync = ref.watch(gradeDefinitionsProvider);
    final sources = [?leftAsync, ?rightAsync, definitionsAsync];

    if (sources.any((source) => source.hasError)) {
      return _message(AppMessages.couldNotLoadCharacters);
    }
    if (sources.any((source) => !source.hasValue)) {
      return const AppLoadingIndicator();
    }

    final left = leftAsync?.value;
    final right = rightAsync?.value;
    if (left == null && right == null) {
      return _message('Select characters to compare');
    }

    final stats = CharacterCompareService.buildStats(
      left: left,
      right: right,
      definitions: definitionsAsync.requireValue,
    );

    return Column(
      children: [
        for (final (index, stat) in stats.indexed) ...[
          if (index > 0) const SizedBox(height: 10),
          CompareStatRow(
            leftValue: stat.leftValue,
            title: stat.title,
            rightValue: stat.rightValue,
            leftColor: _isDimmed(stat.outcome, CompareOutcome.rightBetter)
                ? _dimmedColor
                : Colors.white,
            rightColor: _isDimmed(stat.outcome, CompareOutcome.leftBetter)
                ? _dimmedColor
                : Colors.white,
            leftFontSize: stat.isLongText ? 22 : 28,
            rightFontSize: stat.isLongText ? 22 : 28,
          ),
        ],
        const SizedBox(height: 20),
      ],
    );
  }

  bool _isDimmed(CompareOutcome outcome, CompareOutcome losingOutcome) {
    return outcome == losingOutcome || outcome == CompareOutcome.equal;
  }

  Widget _message(String message) {
    return AppMessageView(
      message: message,
      style: AppTypography.inlineMessage.copyWith(color: Colors.white),
    );
  }
}
