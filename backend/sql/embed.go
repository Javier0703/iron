package sqlassets

import "embed"

// MigrationsFS embeds sequential goose SQL migrations for zero-dependency execution.
//
//go:embed migrations/*.sql
var MigrationsFS embed.FS
