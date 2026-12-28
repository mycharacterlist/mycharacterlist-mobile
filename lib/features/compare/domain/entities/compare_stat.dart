enum CompareOutcome { leftBetter, rightBetter, equal, notCompared }

class CompareStat {
  const CompareStat({
    required this.title,
    required this.leftValue,
    required this.rightValue,
    this.outcome = CompareOutcome.notCompared,
    this.isLongText = false,
  });

  final String title;
  final String leftValue;
  final String rightValue;
  final CompareOutcome outcome;
  final bool isLongText;
}
