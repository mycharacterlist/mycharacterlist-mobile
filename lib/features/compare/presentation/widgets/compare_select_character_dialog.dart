import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mycharacterlist/app/widgets/feedback/app_loading_indicator.dart';
import 'package:mycharacterlist/app/widgets/feedback/app_message_view.dart';
import 'package:mycharacterlist/core/errors/app_messages.dart';
import 'package:mycharacterlist/core/text/text_editing_utils.dart';
import 'package:mycharacterlist/features/characters/domain/entities/character.dart';
import 'package:mycharacterlist/features/characters/presentation/widgets/character_image.dart';
import 'package:mycharacterlist/features/compare/compare_providers.dart';

/// Pops with the id of the tapped character.
class CompareSelectCharacterDialog extends ConsumerStatefulWidget {
  const CompareSelectCharacterDialog({
    super.key,
    this.excludedCharacterIds = const {},
  });

  final Set<String> excludedCharacterIds;

  @override
  ConsumerState<CompareSelectCharacterDialog> createState() =>
      _CompareSelectCharacterDialogState();
}

class _CompareSelectCharacterDialogState
    extends ConsumerState<CompareSelectCharacterDialog> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Character> _filterCharacters(List<Character> characters) {
    final query = _searchController.text;
    final isQueryEmpty = normalizeSearchText(query).isEmpty;

    return characters.where((character) {
      if (widget.excludedCharacterIds.contains(character.id)) {
        return false;
      }

      return isQueryEmpty ||
          matchesSearchQuery(query, character.name) ||
          matchesSearchQuery(query, character.sourceTitle);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final charactersAsync = ref.watch(compareCharactersProvider);

    return AlertDialog(
      title: const Text('Select character'),
      content: SizedBox(
        width: 350,
        height: 400,
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'Character or anime name',
                suffixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: charactersAsync.when(
                loading: () => const AppLoadingIndicator(),
                error: (_, _) => const AppMessageView(
                  message: AppMessages.couldNotLoadCharacters,
                ),
                data: (characters) => _buildList(_filterCharacters(characters)),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
      ],
    );
  }

  Widget _buildList(List<Character> characters) {
    if (characters.isEmpty) {
      return const AppMessageView(message: 'No characters found');
    }

    return ListView.builder(
      itemCount: characters.length,
      itemBuilder: (context, index) {
        final character = characters[index];

        return ListTile(
          key: ValueKey(character.id),
          contentPadding: const EdgeInsets.symmetric(horizontal: 4),
          leading: CharacterImage(
            imagePath: character.mainImagePath,
            characterFolder: character.id,
            width: 42,
            height: 56,
            placeholderIconSize: 32,
          ),
          title: Text(character.name),
          subtitle: Text(character.sourceTitle),
          onTap: () => Navigator.pop(context, character.id),
        );
      },
    );
  }
}
