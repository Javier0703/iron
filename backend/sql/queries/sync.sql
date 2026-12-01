-- name: GetSyncOperationReceipt :one
SELECT operation_id, user_id, entity_type, entity_id, op_type, status, server_version, processed_at
FROM sync_idempotency_log
WHERE operation_id = sqlc.arg(operation_id)
  AND user_id = sqlc.arg(user_id);

-- name: GetSyncOperationReceiptByID :one
SELECT operation_id, user_id, entity_type, entity_id, op_type, status, server_version, processed_at
FROM sync_idempotency_log
WHERE operation_id = sqlc.arg(operation_id);

-- name: InsertSyncOperationReceipt :exec
INSERT INTO sync_idempotency_log (
    operation_id, user_id, entity_type, entity_id, op_type, status, server_version, processed_at
) VALUES (
    sqlc.arg(operation_id),
    sqlc.arg(user_id),
    sqlc.arg(entity_type),
    sqlc.arg(entity_id),
    sqlc.arg(op_type),
    sqlc.arg(status),
    sqlc.arg(server_version),
    sqlc.arg(processed_at)
)
ON CONFLICT (operation_id) DO NOTHING;
