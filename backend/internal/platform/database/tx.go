package database

import (
	"context"
	"errors"
	"fmt"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
)

type txContextKey struct{}

// WithTx attaches a pgx.Tx to ctx for transaction-scoped repository operations.
func WithTx(ctx context.Context, tx pgx.Tx) context.Context {
	return context.WithValue(ctx, txContextKey{}, tx)
}

// TxFromContext retrieves an active pgx.Tx from ctx if present.
func TxFromContext(ctx context.Context) (pgx.Tx, bool) {
	if ctx == nil {
		return nil, false
	}
	tx, ok := ctx.Value(txContextKey{}).(pgx.Tx)
	return tx, ok && tx != nil
}

// RunInTx executes fn inside a PostgreSQL transaction or nested savepoint when a transaction is already active in ctx.
func RunInTx(ctx context.Context, pool *pgxpool.Pool, fn func(ctx context.Context) error) (runErr error) {
	if parentTx, ok := TxFromContext(ctx); ok {
		sp, err := parentTx.Begin(ctx)
		if err != nil {
			return fmt.Errorf("database.RunInTx begin savepoint: %w", err)
		}
		defer func() {
			if rec := recover(); rec != nil {
				if rbErr := sp.Rollback(ctx); rbErr != nil && !errors.Is(rbErr, pgx.ErrTxClosed) {
					runErr = errors.Join(runErr, fmt.Errorf("database.RunInTx savepoint rollback on panic: %w", rbErr))
				}
				panic(rec)
			}
		}()
		if err := fn(WithTx(ctx, sp)); err != nil {
			if rbErr := sp.Rollback(ctx); rbErr != nil && !errors.Is(rbErr, pgx.ErrTxClosed) {
				return errors.Join(err, fmt.Errorf("database.RunInTx savepoint rollback: %w", rbErr))
			}
			return err
		}
		if err := sp.Commit(ctx); err != nil {
			return fmt.Errorf("database.RunInTx savepoint commit: %w", err)
		}
		return nil
	}

	if pool == nil {
		return errors.New("database.RunInTx: pool is nil")
	}

	tx, err := pool.BeginTx(ctx, pgx.TxOptions{})
	if err != nil {
		return fmt.Errorf("database.RunInTx begin: %w", err)
	}
	defer func() {
		if rec := recover(); rec != nil {
			if rbErr := tx.Rollback(ctx); rbErr != nil && !errors.Is(rbErr, pgx.ErrTxClosed) {
				runErr = errors.Join(runErr, fmt.Errorf("database.RunInTx rollback on panic: %w", rbErr))
			}
			panic(rec)
		}
	}()

	if err := fn(WithTx(ctx, tx)); err != nil {
		if rbErr := tx.Rollback(ctx); rbErr != nil && !errors.Is(rbErr, pgx.ErrTxClosed) {
			return errors.Join(err, fmt.Errorf("database.RunInTx rollback: %w", rbErr))
		}
		return err
	}

	if err := tx.Commit(ctx); err != nil {
		return fmt.Errorf("database.RunInTx commit: %w", err)
	}
	return nil
}
