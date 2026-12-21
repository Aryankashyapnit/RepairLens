/// Abstract repository for future FastAPI session/auth credentials.
abstract interface class SessionRepository {
  Future<bool> hasActiveSession();
  Future<void> clearSession();
}

class LocalOnlySessionRepository implements SessionRepository {
  const LocalOnlySessionRepository();

  @override
  Future<bool> hasActiveSession() async => false;

  @override
  Future<void> clearSession() async {}
}
