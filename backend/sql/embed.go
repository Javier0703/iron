package sqlassets

import "embed"

// MigrationsFS embeds sequential goose SQL migrations for zero-dependency execution.
//
//go:embed migrations/*.sql
var MigrationsFS embed.FS

// SeedsFS embeds reproducible static SQL seeds (e.g. wger exercise catalog) for local and CI environments.
//
//go:embed seeds/*.sql
var SeedsFS embed.FS
