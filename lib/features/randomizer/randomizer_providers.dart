import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mycharacterlist/features/randomizer/data/repositories/randomizer_repository_providers.dart';
import 'package:mycharacterlist/features/randomizer/presentation/viewmodels/randomizer_view_model.dart';
import 'package:mycharacterlist/features/ranking_lists/domain/entities/ranking_list.dart';

final randomizerListsProvider = FutureProvider.autoDispose<List<RankingList>>((
  ref,
) {
  return ref.watch(randomizerRepositoryProvider).getLists();
});

final randomizerViewModelProvider =
    StateNotifierProvider.autoDispose<RandomizerViewModel, RandomizerState>(
      (ref) => RandomizerViewModel(
        repository: ref.watch(randomizerRepositoryProvider),
      ),
    );
