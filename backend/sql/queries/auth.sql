-- name: GetAuthIdentityByProvider :one
SELECT id, user_id, provider, provider_subject, password_hash, created_at, updated_at
FROM auth_identities
WHERE provider = sqlc.arg(provider)
  AND provider_subject = sqlc.arg(provider_subject);

-- name: GetActiveRefreshTokenByHash :one
SELECT id, user_id, family_id, token_hash, expires_at, revoked_at, replaced_by_id, created_at
FROM refresh_tokens
WHERE token_hash = sqlc.arg(token_hash)
  AND revoked_at IS NULL;
