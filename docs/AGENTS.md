# docs

**Parent context:** `../AGENTS.md`
**Generated:** 2026-12-29 · **Updated:** 2026-12-29

## Purpose
Project documentation, written in Korean. `../CLAUDE.md` holds the working rules; these files hold the design, decisions, history and data notes. `README.md` is the index and links the Notion hub, which is the source of the feature specification.

## Key Files
| File | Description |
|------|-------------|
| `README.md` | Index of the documents |
| `architecture.md` | Stack and architecture summary; Notion is authoritative if they differ |
| `roadmap.md` | Feature IDs by stage with status marks (waiting, UI only, in progress, done) |
| `progress.md` | Work log, newest entry on top: date, feature ID, what was done, what remains |
| `decisions.md` | Numbered design decisions (`D-NNN`), new ones appended at the bottom |
| `design.md` | Design tokens, principles and the component table |
| `redesign.md` | UI redesign plan and gap analysis (#188) |
| `design-audit.md` | Screen-by-screen comparison of the design canvas boards with the app |
| `ui-only.md` | UI that exists without behaviour, or behaves differently from the design |
| `translation.md` | Translation pipeline (capture, OCR, translate), caching and improvement plan |
| `starter-wordbook.md` | Built-in wordbook data: sources, licences, file shapes, regeneration |
| `git.md` | Branch, commit, PR, merge and version tag rules |
| `contact-apps-script.md` | Manual setup of the Apps Script endpoint behind the in-app contact form (FL-06) |

## Subdirectories
| Directory | Purpose |
|-----------|---------|
| `contact-apps-script/` | `Code.gs`, the Google Apps Script web app that receives an inquiry and mails it to the address in the `RECIPIENT` script property |

## For AI Agents

### Working In This Directory
- Write in Korean, matching the existing documents, and cite feature IDs (FL-/NA-/SV-/AD-) or issue numbers.
- After finishing work add an entry at the top of `progress.md`; add design decisions to the bottom of `decisions.md` with the next number. `CLAUDE.md` requires a Notion database row with the same number for each decision.
- When a UI-only item gets real behaviour, remove it from `ui-only.md`. When adding a `core/ui` component, add it to the component table in `design.md`.
- Several documents are dated snapshots (`design-audit.md`, `redesign.md`, `ui-only.md`, parts of `starter-wordbook.md`). Check the code before relying on their status statements.
- The repository may be public: never write the contact endpoint URL, keys or other secrets here. The endpoint belongs in the git-ignored `android/contact.properties`.

### Testing Requirements
- Documentation only; there is no doc build or link check.
- The limits in `contact-apps-script/Code.gs` are mirrored in the table in `contact-apps-script.md`; change both. A script change takes effect only after it is redeployed as a new version of the existing deployment (steps in the document).

### Common Patterns
- Status and comparison information is kept in Markdown tables.
- Cross-references use relative links.

## Dependencies

### Internal
- `../CLAUDE.md` (rules that point into these files)
- `../.github/pull_request_template.md` (checklist refers to `design.md`, `progress.md`, `decisions.md`)
- `../tools/starter_wordbook/` and `../dist/` (described by `starter-wordbook.md`)

### External
- Notion (specification and work/decision databases), Google Apps Script (`Code.gs`)

## Manual Notes

Notes under this heading are written by humans and preserved on regeneration.
