import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/empty_state.dart';
import 'catalog_controller.dart';

/// In place of any screen that needs the catalog, before the first download.
class CatalogMissing extends ConsumerWidget {
  const CatalogMissing({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sync = ref.watch(catalogSyncProvider);
    final error = sync.error;
    if (error == null || sync.syncing) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Descargando tus productos…', style: TextStyle(fontSize: 15)),
          ],
        ),
      );
    }
    return EmptyState(
      icon: Icons.cloud_off_outlined,
      title: 'Falta la primera descarga',
      text: '${error.message}\nDespués podrás trabajar sin conexión.',
      action: FilledButton(
        onPressed: () => ref.read(catalogSyncProvider.notifier).sync(),
        child: const Text('Reintentar'),
      ),
    );
  }
}
