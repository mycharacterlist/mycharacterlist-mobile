import 'package:flutter/material.dart';
import 'package:mycharacterlist/app/widgets/layout/app_appbar.dart';
import 'package:mycharacterlist/app/widgets/utils/system_view_padding.dart';
import 'package:mycharacterlist/features/compare/presentation/widgets/compare_character_picker.dart';
import 'package:mycharacterlist/features/compare/presentation/widgets/compare_select_character_dialog.dart';
import 'package:mycharacterlist/features/compare/presentation/widgets/compare_stats_list.dart';

class CompareCharactersPage extends StatefulWidget {
  const CompareCharactersPage({
    super.key,
  });

  @override
  State<CompareCharactersPage> createState() => _CompareCharactersPageState();
}

class _CompareCharactersPageState extends State<CompareCharactersPage> {
  final ScrollController _scrollController = ScrollController();

  String? _leftCharacterId;
  String? _rightCharacterId;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _pickCharacter({required bool isLeft}) async {
    final selectedId = await showDialog<String>(
      context: context,
      builder: (_) => CompareSelectCharacterDialog(
        excludedCharacterIds: {?_leftCharacterId, ?_rightCharacterId},
      ),
    );

    if (!mounted || selectedId == null) {
      return;
    }

    _setCharacter(selectedId, isLeft: isLeft);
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
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                children: [
                  const SizedBox(height: 5),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: CompareCharacterPicker(
                          characterId: _leftCharacterId,
                          onPick: () => _pickCharacter(isLeft: true),
                          onRemove: () => _setCharacter(null, isLeft: true),
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: CompareCharacterPicker(
                          characterId: _rightCharacterId,
                          onPick: () => _pickCharacter(isLeft: false),
                          onRemove: () => _setCharacter(null, isLeft: false),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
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
                            padding: const EdgeInsets.symmetric(horizontal: 8),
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
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
