import 'package:flutter/material.dart';

import 'package:mycharacterlist/app/widgets/text/marquee_text.dart';
import 'package:mycharacterlist/features/characters/domain/entities/character.dart';
import 'package:mycharacterlist/features/characters/presentation/widgets/character_image.dart';

class GeneratedBlock extends StatelessWidget {
  const GeneratedBlock({
    super.key,
    required this.character,
    this.image,
    this.isNameHidden = false,
    this.isAtRest = true,
    this.onTap,
    this.width = 150,
    this.imageHeight = 170,
    this.textHeight = 65,
    this.textBackgroundColor = const Color(0xFFAAAAAA),
  });

  /// Without a character the block is an empty semi-transparent frame.
  final Character? character;

  /// Replaces the character image, for example with an animated one.
  final Widget? image;
  final bool isNameHidden;
  final bool isAtRest;
  final VoidCallback? onTap;
  final double width;
  final double imageHeight;
  final double textHeight;
  final Color textBackgroundColor;

  @override
  Widget build(BuildContext context) {
    final character = this.character;

    if (character == null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: width,
            height: imageHeight,
            color: textBackgroundColor.withValues(alpha: 0.45),
          ),
          Container(
            width: width,
            height: textHeight,
            color: textBackgroundColor.withValues(alpha: 0.6),
          ),
        ],
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: width,
            height: imageHeight,
            color: Colors.white,
            child:
                image ??
                CharacterImage(
                  key: ValueKey(character.id),
                  imagePath: character.mainImagePath,
                  characterFolder: character.id,
                  width: width,
                  height: imageHeight,
                ),
          ),
          Container(
            width: width,
            constraints: BoxConstraints(
              minHeight: textHeight,
            ),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(
              horizontal: 5,
              vertical: 5,
            ),
            color: textBackgroundColor,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ShaderMask(
                  shaderCallback: (bounds) {
                    return const LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        Color(0xFF000000),
                        Color(0xFF9C008F),
                      ],
                    ).createShader(bounds);
                  },
                  child: Text(
                    isNameHidden ? '???' : character.name,
                    textAlign: TextAlign.center,
                    softWrap: true,
                    style: const TextStyle(
                      fontFamily: 'JosefinSlab',
                      fontSize: 25,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                MarqueeText(
                  // Marquee checks its visibility on creation, so it is
                  // recreated once the card stops moving.
                  key: ValueKey(isAtRest),
                  text: isNameHidden ? '' : character.sourceTitle,
                  alignment: Alignment.center,
                  style: const TextStyle(
                    fontFamily: 'JosefinSlab',
                    fontSize: 22,
                    height: 1.2,
                    fontStyle: FontStyle.italic,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}