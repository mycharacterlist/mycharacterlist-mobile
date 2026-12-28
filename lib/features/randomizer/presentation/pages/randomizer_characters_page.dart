import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mycharacterlist/app/router/routes.dart';
import 'package:mycharacterlist/app/widgets/layout/app_appbar.dart';
import 'package:mycharacterlist/app/widgets/utils/system_view_padding.dart';
import 'package:mycharacterlist/core/presentation/listeners/view_model_error_listener.dart';
import 'package:mycharacterlist/features/randomizer/presentation/widgets/animated_generated_block.dart';
import 'package:mycharacterlist/features/randomizer/presentation/widgets/generate_button.dart';
import 'package:mycharacterlist/features/randomizer/presentation/widgets/randomizer_dropbox.dart';
import 'package:mycharacterlist/features/randomizer/presentation/widgets/randomizer_settings_button.dart';
import 'package:mycharacterlist/features/randomizer/randomizer_providers.dart';

class RandomizerCharactersPage extends ConsumerWidget {
  const RandomizerCharactersPage({super.key});

  Future<void> _openCharacter(
    BuildContext context,
    WidgetRef ref,
    String characterId,
  ) async {
    await context.push(AppRoutes.characterById(characterId));
    if (context.mounted) {
      await ref.read(randomizerViewModelProvider.notifier).refreshCharacter();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(randomizerViewModelProvider);
    final viewModel = ref.read(randomizerViewModelProvider.notifier);
    final lists = ref.watch(randomizerListsProvider).valueOrNull ?? const [];
    final character = state.character;

    listenViewModelError(
      ref,
      provider: randomizerViewModelProvider,
      selectError: (state) => state.errorMessage as String?,
      context: context,
      centered: true,
    );

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Randomizer',
        backgroundColor: const Color(0xFF1C004F),
        titleColor: const Color(0xFFFFFFFF),
        backButtonColor: const Color(0xFFFFFFFF),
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

          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 90,
                bottom: 25 + SystemViewPadding.bottomOf(context),
              ),
              child: Column(
                children: [
                  Expanded(
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: AnimatedGeneratedBlock(
                          character: character,
                          reel: state.reel,
                          generation: state.generation,
                          animation: state.animation,
                          onTap: () {
                            if (character != null) {
                              _openCharacter(context, ref, character.id);
                            }
                          },
                          width: 260,
                          imageHeight: 330,
                          textHeight: 65,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: 260,
                    height: 65,
                    child: GenerateButton(
                      onPressed: viewModel.generate,
                    ),
                  ),
                ],
              ),
            ),
          ),

          Positioned(
            top: 15,
            left: 15,
            right: 15,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 280),
                      child: RandomizerDropBox(
                        lists: lists,
                        selection: state.selection,
                        onChanged: viewModel.updateSelection,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                RandomizerSettingsButton(
                  animation: state.animation,
                  onAnimationChanged: viewModel.updateAnimation,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
