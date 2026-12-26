import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../data/auth_api.dart';
import '../data/session_store.dart';
import '../domain/app_user.dart';

final sessionProvider = NotifierProvider<SessionController, SessionState>(SessionController.new);

class SessionState {
  const SessionState({this.session, this.notice});

  final Session? session;

  /// Why the person is back at the login ("Tu sesión terminó…").
  final String? notice;

  AppUser? get user => session?.user;
}

class SessionController extends Notifier<SessionState> {
  final _restored = Completer<void>();

  /// Completes once the saved session was read; the splash waits for it.
  Future<void> get restored => _restored.future;

  @override
  SessionState build() {
    unawaited(_restore());
    return const SessionState();
  }

  Future<void> _restore() async {
    final Session? saved;
    try {
      saved = await ref.read(sessionStoreProvider).read();
      if (!ref.mounted) return;
      if (saved != null) state = SessionState(session: saved);
    } finally {
      if (!_restored.isCompleted) _restored.complete();
    }
    if (saved != null) await _refresh(saved);
  }

  /// Asks the POS whether the saved session is still good. Without
  /// connection the person stays signed in.
  Future<void> _refresh(Session saved) async {
    try {
      final user = await ref.read(authApiProvider).me(saved.token);
      if (!_isCurrent(saved)) return;
      final updated = Session(token: saved.token, user: user);
      state = SessionState(session: updated);
      await ref.read(sessionStoreProvider).write(updated);
    } on ApiException catch (error) {
      if (error.kind != ApiErrorKind.unauthorized && error.kind != ApiErrorKind.rejected) return;
      await expire(saved.token, error.message);
    }
  }

  /// The POS no longer accepts [token]: back to the login, saying why.
  Future<void> expire(String token, String message) async {
    if (!ref.mounted || state.session?.token != token) return;
    state = SessionState(notice: message);
    await ref.read(sessionStoreProvider).clear();
  }

  // The answer may arrive after signing out or changing account.
  bool _isCurrent(Session session) => ref.mounted && state.session?.token == session.token;

  /// Throws [ApiException] when the POS doesn't let them in.
  Future<void> signIn(String username, String password) async {
    final session = await ref.read(authApiProvider).login(username.trim(), password);
    await ref.read(sessionStoreProvider).write(session);
    if (ref.mounted) state = SessionState(session: session);
  }

  Future<void> signOut() async {
    final session = state.session;
    await ref.read(sessionStoreProvider).clear();
    state = const SessionState();
    if (session == null) return;
    // Only for the POS's audit log: without connection it is left out.
    unawaited(ref.read(authApiProvider).logout(session.token).catchError((Object _) {}));
  }
}
