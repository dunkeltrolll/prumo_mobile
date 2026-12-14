import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/online/online_source.dart';

/// Índices das abas da navegação inferior.
abstract final class AppTab {
  static const nowPlaying = 0;
  static const library = 1;
  static const explore = 2;
  static const lyrics = 3;
  static const profile = 4;
}

/// Aba selecionada.
class CurrentTabNotifier extends Notifier<int> {
  @override
  int build() => AppTab.nowPlaying;

  void select(int index) => state = index;
}

final currentTabProvider =
    NotifierProvider<CurrentTabNotifier, int>(CurrentTabNotifier.new);

/// Filtro selecionado na aba Explorar (mantido ao trocar de aba e voltar).
class ExploreFilterNotifier extends Notifier<OnlineSearchFilter> {
  @override
  OnlineSearchFilter build() => OnlineSearchFilter.all;

  void select(OnlineSearchFilter filter) => state = filter;
}

final exploreFilterProvider =
    NotifierProvider<ExploreFilterNotifier, OnlineSearchFilter>(
  ExploreFilterNotifier.new,
);
