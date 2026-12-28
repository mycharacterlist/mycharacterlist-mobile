import 'dart:math';

import 'package:flutter/material.dart';
import 'package:mycharacterlist/app/widgets/layout/app_appbar.dart';
import 'package:mycharacterlist/app/widgets/utils/system_view_padding.dart';
import 'package:mycharacterlist/core/presentation/feedback/app_snack_bar.dart';
import 'package:mycharacterlist/features/compare/domain/entities/compare_anime_group.dart';
import 'package:mycharacterlist/features/compare/presentation/widgets/compare_character_picker.dart';
import 'package:mycharacterlist/features/compare/presentation/widgets/compare_stats_list.dart';
import 'package:mycharacterlist/features/compare/presentation/widgets/side_rectangle.dart';

class CompareAnimePage extends StatefulWidget {
  const CompareAnimePage({super.key});

  @override
  State<CompareAnimePage> createState() => _CompareAnimePageState();
}

class _CompareAnimePageState extends State<CompareAnimePage> {
  final ScrollController _scrollController = ScrollController();
  final FocusNode _leftSearchFocusNode = FocusNode();
  final FocusNode _rightSearchFocusNode = FocusNode();

  String? _leftCharacterId;
  String? _rightCharacterId;

  @override
  void dispose() {
    _scrollController.dispose();
    _leftSearchFocusNode.dispose();
    _rightSearchFocusNode.dispose();
    super.dispose();
  }

  /// Shows the best character of the anime that the other side does not use.
  void _selectAnime(CompareAnimeGroup group, {required bool isLeft}) {
    final oppositeId = isLeft ? _rightCharacterId : _leftCharacterId;
    final best = group.characters
        .where((character) => character.id != oppositeId)
        .firstOrNull;

    _setCharacter(best?.id, isLeft: isLeft);
  }

  void _selectCharacter(String characterId, {required bool isLeft}) {
    FocusManager.instance.primaryFocus?.unfocus();

    final oppositeId = isLeft ? _rightCharacterId : _leftCharacterId;
    if (characterId == oppositeId) {
      AppSnackBar.showCentered(context, 'This character is already selected');
      return;
    }

    _setCharacter(characterId, isLeft: isLeft);
  }

  void _setCharacter(String? characterId, {required bool isLeft}) {
    setState(() {
      if (isLeft) {
        _leftCharacterId = characterId;
      } else {
        _rightCharacterId = characterId;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final panelBottom = 15 + SystemViewPadding.bottomOf(context);
    // The body does not resize, so the bottom search is lifted above the keyboard.
    final keyboardOffset = max(
      0.0,
      MediaQuery.viewInsetsOf(context).bottom - panelBottom,
    );

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CustomAppBar(
        title: 'Compare page',
        backgroundColor: const Color(0xFF0D0F24),
        titleColor: const Color(0xFFFDFFCD),
        backButtonColor: const Color(0xFFFDFFCD),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/Compare_bg.jpg',
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            top: 5,
            left: 10,
            right: 10,
            bottom: panelBottom,
            child: Image.asset(
              'assets/images/cropped_rectangle_gray.png',
              fit: BoxFit.fill,
            ),
          ),
          Positioned(
            top: 5,
            left: 10,
            right: 10,
            bottom: panelBottom,
            child: Column(
              children: [
                SideRectangle(
                  focusNode: _leftSearchFocusNode,
                  selectedCharacterId: _leftCharacterId,
                  onAnimeSelected: (group) => _selectAnime(group, isLeft: true),
                  onCharacterSelected: (characterId) =>
                      _selectCharacter(characterId, isLeft: true),
                ),
                Expanded(
                  child: Scrollbar(
                    controller: _scrollController,
                    thumbVisibility: true,
                    trackVisibility: true,
                    thickness: 5,
                    radius: const Radius.circular(10),
                    child: CustomScrollView(
                      controller: _scrollController,
                      slivers: [
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(10, 5, 10, 10),
                          sliver: SliverToBoxAdapter(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: CompareCharacterPicker(
                                    characterId: _leftCharacterId,
                                    onPick: _leftSearchFocusNode.requestFocus,
                                    onRemove: () =>
                                        _setCharacter(null, isLeft: true),
                                    imageWidthFactor: 0.85,
                                    showSourceTitle: false,
                                  ),
                                ),
                                const SizedBox(width: 20),
                                Expanded(
                                  child: CompareCharacterPicker(
                                    characterId: _rightCharacterId,
                                    onPick: _rightSearchFocusNode.requestFocus,
                                    onRemove: () =>
                                        _setCharacter(null, isLeft: false),
                                    imageWidthFactor: 0.85,
                                    showSourceTitle: false,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SliverPadding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          sliver: SliverFillRemaining(
                            hasScrollBody: false,
                            child: CompareStatsList(
                              leftCharacterId: _leftCharacterId,
                              rightCharacterId: _rightCharacterId,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                ListenableBuilder(
                  listenable: _rightSearchFocusNode,
                  builder: (context, child) => Transform.translate(
                    offset: Offset(
                      0,
                      _rightSearchFocusNode.hasFocus ? -keyboardOffset : 0,
                    ),
                    child: child,
                  ),
                  child: SideRectangle(
                    focusNode: _rightSearchFocusNode,
                    selectedCharacterId: _rightCharacterId,
                    onAnimeSelected: (group) =>
                        _selectAnime(group, isLeft: false),
                    onCharacterSelected: (characterId) =>
                        _selectCharacter(characterId, isLeft: false),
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
