import 'dart:math';

import 'package:flutter/material.dart';

import 'package:mycharacterlist/features/characters/domain/entities/character.dart';
import 'package:mycharacterlist/features/randomizer/domain/entities/randomizer_animation.dart';
import 'package:mycharacterlist/features/randomizer/presentation/widgets/card_back.dart';
import 'package:mycharacterlist/features/randomizer/presentation/widgets/generated_block.dart';
import 'package:mycharacterlist/features/randomizer/presentation/widgets/roulette_image.dart';

/// Plays [animation] every time [generation] changes.
class AnimatedGeneratedBlock extends StatefulWidget {
  const AnimatedGeneratedBlock({
    super.key,
    required this.character,
    required this.reel,
    required this.generation,
    required this.animation,
    required this.onTap,
    required this.width,
    required this.imageHeight,
    required this.textHeight,
  });

  final Character? character;
  final List<Character> reel;
  final int generation;
  final RandomizerAnimation animation;
  final VoidCallback onTap;
  final double width;
  final double imageHeight;
  final double textHeight;

  @override
  State<AnimatedGeneratedBlock> createState() => _AnimatedGeneratedBlockState();
}

class _AnimatedGeneratedBlockState extends State<AnimatedGeneratedBlock>
    with SingleTickerProviderStateMixin {
  static const _rouletteDuration = Duration(milliseconds: 2600);
  static const _cardDuration = Duration(milliseconds: 1200);

  late final AnimationController _controller;

  /// Animation that is playing now, or none when the card is at rest.
  RandomizerAnimation _playing = RandomizerAnimation.none;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this)
      ..addStatusListener((status) {
        if (status.isCompleted) {
          setState(() => _playing = RandomizerAnimation.none);
        }
      });
  }

  @override
  void didUpdateWidget(AnimatedGeneratedBlock oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.generation != widget.generation) {
      _play();
    } else if (widget.character == null) {
      _controller.stop();
      _playing = RandomizerAnimation.none;
    }
  }

  void _play() {
    _playing = widget.animation;

    switch (_playing) {
      case RandomizerAnimation.none:
        _controller.stop();
      case RandomizerAnimation.roulette:
        _controller.duration = _rouletteDuration;
        _controller.forward(from: 0);
      case RandomizerAnimation.card:
        _controller.duration = _cardDuration;
        _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final character = widget.character;
    if (character == null) {
      return GeneratedBlock(
        character: null,
        width: widget.width,
        imageHeight: widget.imageHeight,
        textHeight: widget.textHeight,
      );
    }

    final isAtRest = _playing == RandomizerAnimation.none;
    final isSpinning = _playing == RandomizerAnimation.roulette;
    final block = GeneratedBlock(
      character: character,
      image: RouletteImage(
        key: ValueKey(widget.generation),
        animation: _controller,
        isSpinning: isSpinning,
        reel: widget.reel,
        character: character,
        width: widget.width,
        height: widget.imageHeight,
      ),
      isNameHidden: isSpinning,
      isAtRest: isAtRest,
      onTap: isAtRest ? widget.onTap : null,
      width: widget.width,
      imageHeight: widget.imageHeight,
      textHeight: widget.textHeight,
    );

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => _buildCard(
        child!,
        value: _playing == RandomizerAnimation.card ? _controller.value : 1,
      ),
      child: block,
    );
  }

  /// The card lies face down, then turns over and shows the character.
  Widget _buildCard(Widget front, {required double value}) {
    final flip = const Interval(
      0.15,
      1,
      curve: Curves.easeInOutCubic,
    ).transform(value);
    final lift = sin(flip * pi);
    final isBackVisible = flip < 0.5;

    // Each side turns only by a quarter, so neither of them is mirrored.
    final angle = (isBackVisible ? -flip : 1 - flip) * pi;

    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.001)
        ..rotateY(angle)
        ..scaleByDouble(1 + lift * 0.06, 1 + lift * 0.06, 1, 1),
      child: Stack(
        children: [
          Visibility.maintain(visible: !isBackVisible, child: front),
          if (isBackVisible) const Positioned.fill(child: CardBack()),
        ],
      ),
    );
  }
}
