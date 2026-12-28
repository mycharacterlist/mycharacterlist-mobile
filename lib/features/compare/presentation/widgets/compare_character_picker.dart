import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mycharacterlist/app/widgets/text/marquee_text.dart';
import 'package:mycharacterlist/features/characters/presentation/widgets/character_image.dart';
import 'package:mycharacterlist/features/compare/compare_providers.dart';
import 'package:mycharacterlist/features/compare/presentation/controllers/compare_controller.dart';

class CompareCharacterPicker extends ConsumerWidget {
  const CompareCharacterPicker({
    super.key,
    required this.characterId,
    required this.onPick,
    required this.onRemove,
    this.imageWidthFactor = 1,
    this.showSourceTitle = true,
  });

  final String? characterId;
  final VoidCallback onPick;
  final VoidCallback onRemove;
  final double imageWidthFactor;
  final bool showSourceTitle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = characterId;
    final character = id == null
        ? null
        : ref.watch(compareSubjectProvider(id)).valueOrNull?.character;

    final textScaler = MediaQuery.textScalerOf(context);

    return Column(
      children: [
        FractionallySizedBox(
          widthFactor: imageWidthFactor,
          child: GestureDetector(
            onTap: character == null
                ? onPick
                : () => ref
                      .read(compareControllerProvider)
                      .showCharacterOptionsSheet(
                        context,
                        character: character,
                        onReplace: onPick,
                        onRemove: onRemove,
                      ),
            child: AspectRatio(
              aspectRatio: 0.75,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(
                    color: Colors.black,
                    width: 2,
                  ),
                ),
                child: character == null
                    ? const Center(
                        child: Icon(
                          Icons.add,
                          size: 60,
                          color: Colors.black,
                        ),
                      )
                    : LayoutBuilder(
                        builder: (context, constraints) => CharacterImage(
                          imagePath: character.mainImagePath,
                          characterFolder: character.id,
                          width: constraints.maxWidth,
                          height: constraints.maxHeight,
                        ),
                      ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 3),
        // Fixed line heights keep both sides aligned for any alphabet.
        SizedBox(
          height: textScaler.scale(32),
          child: MarqueeText(
            text: character?.name ?? 'Character name',
            alignment: Alignment.center,
            style: const TextStyle(
              fontSize: 25,
              height: 1.2,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontFamily: 'JosefinSans',
            ),
          ),
        ),
        if (showSourceTitle)
          SizedBox(
            height: textScaler.scale(24),
            child: MarqueeText(
              text: character?.sourceTitle ?? 'Anime name',
              alignment: Alignment.center,
              style: const TextStyle(
                fontSize: 18,
                height: 1.2,
                color: Colors.white,
                fontFamily: 'Jura',
              ),
            ),
          ),
      ],
    );
  }
}
