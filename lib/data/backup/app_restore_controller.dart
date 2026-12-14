import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'backup_service.dart';

/// Mensagem exibida uma única vez após recarregar o app depois de uma restauração.
class PostRestoreNotice {
  const PostRestoreNotice({
    required this.trackCount,
    required this.playlistCount,
    required this.favoriteCount,
    required this.revertedToOnlineCount,
    required this.missingLocalCount,
  });

  final int trackCount;
  final int playlistCount;
  final int favoriteCount;
  final int revertedToOnlineCount;
  final int missingLocalCount;
}

/// Controlador fornecido pelo `PrumoAppHost` (em `main.dart`) para executar
/// uma restauração com reinício completo do banco, serviços e `ProviderScope`.
abstract interface class AppRestoreController {
  Future<void> restoreFromInspected(InspectedBackup inspected);
}

final appRestoreControllerProvider = Provider<AppRestoreController>((ref) {
  throw UnimplementedError('appRestoreControllerProvider deve ser sobrescrito');
});

/// Aviso pendente para ser mostrado logo após o recarregamento pós-restauração.
final postRestoreNoticeProvider = Provider<PostRestoreNotice?>((ref) => null);
