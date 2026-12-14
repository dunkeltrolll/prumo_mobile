import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/repositories/profile_repository.dart';
import '../../../domain/models/lastfm_settings.dart';
import '../../../domain/models/profile_models.dart';
import '../../now_playing/providers/player_providers.dart';
import '../../settings/providers/settings_providers.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(ref.watch(appDatabaseProvider)),
);

/// Gatilho reativo leve que revalida os dados do Perfil quando há novo play ou curtida.
final profileEventsVersionProvider = StreamProvider<int>((ref) {
  return ref.watch(profileRepositoryProvider).watchPlayEventsVersion();
});

final profileSummaryProvider = FutureProvider<ProfileSummary>((ref) {
  ref.watch(profileEventsVersionProvider);
  return ref.watch(profileRepositoryProvider).getSummary();
});

final profileLast12MonthsProvider = FutureProvider<List<MonthlyPlays>>((ref) {
  ref.watch(profileEventsVersionProvider);
  return ref.watch(profileRepositoryProvider).getLast12Months();
});

final profilePeriodFavoritesProvider =
    FutureProvider.family<PeriodFavorites, ProfilePeriod>((ref, period) {
  ref.watch(profileEventsVersionProvider);
  final useImported = ref.watch(
    lastfmSettingsProvider
        .select((s) => s.countSource == PlayCountSource.imported),
  );
  return ref
      .watch(profileRepositoryProvider)
      .getPeriodFavorites(period, useImported: useImported);
});
