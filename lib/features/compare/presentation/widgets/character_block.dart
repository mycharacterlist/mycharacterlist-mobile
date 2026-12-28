import 'package:flutter/material.dart';

import 'package:mycharacterlist/features/characters/domain/entities/character.dart';
import 'package:mycharacterlist/features/characters/presentation/widgets/character_image.dart';

class CharacterBlock extends StatelessWidget {
  const CharacterBlock({
    super.key,
    required this.character,
    required this.isSelected,
    required this.onTap,
  });

  final Character character;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 75,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 75,
              height: 65,
              decoration: BoxDecoration(
                color: const Color(0xFF404040),
                border: Border.all(
                  color: Colors.black,
                  width: 1,
                ),
              ),
              child: CharacterImage(
                imagePath: character.mainImagePath,
                characterFolder: character.id,
                width: 75,
                height: 65,
                placeholderIconSize: 40,
              ),
            ),
            Container(
              width: 75,
              height: 25,
              alignment: Alignment.center,
              color: isSelected
                  ? const Color(0xFF254A7B)
                  : const Color(0xFF3D4043),
              child: Text(
                character.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'JosefinSans',
                  fontSize: 18,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
