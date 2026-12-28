/// Sources whose characters are combined into one random pool.
class RandomizerSelection {
  const RandomizerSelection({
    this.includesLibrary = false,
    this.includesPodium = false,
    this.listIds = const {},
  });

  final bool includesLibrary;
  final bool includesPodium;
  final Set<String> listIds;

  int get count =>
      listIds.length + (includesLibrary ? 1 : 0) + (includesPodium ? 1 : 0);

  bool get isEmpty => count == 0;

  RandomizerSelection toggleLibrary() => RandomizerSelection(
    includesLibrary: !includesLibrary,
    includesPodium: includesPodium,
    listIds: listIds,
  );

  RandomizerSelection togglePodium() => RandomizerSelection(
    includesLibrary: includesLibrary,
    includesPodium: !includesPodium,
    listIds: listIds,
  );

  RandomizerSelection toggleList(String listId) => RandomizerSelection(
    includesLibrary: includesLibrary,
    includesPodium: includesPodium,
    listIds: listIds.contains(listId)
        ? ({...listIds}..remove(listId))
        : {...listIds, listId},
  );
}
