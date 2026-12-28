import 'package:flutter/material.dart';

import 'package:mycharacterlist/features/characters/domain/entities/character.dart';
import 'package:mycharacterlist/features/characters/presentation/widgets/character_image.dart';

/// Scrolls through [reel] and stops at [character].
class RouletteImage extends StatelessWidget {
  const RouletteImage({
    super.key,
    required this.animation,
    required this.isSpinning,
    required this.reel,
    required this.character,
    required this.width,
    required this.height,
  });

  final Animation<double> animation;
  final bool isSpinning;
  final List<Character> reel;
  final Character character;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: OverflowBox(
        alignment: Alignment.topCenter,
        minHeight: 0,
        maxHeight: double.infinity,
        child: AnimatedBuilder(
          animation: animation,
          builder: (context, child) {
            final progress = Curves.easeOutQuart.transform(animation.value);
            return Transform.translate(
              offset: Offset(
                0,
                isSpinning ? -progress * reel.length * height : 0,
              ),
              child: child,
            );
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isSpinning)
                for (final (index, item) in reel.indexed)
                  _buildImage(item, key: ValueKey(index)),
              // The key keeps the loaded image when the spinning ends.
              _buildImage(character, key: const ValueKey('result')),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImage(Character item, {required Key key}) {
    return CharacterImage(
      key: key,
      imagePath: item.mainImagePath,
      characterFolder: item.id,
      width: width,
      height: height,
    );
  }
}
