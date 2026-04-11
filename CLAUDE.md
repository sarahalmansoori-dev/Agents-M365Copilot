# CLAUDE.md

## Project Overview

This is the **Microsoft 365 Copilot APIs Client Libraries** monorepo. It provides SDK libraries in three languages (C#, Python, TypeScript) for interacting with the Microsoft 365 Copilot APIs. Each language has three packages:

- **Service library** (stable) - Models and request builders for typed Copilot API access
- **Core library** - Retry handling, authentication, compression, middleware
- **Beta library** - Preview/pre-release API surface

## Repository Structure

```
/
├── dotnet/                        # C# (.NET) implementation
│   └── src/
│       ├── Microsoft.Agents.M365Copilot/         # Stable (v1.4.0)
│       ├── Microsoft.Agents.M365Copilot.Beta/    # Beta (v1.0.0-preview.14)
│       ├── Microsoft.Agents.M365Copilot.Core/    # Core (v1.1.0)
│       └── Microsoft.Agents.M365Copilot.Sample/  # Sample project
├── python/                        # Python implementation
│   └── packages/
│       ├── microsoft_agents_m365copilot/         # Stable (v1.4.0)
│       ├── microsoft_agents_m365copilot_beta/    # Beta (v1.0.0-preview.14)
│       └── microsoft_agents_m365copilot_core/    # Core (v1.1.0)
├── typescript/                    # TypeScript/Node.js implementation
│   └── packages/
│       ├── agents-m365copilot/                   # Stable (v1.4.0)
│       ├── agents-m365copilot-beta/              # Beta (v1.0.0-preview.14)
│       └── agents-m365copilot-core/              # Core (v1.1.0)
├── .github/workflows/             # GitHub Actions CI
├── .azure-pipelines/              # Azure Pipelines CD
├── release-please-config.json     # Release automation config
└── .release-please-manifest.json  # Current package versions
```

## Build & Test Commands

### TypeScript

All commands run from the `typescript/` directory:

```bash
npm ci                    # Install dependencies
npm run build             # Full build (prettier check + clean + compile all packages)
npm run test              # Run all tests via Lerna
npm run test:coverage     # Run tests with coverage
npm run lint              # ESLint (quiet mode)
npm run lint:eslint:fix   # Auto-fix lint issues
npm run prettier:check    # Check formatting
npm run prettier:write    # Auto-fix formatting
```

- Monorepo managed by **Lerna** with npm workspaces
- Test framework: **Vitest**
- Node versions tested: 18.x, 20.x, 22.x

### Python

All commands run from the respective package directory (e.g., `python/packages/microsoft_agents_m365copilot_core/`):

```bash
poetry install            # Install dependencies
poetry build              # Build package
poetry run isort .        # Check/fix import ordering
poetry run pytest .       # Run tests
```

- Package management: **Poetry** (pyproject.toml)
- Test framework: **pytest**
- Linting: **pylint** (`.pylintrc` in package directories)
- Python versions tested: 3.9, 3.10, 3.11, 3.12, 3.13

### .NET (C#)

All commands run from the `dotnet/` directory:

```bash
dotnet restore Microsoft.Agents.M365Copilot.sln
dotnet build Microsoft.Agents.M365Copilot.sln --no-restore -c Debug
dotnet test Microsoft.Agents.M365Copilot.sln --no-build --verbosity normal -c Debug
```

- Framework: **.NET 10.x**
- Test framework: **xUnit**
- Centralized package versions via `Directory.Packages.props`

## Code Style & Conventions

### TypeScript

- **Tabs** (not spaces), tab width 4
- **No single quotes** — use double quotes
- **Trailing commas** everywhere (`"all"`)
- **Bracket spacing** enabled
- **Arrow parens** always
- **Print width** 5000 (effectively no line wrapping)
- ESLint config extends `@microsoft/eslint-config-msgraph`
- Husky for git hooks

### Python

- Import ordering enforced via **isort**
- Linting via **pylint** with project-specific `.pylintrc`
- Poetry for dependency management and build

### .NET

- Standard C# conventions
- MSBuild with shared `Directory.Build.props`

## CI/CD

### GitHub Actions (CI - on PR/push to main)

| Workflow | Trigger |
|----------|---------|
| `build-and-test.yml` | Changes to `dotnet/`, `typescript/` (excludes .md files) |
| `build-and-test-python-core.yml` | Changes to Python core package |
| `build-and-test-python-v1.yml` | Changes to Python stable package |
| `build-and-test-python-beta.yml` | Changes to Python beta package |
| `release-please-gha.yml` | Automated release management |

All CI runs include **CodeQL** security analysis.

### Azure Pipelines (CD)

Handles deployment and code signing via ESRP (Enterprise Source code Signing Provider).

## Release Management

- Automated via **release-please** with `prerelease` versioning mode
- Tags include component name and `v` prefix (e.g., `v@microsoft/agents-m365copilot-core-v1.1.0`)
- CHANGELOGs maintained per-package
- Publishing targets: npm (@microsoft/), PyPI (microsoft-agents-m365copilot-*), NuGet (Microsoft.Agents.M365Copilot.*)

## Git Conventions

- **Merge-based workflow** with squashed commits
- Commit message format: conventional commits (e.g., `build(deps):`, `feat:`, `fix:`)
- CLA bot enforces Contributor License Agreement on PRs
- Branch protection on `main`
- Dependabot manages dependency updates

## Key Architecture Notes

- All three languages follow the same package structure (stable/core/beta)
- Core packages provide: HTTP client, middleware pipeline, authentication, retry logic
- Stable/beta packages are generated from OpenAPI specs and provide typed models + request builders
- The beta package tracks preview API versions; stable tracks GA APIs
- Versions are kept in sync across languages (all currently at 1.4.0/1.1.0/1.0.0-preview.14)

## Important Files

- `/release-please-config.json` — Defines all packages and their release configuration
- `/.release-please-manifest.json` — Current versions for all packages
- `/typescript/prettier.config.cjs` — TypeScript formatting rules
- `/typescript/package.json` — Root workspace scripts
- `/.github/workflows/build-and-test.yml` — Main CI workflow
