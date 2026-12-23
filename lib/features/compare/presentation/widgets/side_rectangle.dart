import 'package:flutter/material.dart';
import 'package:mycharacterlist/features/compare/presentation/widgets/compare_text_field.dart';
import 'package:mycharacterlist/features/compare/presentation/widgets/character_block.dart';

class SideRectangle extends StatelessWidget {
  const SideRectangle({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 160,
      color: const Color(0xFF808080),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 8,
          vertical: 5,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Expanded(
                  child: CustomTextField(),
                ),
                const SizedBox(width: 12),
                const Padding(
                  padding: EdgeInsets.only(top: 5),
                  child: Text(
                    'Results: 10',
                    style: TextStyle(
                      fontFamily: 'JosefinSans',
                      fontSize: 25,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            SizedBox(
              height: 90,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: const [
                    CharacterBlock(
                      imagePath: 'assets/images/LouiseTest.jpg',
                      title: 'Character 1',
                      textBackgroundColor: const Color(0xFF254A7B),
                    ),
                    SizedBox(width: 8),
                    CharacterBlock(
                      imagePath: 'assets/images/LouiseTest.jpg',
                      textBackgroundColor: const Color(0xFF3D4043),
                      title: 'Character 2',
                    ),
                    SizedBox(width: 8),
                    CharacterBlock(
                      imagePath: 'assets/images/LouiseTest.jpg',
                      title: 'Character 3',
                      textBackgroundColor: const Color(0xFF3D4043),
                    ),
                    SizedBox(width: 8),
                    CharacterBlock(
                      imagePath: 'assets/images/LouiseTest.jpg',
                      title: 'Character 4',
                      textBackgroundColor: const Color(0xFF3D4043),
                    ),
                  SizedBox(width: 8),
                  CharacterBlock(
                    imagePath: 'assets/images/LouiseTest.jpg',
                    title: 'Character 4',
                    textBackgroundColor: const Color(0xFF3D4043),
                  ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}