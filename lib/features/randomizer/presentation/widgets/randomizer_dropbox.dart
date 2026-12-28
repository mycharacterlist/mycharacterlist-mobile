import 'package:flutter/material.dart';

import 'package:mycharacterlist/features/randomizer/domain/entities/randomizer_selection.dart';
import 'package:mycharacterlist/features/ranking_lists/domain/entities/ranking_list.dart';

class RandomizerDropBox extends StatefulWidget {
  const RandomizerDropBox({
    super.key,
    required this.lists,
    required this.selection,
    required this.onChanged,
  });

  final List<RankingList> lists;
  final RandomizerSelection selection;
  final ValueChanged<RandomizerSelection> onChanged;

  @override
  State<RandomizerDropBox> createState() => _RandomizerDropBoxState();
}

class _RandomizerDropBoxState extends State<RandomizerDropBox> {
  static const _libraryTitle = 'Library';
  static const _podiumTitle = 'Podium';

  bool _isExpanded = false;

  String get _title {
    final selection = widget.selection;

    if (selection.isEmpty) {
      return 'Select lists';
    }
    if (selection.count > 1) {
      return 'Selected: ${selection.count}';
    }
    if (selection.includesLibrary) {
      return _libraryTitle;
    }
    if (selection.includesPodium) {
      return _podiumTitle;
    }

    return widget.lists
            .where((list) => selection.listIds.contains(list.id))
            .firstOrNull
            ?.name ??
        'Selected: 1';
  }

  @override
  Widget build(BuildContext context) {
    final selection = widget.selection;

    return TapRegion(
      onTapOutside: (_) {
        if (_isExpanded) {
          setState(() => _isExpanded = false);
        }
      },
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFFD6D6D6),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: const Color(0xFF171717),
            width: 2,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: () {
                setState(() {
                  _isExpanded = !_isExpanded;
                });
              },
              child: Container(
                height: 55,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFD6D6D6),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFF171717),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'JosefinSans',
                          fontSize: 30,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    Icon(
                      _isExpanded
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      size: 48,
                      color: Colors.black,
                    ),
                  ],
                ),
              ),
            ),

            if (_isExpanded)
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * 0.45,
                ),
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(horizontal: 7),
                  children: [
                    _DropBoxOption(
                      title: _libraryTitle,
                      isSelected: selection.includesLibrary,
                      onTap: () => widget.onChanged(selection.toggleLibrary()),
                    ),
                    _DropBoxOption(
                      title: _podiumTitle,
                      isSelected: selection.includesPodium,
                      isLast: widget.lists.isEmpty,
                      onTap: () => widget.onChanged(selection.togglePodium()),
                    ),
                    for (final (index, list) in widget.lists.indexed)
                      _DropBoxOption(
                        title: list.name,
                        isSelected: selection.listIds.contains(list.id),
                        isItalic: true,
                        isLast: index == widget.lists.length - 1,
                        onTap: () =>
                            widget.onChanged(selection.toggleList(list.id)),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DropBoxOption extends StatelessWidget {
  const _DropBoxOption({
    required this.title,
    required this.isSelected,
    required this.onTap,
    this.isItalic = false,
    this.isLast = false,
  });

  final String title;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isItalic;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          border: isLast
              ? null
              : const Border(
                  bottom: BorderSide(color: Color(0xFF777777)),
                ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'JosefinSlab',
                  fontSize: 31,
                  fontStyle: isItalic ? FontStyle.italic : FontStyle.normal,
                  color: Colors.black,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                border: Border.all(
                  color: Colors.black,
                  width: 2,
                ),
                color: const Color(0xFFD6D6D6),
              ),
              child: isSelected
                  ? const Icon(
                      Icons.check,
                      size: 24,
                      color: Colors.black,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
