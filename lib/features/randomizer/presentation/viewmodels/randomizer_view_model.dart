import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mycharacterlist/core/errors/app_messages.dart';
import 'package:mycharacterlist/core/errors/error_mapper.dart';
import 'package:mycharacterlist/features/characters/domain/entities/character.dart';
import 'package:mycharacterlist/features/randomizer/domain/entities/randomizer_animation.dart';
import 'package:mycharacterlist/features/randomizer/domain/entities/randomizer_selection.dart';
import 'package:mycharacterlist/features/randomizer/domain/repositories/randomizer_repository.dart';

class RandomizerState {
  const RandomizerState({
    this.selection = const RandomizerSelection(includesLibrary: true),
    this.animation = RandomizerAnimation.roulette,
    this.character,
    this.reel = const [],
    this.generation = 0,
    this.isGenerating = false,
    this.errorMessage,
  });

  final RandomizerSelection selection;
  final RandomizerAnimation animation;
  final Character? character;

  /// Characters that the roulette scrolls through before [character].
  final List<Character> reel;

  /// Changes with every generated character and starts the animation.
  final int generation;
  final bool isGenerating;
  final String? errorMessage;
}

class RandomizerViewModel extends StateNotifier<RandomizerState> {
  RandomizerViewModel({
    required RandomizerRepository repository,
    Random? random,
  }) : _repository = repository,
       _random = random ?? Random(),
       super(const RandomizerState()) {
    _loadAnimation();
  }

  static const _reelLength = 9;

  final RandomizerRepository _repository;
  final Random _random;

  bool _isAnimationChosen = false;

  void updateSelection(RandomizerSelection selection) {
    _update(
      state.character,
      selection: selection,
      isGenerating: state.isGenerating,
    );
  }

  Future<void> updateAnimation(RandomizerAnimation animation) async {
    _isAnimationChosen = true;
    _update(
      state.character,
      animation: animation,
      isGenerating: state.isGenerating,
    );

    try {
      await _repository.saveAnimation(animation);
    } catch (_) {
      if (mounted) {
        _update(
          state.character,
          isGenerating: state.isGenerating,
          errorMessage: 'Could not save settings.',
        );
      }
    }
  }

  Future<void> _loadAnimation() async {
    final animation = await _repository.getAnimation();
    if (mounted && !_isAnimationChosen && animation != null) {
      _update(
        state.character,
        animation: animation,
        isGenerating: state.isGenerating,
      );
    }
  }

  Future<void> generate() async {
    if (state.isGenerating) {
      return;
    }

    _update(state.character, isGenerating: true);

    final selection = state.selection;
    if (selection.isEmpty) {
      _update(state.character, errorMessage: 'Select at least one list');
      return;
    }

    try {
      final characters = await _repository.getCharactersForRandomizer(
        selection,
      );
      if (!mounted) {
        return;
      }

      if (characters.isEmpty) {
        _update(null, errorMessage: 'No characters in the selected lists');
        return;
      }

      _update(
        _pickRandom(characters),
        reel: _buildReel(characters),
        generation: state.generation + 1,
      );
    } catch (error) {
      if (mounted) {
        _update(
          state.character,
          errorMessage: ErrorMapper.userMessage(
            error,
            fallback: AppMessages.couldNotLoadCharacters,
          ),
        );
      }
    }
  }

  /// The shown character may be edited or deleted from its page.
  Future<void> refreshCharacter() async {
    final id = state.character?.id;
    if (id == null) {
      return;
    }

    try {
      final character = await _repository.getCharacterById(id);
      if (mounted && state.character?.id == id) {
        _update(character, isGenerating: state.isGenerating);
      }
    } catch (error) {
      if (mounted) {
        _update(
          state.character,
          isGenerating: state.isGenerating,
          errorMessage: ErrorMapper.userMessage(
            error,
            fallback: AppMessages.couldNotLoadCharacter,
          ),
        );
      }
    }
  }

  /// Never repeats the current character while there are other options.
  Character _pickRandom(List<Character> characters) {
    final others = characters
        .where((character) => character.id != state.character?.id)
        .toList();
    final candidates = others.isEmpty ? characters : others;
    return candidates[_random.nextInt(candidates.length)];
  }

  /// Starts from the shown character so the roulette continues from it.
  List<Character> _buildReel(List<Character> characters) {
    final previous = state.character;
    final shuffled = [...characters]..shuffle(_random);
    return [?previous, ...shuffled].take(_reelLength).toList();
  }

  void _update(
    Character? character, {
    RandomizerSelection? selection,
    RandomizerAnimation? animation,
    List<Character>? reel,
    int? generation,
    bool isGenerating = false,
    String? errorMessage,
  }) {
    state = RandomizerState(
      selection: selection ?? state.selection,
      animation: animation ?? state.animation,
      character: character,
      reel: reel ?? state.reel,
      generation: generation ?? state.generation,
      isGenerating: isGenerating,
      errorMessage: errorMessage,
    );
  }
}
