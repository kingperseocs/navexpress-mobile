import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_footer.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/user_avatar.dart';
import '../../auth/presentation/session_controller.dart';
import '../../outbox/presentation/outbox_controller.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final session = ref.read(sessionProvider.notifier);
    final unsent = ref.read(outboxCountProvider);
    final confirmed = await confirmDialog(
      context,
      title: '¿Cerrar sesión?',
      text: switch (unsent) {
        0 => 'Tendrás que escribir tu usuario y contraseña para volver a entrar.',
        _ =>
          'Tienes ${unsent == 1 ? '1 registro que' : '$unsent registros que'} el POS aún no '
              'recibe. No se pierde nada: se queda en este celular y se envía cuando vuelvas a '
              'entrar con tu cuenta.',
      },
      action: 'Cerrar sesión',
    );
    if (confirmed) await session.signOut();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(sessionProvider).user;
    ref.watch(outboxCountProvider);
    // Signed out: the router is already leaving this screen.
    if (user == null) return const Scaffold();

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text(
          'Mi perfil',
          style: TextStyle(fontFamily: headingFont, fontSize: 20, fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 32, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(child: UserAvatar(size: 92)),
                      const SizedBox(height: 14),
                      Text(
                        user.name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: headingFont,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 28),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          children: [
                            _InfoRow(Icons.person_outline, 'Usuario', user.username),
                            const Divider(height: 1, indent: 56, color: AppColors.border),
                            _InfoRow(Icons.badge_outlined, 'Rol', user.role.label),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Para cambiar tu nombre o contraseña, habla con el administrador.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: AppColors.mutedForeground),
                      ),
                      const Spacer(),
                      const SizedBox(height: 32),
                      OutlinedButton.icon(
                        onPressed: () => _confirmSignOut(context, ref),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                          foregroundColor: AppColors.danger,
                          side: const BorderSide(color: AppColors.danger),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        icon: const Icon(Icons.logout),
                        label: const Text('Cerrar sesión'),
                      ),
                      const AppFooter(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, color: AppColors.navy),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 13, color: AppColors.mutedForeground)),
                Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
