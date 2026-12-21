import hashlib
import hmac
import secrets


def generate_session_token() -> str:
    """Generate a high-entropy opaque bearer token scoped to one session."""
    return secrets.token_urlsafe(32)


def hash_token(token: str) -> str:
    """Store only the SHA-256 digest of a session token (never plaintext)."""
    return hashlib.sha256(token.encode("utf-8")).hexdigest()


def verify_token(provided_token: str, stored_hash: str) -> bool:
    """Constant-time verification against the stored SHA-256 token hash."""
    if not provided_token or not stored_hash:
        return False
    candidate_hash = hash_token(provided_token)
    return hmac.compare_digest(candidate_hash, stored_hash)
