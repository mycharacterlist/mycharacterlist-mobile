import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mycharacterlist/app/router/routes.dart';
import 'package:mycharacterlist/app/widgets/layout/bottom_sheet_padding.dart';
import 'package:mycharacterlist/core/theme/app_colors.dart';
import 'package:mycharacterlist/features/characters/character_providers.dart';
import 'package:mycharacterlist/features/characters/domain/entities/character.dart';
import 'package:mycharacterlist/features/compare/compare_providers.dart';

enum _CompareSheetAction {
  characters,
  anime,
}

enum _CharacterSheetAction {
  openPage,
  replace,
  remove,
}

class CompareController {
  const CompareController(this._ref);

  final Ref _ref;

  Future<void> showCompareOptionsSheet(BuildContext context) async {
    FocusManager.instance.primaryFocus?.unfocus();

    final action = await showModalBottomSheet<_CompareSheetAction>(
      context: context,
      useSafeArea: false,
      builder: (sheetContext) => BottomSheetPadding(
        bottomMargin: 8,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.people_outline, color: AppColors.formAccent),
              title: const Text('Compare characters'),
              subtitle: const Text('Compare two characters side by side'),
              onTap: () => Navigator.pop(sheetContext, _CompareSheetAction.characters),
            ),
            ListTile(
              leading: const Icon(Icons.groups_outlined, color: AppColors.formAccent),
              title: const Text('Teams'),
              subtitle: const Text('Compare characters by anime'),
              onTap: () => Navigator.pop(sheetContext, _CompareSheetAction.anime),
            ),
            ListTile(
              leading: const Icon(Icons.close),
              title: const Text('Cancel'),
              onTap: () => Navigator.pop(sheetContext),
            ),
          ],
        ),
      ),
    );

    if (!context.mounted || action == null) {
      return;
    }

    switch (action) {
      case _CompareSheetAction.characters:
        context.push(AppRoutes.compareCharacters);
      case _CompareSheetAction.anime:
        context.push(AppRoutes.compareAnime);
    }
  }

  Future<void> showCharacterOptionsSheet(
    BuildContext context, {
    required Character character,
    required VoidCallback onReplace,
    required VoidCallback onRemove,
  }) async {
    FocusManager.instance.primaryFocus?.unfocus();

    final action = await showModalBottomSheet<_CharacterSheetAction>(
      context: context,
      useSafeArea: false,
      builder: (sheetContext) => BottomSheetPadding(
        bottomMargin: 8,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.person_outline, color: AppColors.formAccent),
              title: const Text('Open character page'),
              subtitle: Text(character.name),
              onTap: () => Navigator.pop(sheetContext, _CharacterSheetAction.openPage),
            ),
            ListTile(
              leading: const Icon(Icons.swap_horiz, color: AppColors.formAccent),
              title: const Text('Replace character'),
              onTap: () => Navigator.pop(sheetContext, _CharacterSheetAction.replace),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: AppColors.destructive),
              title: const Text('Remove from comparison'),
              onTap: () => Navigator.pop(sheetContext, _CharacterSheetAction.remove),
            ),
            ListTile(
              leading: const Icon(Icons.close),
              title: const Text('Cancel'),
              onTap: () => Navigator.pop(sheetContext),
            ),
          ],
        ),
      ),
    );

    if (!context.mounted || action == null) {
      return;
    }

    switch (action) {
      case _CharacterSheetAction.openPage:
        await context.push(AppRoutes.characterById(character.id));
        _refreshCompareData();
      case _CharacterSheetAction.replace:
        onReplace();
      case _CharacterSheetAction.remove:
        onRemove();
    }
  }

  /// The character, its anime or the grade list may be edited from its page.
  void _refreshCompareData() {
    _ref.invalidate(compareCharactersProvider);
    _ref.invalidate(gradeDefinitionsProvider);
    _ref.invalidate(characterByIdProvider);
    _ref.invalidate(characterRankingDisplaysProvider);
  }
}

final compareControllerProvider = Provider<CompareController>(
  (ref) => CompareController(ref),
);
