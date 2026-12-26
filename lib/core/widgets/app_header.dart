import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../app/theme.dart';
import '../../features/auth/presentation/session_controller.dart';
import 'user_avatar.dart';

/// Top bar of the main screens: who we are and who is signed in. Actions
/// live in the bottom bar, within the thumb's reach; the person's name opens
/// their profile.
class AppHeader extends ConsumerWidget implements PreferredSizeWidget {
  const AppHeader({super.key});

  static const _height = 64.0;

  @override
  Size get preferredSize => const Size.fromHeight(_height);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(sessionProvider.select((s) => s.user?.name)) ?? '';

    return AppBar(
      toolbarHeight: _height,
      backgroundColor: AppColors.navy,
      foregroundColor: Colors.white,
      automaticallyImplyLeading: false,
      titleSpacing: 0,
      title: Row(
        children: [
          const SizedBox(width: 16),
          Image.asset('assets/images/logo.png', width: 122, semanticLabel: 'NaveXpress'),
          const SizedBox(width: 8),
          Expanded(
            child: Semantics(
              button: true,
              label: 'Ver mi perfil, $name',
              excludeSemantics: true,
              onTap: () => context.push(AppRoutes.profile),
              child: InkWell(
                key: const Key('open-profile'),
                onTap: () => context.push(AppRoutes.profile),
                child: SizedBox(
                  height: _height,
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          textAlign: TextAlign.end,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
                          style: const TextStyle(
                            fontSize: 14,
                            height: 1.2,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const UserAvatar(),
                      const SizedBox(width: 16),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
