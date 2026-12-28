import 'package:flutter/material.dart';

import 'package:mycharacterlist/app/widgets/layout/bottom_sheet_padding.dart';
import 'package:mycharacterlist/core/theme/app_colors.dart';
import 'package:mycharacterlist/features/randomizer/domain/entities/randomizer_animation.dart';

class RandomizerSettingsButton extends StatelessWidget {
  const RandomizerSettingsButton({
    super.key,
    required this.animation,
    required this.onAnimationChanged,
  });

  final RandomizerAnimation animation;
  final ValueChanged<RandomizerAnimation> onAnimationChanged;

  Future<void> _openSettings(BuildContext context) async {
    final selected = await showModalBottomSheet<RandomizerAnimation>(
      context: context,
      useSafeArea: false,
      isScrollControlled: true,
      builder: (sheetContext) => BottomSheetPadding(
        bottomMargin: 8,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(
              title: Text(
                'Animation',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            for (final option in RandomizerAnimation.values)
              ListTile(
                leading: Icon(_icon(option), color: AppColors.formAccent),
                title: Text(_title(option)),
                subtitle: Text(_description(option)),
                trailing: option == animation
                    ? const Icon(Icons.check, color: AppColors.formAccent)
                    : null,
                onTap: () => Navigator.pop(sheetContext, option),
              ),
          ],
        ),
      ),
    );

    if (selected != null && context.mounted) {
      onAnimationChanged(selected);
    }
  }

  IconData _icon(RandomizerAnimation option) => switch (option) {
    RandomizerAnimation.none => Icons.flash_on,
    RandomizerAnimation.roulette => Icons.swap_vert,
    RandomizerAnimation.card => Icons.style,
  };

  String _title(RandomizerAnimation option) => switch (option) {
    RandomizerAnimation.none => 'No animation',
    RandomizerAnimation.roulette => 'Roulette',
    RandomizerAnimation.card => 'Card',
  };

  String _description(RandomizerAnimation option) => switch (option) {
    RandomizerAnimation.none => 'Show the character right away',
    RandomizerAnimation.roulette => 'Scroll through characters and stop',
    RandomizerAnimation.card => 'Turn over a card with the character',
  };

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFD6D6D6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFF171717), width: 3.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openSettings(context),
        child: const Tooltip(
          message: 'Settings',
          child: SizedBox.square(
            dimension: 59,
            child: Icon(Icons.settings, size: 34, color: Colors.black),
          ),
        ),
      ),
    );
  }
}
