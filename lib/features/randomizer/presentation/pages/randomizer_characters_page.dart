import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mycharacterlist/app/widgets/layout/app_appbar.dart';
import 'package:mycharacterlist/features/randomizer/presentation/widgets/generate_button.dart';
import 'package:mycharacterlist/features/randomizer/presentation/widgets/generated_block.dart';
import 'package:mycharacterlist/features/randomizer/presentation/widgets/randomizer_dropbox.dart';

class RandomizerCharactersPage extends ConsumerWidget {
  const RandomizerCharactersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Randomizer',
        backgroundColor: const Color(0xFF1C004F),
        titleColor: const Color(0xFFFFFFFF),
        backButtonColor: const Color(0xFF000000),
      ),
      body: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/Randomizer_bg.jpg',
              fit: BoxFit.cover,
            ),
          ),

          Center(
            child: Padding(
              padding: const EdgeInsets.only(
                left: 20,
                right: 20,
                top: 50,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GeneratedBlock(
                    imagePath: 'assets/images/LouiseTest.jpg',
                    title: 'Louise Françoise Le Blanc de La Vallière',
                    subtitle: 'The Familiar of Zero',
                    width: 260,
                    imageHeight: 330,
                    textHeight: 65,
                  ),

                  const SizedBox(height: 40),

                  SizedBox(
                    width: 260,
                    height: 65,
                    child: GenerateButton(
                      onPressed: () {},
                    ),
                  ),
                ],
              ),
            ),
          ),

          Positioned(
            top: 15,
            left: 15,
            width: 280,
            child: RandomizerDropBox(
              onChanged: (value) {
                debugPrint('Selected: $value');
              },
            ),
          ),
        ],
      ),
    );
  }
}