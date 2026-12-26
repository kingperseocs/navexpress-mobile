import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../auth/presentation/session_controller.dart';
import '../data/catalog_repository.dart';
import '../domain/catalog.dart';

/// The catalog saved on the phone; null until the first download.
final catalogProvider = StreamProvider<Catalog?>(
  (ref) => ref
      .watch(catalogRepositoryProvider)
      .watch(userId: ref.watch(sessionProvider.select((s) => s.user?.id))),
);

final catalogSyncProvider = NotifierProvider<CatalogSyncController, CatalogSyncState>(
  CatalogSyncController.new,
);

class CatalogSyncState {
  const CatalogSyncState({this.syncing = false, this.error});

  final bool syncing;

  /// Why the last attempt failed; null after one that worked.
  final ApiException? error;
}

/// Brings the POS catalog to the phone.
class CatalogSyncController extends Notifier<CatalogSyncState> {
  Future<void>? _running;

  @override
  CatalogSyncState build() => const CatalogSyncState();

  /// Never throws: the result is in the state. Calls made while one is
  /// running share it.
  Future<void> sync() => _running ??= _sync().whenComplete(() => _running = null);

  /// Like [sync], but never satisfied by one that started earlier: for right
  /// after changing something in the POS.
  Future<void> syncAfterChange() async {
    await _running;
    await sync();
  }

  Future<void> _sync() async {
    final token = ref.read(sessionProvider).session?.token;
    if (token == null) return;
    state = CatalogSyncState(syncing: true, error: state.error);
    ApiException? failure;
    final repository = ref.read(catalogRepositoryProvider);
    try {
      final version = await repository.version();
      final counted = await repository.uncounted();
      if (!ref.mounted) return;
      final json = await apiCall(() async {
        final response = await ref
            .read(dioProvider)
            .get<Map<String, dynamic>>(
              '/stock',
              options: Options(
                headers: {'Authorization': 'Bearer $token', 'X-Catalog-Version': ?version},
                validateStatus: (status) => status == 200 || status == 304,
              ),
            );
        // 304: nothing changed since the copy already saved.
        return response.statusCode == 304 ? null : response.data!;
      });
      if (!ref.mounted) return;
      final now = DateTime.now();
      await (json == null
          ? repository.confirm(now, counted: counted)
          : repository.replace(json, now, counted: counted));
    } on ApiException catch (error) {
      failure = error;
    } catch (_) {
      // An answer this version can't read: the copy already saved stays.
      failure = const ApiException(ApiErrorKind.server, ApiException.serverMessage);
    }
    if (!ref.mounted) return;
    state = CatalogSyncState(error: failure);
    if (failure?.kind == ApiErrorKind.unauthorized) {
      await ref.read(sessionProvider.notifier).expire(token, failure!.message);
    }
  }
}
