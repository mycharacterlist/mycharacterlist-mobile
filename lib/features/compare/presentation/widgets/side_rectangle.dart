import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mycharacterlist/core/errors/app_messages.dart';
import 'package:mycharacterlist/core/text/text_editing_utils.dart';
import 'package:mycharacterlist/features/compare/compare_providers.dart';
import 'package:mycharacterlist/features/compare/domain/entities/compare_anime_group.dart';
import 'package:mycharacterlist/features/compare/presentation/widgets/anime_chip.dart';
import 'package:mycharacterlist/features/compare/presentation/widgets/character_block.dart';
import 'package:mycharacterlist/features/compare/presentation/widgets/compare_text_field.dart';

class SideRectangle extends ConsumerStatefulWidget {
  const SideRectangle({
    super.key,
    required this.focusNode,
    required this.selectedCharacterId,
    required this.onAnimeSelected,
    required this.onCharacterSelected,
  });

  final FocusNode focusNode;
  final String? selectedCharacterId;
  final ValueChanged<CompareAnimeGroup> onAnimeSelected;
  final ValueChanged<String> onCharacterSelected;

  @override
  ConsumerState<SideRectangle> createState() => _SideRectangleState();
}

class _SideRectangleState extends ConsumerState<SideRectangle> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedAnime;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _selectAnime(CompareAnimeGroup group) {
    widget.focusNode.unfocus();
    setState(() {
      _selectedAnime = group.title;
      setCollapsedControllerText(_searchController, group.title);
    });
    widget.onAnimeSelected(group);
  }

  void _clearSearch() {
    setState(() {
      _selectedAnime = null;
      _searchController.clear();
    });
  }

  List<CompareAnimeGroup> _filterGroups(List<CompareAnimeGroup> groups) {
    final query = _searchController.text;
    if (normalizeSearchText(query).isEmpty) {
      return groups;
    }

    return groups
        .where((group) => matchesSearchQuery(query, group.title))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final groupsAsync = ref.watch(compareAnimeGroupsProvider);
    final groups = groupsAsync.valueOrNull ?? const <CompareAnimeGroup>[];
    final selectedGroup = groups
        .where((group) => group.title == _selectedAnime)
        .firstOrNull;
    final filteredGroups = _filterGroups(groups);
    final resultsCount =
        selectedGroup?.characters.length ?? filteredGroups.length;

    return Container(
      width: double.infinity,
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
                Expanded(
                  child: CustomTextField(
                    controller: _searchController,
                    focusNode: widget.focusNode,
                    onChanged: (_) => setState(() => _selectedAnime = null),
                    onClear: _clearSearch,
                  ),
                ),
                const SizedBox(width: 12),
                Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: Text(
                    'Results: $resultsCount',
                    style: const TextStyle(
                      fontFamily: 'JosefinSans',
                      fontSize: 25,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            AnimatedSize(
              duration: const Duration(milliseconds: 150),
              alignment: Alignment.topCenter,
              child: selectedGroup != null
                  ? _buildCharacters(selectedGroup)
                  : _buildAnimeTitles(
                      filteredGroups,
                      emptyMessage: groupsAsync.when(
                        loading: () => '',
                        error: (_, _) => AppMessages.couldNotLoadCharacters,
                        data: (_) => 'No anime found',
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCharacters(CompareAnimeGroup group) {
    return SizedBox(
      height: 90,
      child: ListView.separated(
        key: ValueKey(group.title),
        scrollDirection: Axis.horizontal,
        itemCount: group.characters.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final character = group.characters[index];

          return CharacterBlock(
            key: ValueKey(character.id),
            character: character,
            isSelected: character.id == widget.selectedCharacterId,
            onTap: () => widget.onCharacterSelected(character.id),
          );
        },
      ),
    );
  }

  Widget _buildAnimeTitles(
    List<CompareAnimeGroup> groups, {
    required String emptyMessage,
  }) {
    return SizedBox(
      height: 40,
      child: groups.isEmpty
          ? Center(
              child: Text(
                emptyMessage,
                style: const TextStyle(fontSize: 18, color: Colors.white),
              ),
            )
          : ListView.separated(
              // A new query starts from the first match.
              key: ValueKey(_searchController.text),
              scrollDirection: Axis.horizontal,
              itemCount: groups.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) => AnimeChip(
                group: groups[index],
                onTap: () => _selectAnime(groups[index]),
              ),
            ),
    );
  }
}
