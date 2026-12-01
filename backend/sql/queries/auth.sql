-- name: GetAuthIdentityByProvider :one
SELECT id, user_id, provider, provider_subject, password_hash, created_at, updated_at
FROM auth_identities
WHERE provider = sqlc.arg(provider)
  AND provider_subject = sqlc.arg(provider_subject);

-- name: GetAuthIdentityByUserAndProvider :one
SELECT id, user_id, provider, provider_subject, password_hash, created_at, updated_at
FROM auth_identities
WHERE user_id = sqlc.arg(user_id)
  AND provider = sqlc.arg(provider);

-- name: InsertAuthIdentity :one
INSERT INTO auth_identities (
    id, user_id, provider, provider_subject, password_hash, created_at, updated_at
) VALUES (
    sqlc.arg(id),
    sqlc.arg(user_id),
    sqlc.arg(provider),
    sqlc.arg(provider_subject),
    sqlc.arg(password_hash),
    sqlc.arg(now_ts),
    sqlc.arg(now_ts)
)
RETURNING id, user_id, provider, provider_subject, password_hash, created_at, updated_at;

-- name: UpdatePasswordHashByUser :execrows
UPDATE auth_identities
SET password_hash = sqlc.arg(password_hash),
    updated_at = sqlc.arg(now_ts)
WHERE user_id = sqlc.arg(user_id)
  AND provider = 'password';

-- name: InsertRefreshToken :one
INSERT INTO refresh_tokens (
    id, user_id, family_id, token_hash, expires_at, revoked_at, replaced_by_id, user_agent, ip_address, created_at
) VALUES (
    sqlc.arg(id),
    sqlc.arg(user_id),
    sqlc.arg(family_id),
    sqlc.arg(token_hash),
    sqlc.arg(expires_at),
    NULL,
    NULL,
    sqlc.arg(user_agent),
    sqlc.arg(ip_address),
    sqlc.arg(now_ts)
)
RETURNING id, user_id, family_id, token_hash, expires_at, revoked_at, replaced_by_id, user_agent, ip_address, created_at;

-- name: GetActiveRefreshTokenByHash :one
SELECT id, user_id, family_id, token_hash, expires_at, revoked_at, replaced_by_id, created_at
FROM refresh_tokens
WHERE token_hash = sqlc.arg(token_hash)
  AND revoked_at IS NULL;

-- name: GetRefreshTokenByHash :one
SELECT id, user_id, family_id, token_hash, expires_at, revoked_at, replaced_by_id, user_agent, ip_address, created_at
FROM refresh_tokens
WHERE token_hash = sqlc.arg(token_hash);

-- name: MarkRefreshTokenRotated :execrows
UPDATE refresh_tokens
SET revoked_at = sqlc.arg(revoked_at),
    replaced_by_id = sqlc.arg(replaced_by_id)
WHERE id = sqlc.arg(id)
  AND revoked_at IS NULL
  AND replaced_by_id IS NULL;

-- name: RevokeRefreshTokenFamily :exec
UPDATE refresh_tokens
SET revoked_at = COALESCE(revoked_at, sqlc.arg(revoked_at))
WHERE family_id = sqlc.arg(family_id)
  AND revoked_at IS NULL;

-- name: RevokeAllUserRefreshTokens :exec
UPDATE refresh_tokens
SET revoked_at = COALESCE(revoked_at, sqlc.arg(revoked_at))
WHERE user_id = sqlc.arg(user_id)
  AND revoked_at IS NULL;

-- name: InvalidateUserPasswordResetTokens :exec
UPDATE password_reset_tokens
SET consumed_at = sqlc.arg(consumed_at)
WHERE user_id = sqlc.arg(user_id)
  AND consumed_at IS NULL;

-- name: InsertPasswordResetToken :one
INSERT INTO password_reset_tokens (
    id, user_id, token_hash, expires_at, consumed_at, created_at
) VALUES (
    sqlc.arg(id),
    sqlc.arg(user_id),
    sqlc.arg(token_hash),
    sqlc.arg(expires_at),
    NULL,
    sqlc.arg(now_ts)
)
RETURNING id, user_id, token_hash, expires_at, consumed_at, created_at;

-- name: GetPasswordResetTokenByHash :one
SELECT id, user_id, token_hash, expires_at, consumed_at, created_at
FROM password_reset_tokens
WHERE token_hash = sqlc.arg(token_hash);

-- name: ConsumePasswordResetToken :execrows
UPDATE password_reset_tokens
SET consumed_at = sqlc.arg(consumed_at)
WHERE id = sqlc.arg(id)
  AND consumed_at IS NULL
  AND expires_at > sqlc.arg(consumed_at);
