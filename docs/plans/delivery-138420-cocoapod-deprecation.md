# DELIVERY-138420 — PC + RPC CocoaPods deprecation (dispatch result)

## 1. Command summary

Finish DELIVERY-138420 for `appsflyer-apple-purchase-connector` and `appsflyer-apple-rpc` only: remove CocoaPods trunk publish from Publish Release workflows, fix PurchaseConnector-Dynamic tag/release automation, add fail-loud Slack to `#mobile_releases`, remove `COCOAPODS_TRUNK_TOKEN`, ensure `SLACK_WEBHOOK_URL`. Do not touch `appsflyer.sdk.ios`. No commit/push/PR without explicit ask.

Assumptions: branch name `dev/DELIVERY-138420/bm-cocoapod-deprecation` in both repos; PC keeps `test-main` test mode; RPC has no test mode; Dynamic release notes match 7.0.4 / 7.1.0.

## 2. Workstreams

| # | Workstream | Objective | Files owned (write) | Depends on | Real logic? | Verify |
|---|---|---|---|---|---|---|
| 1 | Purchase Connector | CocoaPods out; Dynamic commit-before-tag + auto Latest release; Slack fail-loud; secrets | `appsflyer-apple-purchase-connector/.github/workflows/publish-release.yml` | none | yes | no pod trunk; commit before tag; Dynamic `gh release create --latest`; Slack exits 1 |
| 2 | RPC | CocoaPods out of workflow + release notes; Slack fail-loud; secrets; optional WORKFLOWS.md | `appsflyer-apple-rpc/.github/workflows/publish-release.yml`, optionally `.github/WORKFLOWS.md` | none | yes | no pod trunk / CocoaPods notes section; Slack exits 1 |

## 3. Subagent reports

### Agent 1 — Purchase Connector ([PC publish-release](3323e27f-22ed-4cde-ad6b-2416bdbb5e6b))

- **Deliverable:** Branch `dev/DELIVERY-138420/bm-cocoapod-deprecation` with uncommitted `publish-release.yml`. CocoaPods steps removed. Dynamic flow commits Package.swift then tags, opens PR, creates Dynamic GitHub release (`--latest` prod / `--draft` test). Slack step fail-loud. Deleted `COCOAPODS_TRUNK_TOKEN`.
- **Evidence:** Parent re-verified: no cocoapods matches in YAML; commit at L172 before tag at L175; Dynamic `gh release create --latest` present; Slack exits on missing webhook / non-2xx; secret list shows `APPROVER_TOKEN`, `PC_DYNAMIC_TOKEN` only.
- **Risks:** `SLACK_WEBHOOK_URL` missing (job will fail until ops adds it). Dynamic tag lives on bump branch commit, not necessarily `main` after merge. Local branch was cut while `main` was behind `origin/main` (workflow file identical; rebase before PR).
- **Grade:** A — complete and verified against ticket scope for PC code + secret deletion.

### Agent 2 — RPC ([RPC publish-release](d8c6d74e-8b85-47c4-979f-f1950ba072ee))

- **Deliverable:** Same branch name, uncommitted `publish-release.yml` + `.github/WORKFLOWS.md`. CocoaPods publish/report/summary/release-notes section removed. Slack fail-loud with SPM + Carthage lines. Deleted `COCOAPODS_TRUNK_TOKEN`.
- **Evidence:** Parent re-verified: no cocoapods in workflow; release notes have SPM + Carthage only; Slack exits on missing webhook / non-2xx; secret list empty (token gone; webhook still missing).
- **Risks:** `SLACK_WEBHOOK_URL` missing. No test mode for dry-run. Prepare-release still bumps podspec (out of scope).
- **Grade:** A — complete for RPC workflow scope.

## 4. Consolidated result

### Done (working tree, not committed)

**Purchase Connector** (`dev/DELIVERY-138420/bm-cocoapod-deprecation`):

- Removed CocoaPods publish/report and summary lines
- Dynamic: commit Package.swift → tag → push → PR → `gh release create` as Latest (draft in test mode)
- Slack to `#mobile_releases` with version, release link, SPM static/Dynamic, Carthage; fails job if webhook missing or non-2xx
- `COCOAPODS_TRUNK_TOKEN` deleted from GitHub secrets

**RPC** (`dev/DELIVERY-138420/bm-cocoapod-deprecation`):

- Removed CocoaPods publish/report, summary, and release-notes CocoaPods section
- Slack fail-loud with version, release link, SPM, Carthage static/dynamic/strict
- `WORKFLOWS.md` aligned (publish claims + troubleshooting)
- `COCOAPODS_TRUNK_TOKEN` deleted

### Blocked / remaining ops (as of continuation audit)

- **`SLACK_WEBHOOK_URL` set** on both repos (Slack workflow trigger; 2026-12-10). Workflows now POST structured bot fields: `product`, `version`, `release_type`, `prefix`, `github_release_url`, `spm_static`, `spm_dynamic`, `spm_products`, `carthage_static`, `carthage_dynamic`, `carthage_strict`.
- User must approve commit / push / PR (explicitly deferred).
- Prefer PC validation via `test-main`; RPC has no test mode.
- Jira DoD evidence for live workflow runs still pending after merge.
- Follow-ups applied: PC Dynamic download hard-fail; Slack copy aligned to `#mobile_releases` style.
- Fixed YAML break: Slack message bodies must use indented `printf` (column-0 heredoc broke `actionlint` / Psych parse). Both branches are 3 commits behind `origin/main` — rebase before PR.

### Out of scope (unchanged)

- Customer CocoaPods docs, deleting podspecs, fixing Dynamic tags ≤7.0.3, iOS SDK repo

## 4.5. Plan document

- **File:** `appsflyer-apple-purchase-connector/docs/plans/delivery-138420-cocoapod-deprecation.md`

## 5. Suggested next steps

1. User creating new `#mobile_releases` incoming webhook → set as `SLACK_WEBHOOK_URL` on both repos (do not echo)
2. On approval: commit, push, open PRs from `dev/DELIVERY-138420/bm-cocoapod-deprecation` (rebase PC on `origin/main` first)
3. Run PC against `test-main`; schedule careful RPC validation (no test mode)
4. Comment DELIVERY-138420 with PR URLs + run evidence when available

### Ready commit messages (when approved)

PC:
```
ci: drop CocoaPods trunk publish and harden Dynamic/Slack release

Purchase Connector publish-release no longer pushes to CocoaPods trunk.
Dynamic tags after the Package.swift bump, auto-creates the Latest
Dynamic GitHub release, and fails the job if Slack notify fails.
```

RPC:
```
ci: drop CocoaPods trunk publish and add fail-loud Slack notify

RPC publish-release no longer pushes to CocoaPods trunk or documents
CocoaPods in release notes. Slack #mobile_releases notify fails the job
if the webhook is missing or rejects the post.
```
