import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef MainPageState = ({
  int index,
  String? search,
  String? problem_category,
  String? ranking_category,
});

extension MainPageStateCopy on MainPageState {
  MainPageState copyWith({
    int? index,
    String? search,
    bool clearSearch = false,
    String? problem_category,
    bool clearProblemCategory = false,
    String? ranking_category,
    bool clearRankingCategory = false,
  }) {
    return (
      index: index ?? this.index,
      search: clearSearch ? null : (search ?? this.search),
      problem_category: clearProblemCategory
          ? null
          : (problem_category ?? this.problem_category),
      ranking_category: clearRankingCategory
          ? null
          : (ranking_category ?? this.ranking_category),
    );
  }
}

final kInitialMainPageState = (
  index: 0,
  search: null,
  problem_category: null,
  ranking_category: null,
);

final mainPageProvider = StateProvider<MainPageState>(
  (ref) => kInitialMainPageState,
);