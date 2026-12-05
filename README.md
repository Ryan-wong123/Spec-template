# Universal AI Development Workflow — AGENTS.md + GitHub Spec Kit

A reusable, specification-driven workflow for Codex, Claude Code and other compatible coding agents. Use it for websites, games, mobile apps, APIs, CLI tools, machine learning and other software projects.

## 1. Quick start

1. Install Spec Kit and initialize it in your project repository.
2. Copy the template files into the repository root, including `.agent/`, `AGENTS.md` and `CLAUDE.md`. Merge existing instructions, settings and ignore rules rather than overwriting them.
3. Add your project requirements and reference materials.
4. Generate and review the constitution, specification, plan and task checklist using Spec Kit.
5. Run the autonomous implementation prompt in Section 7.
6. Review the changes and verification evidence, then publish through an authorized Git workflow.

## 2. Prerequisites and installation

Install [Python 3.11 or newer](https://www.python.org/downloads/), [uv](https://docs.astral.sh/uv/getting-started/installation/), Git and your chosen coding agent if working locally. For cloud-only use, prepare the repository locally or in an authorized setup environment first.

Install the official Spec Kit CLI in a terminal (not in agent chat):

```sh
uv tool install specify-cli
specify version
specify check
```

For reproducible installations, use a specific release from [Spec Kit releases](https://github.com/github/spec-kit/releases), replacing `vX.Y.Z` with a real release tag:

```sh
uv tool install specify-cli --from git+https://github.com/github/spec-kit.git@vX.Y.Z
```

If `specify` is not found, run `uv tool update-shell` and reopen your terminal. Use `specify init --help` to check options for your installed version.

### New project

Choose one integration to initialize the project:

```sh
specify init my-project --integration codex
```

Or:

```sh
specify init my-project --integration claude
```

Then enter the new directory:

```sh
cd my-project
```

### Existing project

Run from the repository root, after saving existing changes:

```sh
specify init --here --integration codex
```

Or:

```sh
specify init --here --integration claude
```

Review any merge or overwrite prompts. Do not use `--force` blindly. For a non-interactive setup, add `--non-interactive` after reviewing the defaults. Use `--script py` if you specifically want Python scripts across platforms. If the local agent executable is absent because you are preparing a cloud-only repository, `--ignore-agent-tools` can skip the executable check; it does not install the coding agent itself.

### Using both Codex and Claude Code

After initializing with one integration, install the other without reinitializing:

```sh
# If initialized with Codex:
specify integration install claude

# OR, if initialized with Claude Code:
specify integration install codex
```

Run `specify integration list` to inspect integrations (consult `specify integration --help` if your version differs). Restart the coding agent or open a fresh session after installation.

The Codex integration places skills under `.agents/skills/`; Claude Code uses `.claude/skills/`. Commit the generated project configuration, skills and specifications needed by both agents. Do not commit credentials or local secrets.

### Install the bundled bug workflow

From an initialized project, run:

```sh
specify extension add bug
specify extension list
```

Inspect `specify extension --help` and the installed extension instructions. Verify assess, fix and test skills are available in both integrations; if one is missing, consult the version-specific extension/integration registration instructions rather than reinstalling blindly. Restart agent sessions. Review any extension hooks before enabling them; they must respect Git authorship and publication rules. Bug commands below require this extension.

## 3. Connect AGENTS.md to Spec Kit

Place the universal `AGENTS.md` at the repository root. For Claude Code compatibility, keep a root `CLAUDE.md` containing:

```markdown
@AGENTS.md
```

Codex reads `AGENTS.md` as repository instructions. The Claude import provides a shared instruction source on versions that support imports. Newer Claude versions may also support AGENTS.md directly; inspect the effective instructions to avoid conflicting rules.

`AGENTS.md` directs the coding agent to find the active feature, read its documents, follow the constitution, execute tasks, verify changes and save progress. It is not a replacement for project-specific requirements.

| File | Responsibility |
| --- | --- |
| `AGENTS.md` | Agent behavior, execution, quality gates and handover |
| `CLAUDE.md` | Shared instruction import |
| `.specify/memory/constitution.md` | Project engineering principles |
| `specs/<feature>/spec.md` | Required behavior and acceptance criteria |
| `specs/<feature>/plan.md` | Technical approach |
| `specs/<feature>/tasks.md` | Implementation checklist and dependencies |
| `specs/<feature>/progress.md` | custom handover record |
| `references/` | input requirements, prototypes and supporting documents |

Example layout (generated and optional paths vary by version):

```text
project-root/
├── README.md
├── AGENTS.md
├── CLAUDE.md
├── .agents/skills/
├── .claude/skills/
├── .specify/
│   ├── memory/constitution.md
│   ├── feature.json
│   ├── scripts/
│   └── templates/
├── specs/
│   └── 001-example-feature/
│       ├── spec.md
│       ├── plan.md
│       ├── tasks.md
│       └── progress.md (optional)
├── references/ (optional)
└── [project-specific code and tests]
```

Current Spec Kit versions track the active feature in `.specify/feature.json`, with an optional `SPECIFY_FEATURE_DIRECTORY` override. Switching Git branches alone may not change the active feature. Check the resolved feature before running commands; follow your installed version's discovery mechanism.

## 4. Prepare project requirements

Provide a concise description of the product, intended users, core features, constraints and desired outcomes. Add any existing prototypes, diagrams, documents, design assets or requirements under `references/` or another documented location. For an existing project, ask the agent to inspect the implementation and preserve established behavior.

Example preparation prompt (paste into agent chat):

```text
Read AGENTS.md and applicable repository instructions. Inspect the existing project and all relevant materials in references/ (if present). Summarize the intended product, current state, requirements, constraints and unresolved decisions. Identify the installed Spec Kit integration and the active feature. Do not implement or overwrite existing approved specifications yet. Prepare the information needed to establish or update the relevant Spec Kit artifacts.
```

## 5. Spec Kit command reference

Run these skills inside the coding agent chat, not the terminal. Current skills-based integrations use the following syntax; older releases may use dotted slash commands. Discover actual installed skills if a command is missing.

| Stage | Claude Code | Codex |
| --- | --- | --- |
| Constitution | `/speckit-constitution` | `$speckit-constitution` |
| Specify | `/speckit-specify` | `$speckit-specify` |
| Clarify | `/speckit-clarify` | `$speckit-clarify` |
| Plan | `/speckit-plan` | `$speckit-plan` |
| Checklist | `/speckit-checklist` | `$speckit-checklist` |
| Tasks | `/speckit-tasks` | `$speckit-tasks` |
| Analyze | `/speckit-analyze` | `$speckit-analyze` |
| Implement | `/speckit-implement` | `$speckit-implement` |
| Converge | `/speckit-converge` | `$speckit-converge` |
|Assess	| `/speckit-bug-assess`	| `$speckit-bug-assess`|
|Fix |	`/speckit-bug-fix`	| `$speckit-bug-fix` |
|Test | `/speckit-bug-test`	| `$speckit-bug-test` |

## 6. Create the specifications (first session or new feature)

### Complete development workflow

 The same Living Artifacts remain authoritative for initial and ongoing development.

```mermaid
flowchart TD
    A[Create project from universal template] --> B[Initialize GitHub Spec Kit]
    B --> C[Initial development: constitution, specify, plan, tasks]
    C --> D[Implement and verify initial baseline]
    D --> E[Accepted initial project: living specifications, plans and tasks]
    E --> F{Next authorized request}
    F --> G[Incremental change: revise existing artifacts]
    F --> H[Bug fix: assess, fix, test]
    F --> I[New feature: create distinct specification]
    F --> J[Refactor: preserve intended behavior]
    G --> K[Implement, verify and self-review]
    H --> K
    I --> K
    J --> K
    K --> L{Required checks pass?}
    L -->|Yes| M[Record evidence and check off task]
    L -->|No| N[Fix or record blocker; leave unchecked]
    N --> K
    N -->|Independent work available| F
    M --> O[Persist progress and run applicable acceptance checks]
    O --> F
    O -->|Authorized work complete| P[Final verification and reporting]
    P -->|Publication separately authorized| Q[Validate outgoing commits and publish]
```

If no eligible independent work remains, stop and report blockers. Usage limits and approval boundaries apply at every stage; the diagram does not authorize deployment or publication.


Invoke each skill separately, appending the corresponding prompt below. Review its output before proceeding. Reuse an existing approved constitution for subsequent features.

| Stage | Prompt to append to the skill |
| --- | --- |
| Constitution | Follow AGENTS.md. Establish project-wide principles for maintainability, security, testing, verification, and the actual project constraints. |
| Specify | Follow AGENTS.md. Define the requested feature using my project description and relevant reference files. Include user stories, scope, edge cases and measurable acceptance criteria. |
| Clarify | Resolve material ambiguities and ask me only about decisions that cannot be safely inferred. |
| Plan | Derive the technical design from the approved specification, constitution and existing repository. Include dependencies, risks, integration points and verification methods. |
| Checklist | Create requirement-quality checks appropriate to the feature; identify missing or ambiguous acceptance criteria. |
| Tasks | Break the approved plan into dependency-aware, actionable Markdown checklist tasks with clear completion criteria and verification work. |
| Analyze | Identify inconsistencies, gaps and conflicts across the constitution, spec, plan and tasks. Resolve authorized routine issues; flag consequential decisions before implementation. |
| Implement | Use the autonomous prompt in Section 7. |
| Converge | Compare implementation with the approved specification, acceptance criteria and verification evidence; report gaps and fix authorized discrepancies without weakening requirements. |

For example, in Claude Code:

```text
/speckit-specify Follow AGENTS.md. Build the feature described in references/requirements.md. Define user stories and measurable acceptance criteria without implementing code yet.
```

In Codex:

```text
$speckit-specify Follow AGENTS.md. Build the feature described in references/requirements.md. Define user stories and measurable acceptance criteria without implementing code yet.
```

Replace the example reference path with a real file or your own description. Do not regenerate all documents at every session. Smaller features may omit optional quality stages where appropriate; production work benefits from the full sequence.

## 7. Prompts

### Universal prompt for all development sessions (recommended detailed version)

Use this prompt for initial development, incremental changes, bug fixes, refactoring and ongoing maintenance. It deliberately reinforces critical policies while AGENTS.md remains the authoritative execution guide. Replace the request placeholder with your actual scope. The same prompt is available in `.agent/prompts/universal.md`.

```text
Read and follow AGENTS.md, all applicable modular policies under .agent/policies/, and all relevant Spec Kit documents.

Inspect the current repository state, project constitution, active specifications, implementation plans, task checklists, installed Spec Kit workflows and available verification tools. Resolve the intended active feature before invoking feature-specific workflows.

Classify the requested work as initial development, a new feature, an incremental feature change, a bug fix, refactoring or another authorized improvement. Select and execute the appropriate installed Spec Kit workflow; do not invent unavailable skills.

Maintain the Living Artifacts model. Update existing authoritative specifications, plans and tasks when modifying existing functionality. Create new feature specifications only when introducing logically distinct capabilities. Do not generate duplicate permanent documentation, overwrite verified task history, reset completed checkboxes without evidence or silently weaken requirements. Preserve unaffected requirements and stable identifiers.

Autonomously implement all authorized, dependency-ready tasks. If approval is required for planning or a material decision, respect that boundary. Make routine reversible decisions independently within the approved scope.

For every task, implement the required functionality, run applicable tests and verification, review the task-related diff, resolve discovered issues, record actual evidence and immediately check off the corresponding task only after its completion criteria and required verification succeed. Leave blocked, failed or unverified tasks unchecked. Record blockers and continue independent eligible work where possible.

Run the included structural policy validator at workspace initialization, after material Spec Kit artifact changes and at meaningful acceptance milestones, when available. Follow AGENTS.md for authorized Git identity setup and outgoing commit validation. Do not treat structural validation as a substitute for project tests.

Preserve progress incrementally and continue with the next eligible task. Perform applicable regression testing, specification analysis, convergence and acceptance verification before declaring the requested work complete.

Follow all security, quality, Git authorship and publication policies defined in AGENTS.md. Do not commit, push, open a pull request, deploy or rewrite history unless separately authorized. Do not bypass mandatory platform requirements.

Continue until all authorized eligible work is complete, further work requires approval, no eligible tasks remain, I request a stop or execution limits are reached. Maintain a resumable repository state throughout execution and report actual checks, completed tasks, blockers and outstanding work.

My request is:
[INSERT YOUR REQUEST HERE]
```

### Autonomous implementation — reusable master prompt

Use once the relevant specifications and tasks are approved. Invoke the installed implement skill with the following text, or paste it as a normal agent prompt and explicitly request that skill when available.

```text
Follow AGENTS.md and all applicable repository instructions. Use the installed Spec Kit implementation workflow when available.

I authorize continuous implementation of all eligible tasks within the approved active feature scope. First inspect the current branch, working tree, active feature configuration, constitution, spec.md, plan.md, tasks.md, relevant supporting documents and actual implementation. Reuse approved documents; do not regenerate or weaken them.

For each incomplete, dependency-ready task:
1. Review requirements, dependencies and acceptance criteria.
2. Implement the complete required functionality, including applicable tests, assets, configuration and documentation.
3. Run the required build, test, lint, runtime and other verification checks appropriate to the project.
4. Fix regressions and review the diff. Never fabricate successful checks.
5. Only after the task meets its completion criteria and required checks pass, immediately update its checkbox in the applicable tasks.md from [ ] to [x], preserving its ID and description.
6. Persist verification evidence, blockers and the next eligible task in the existing progress record or a feature-local progress.md where needed.
7. Continue immediately to the next eligible task.

Do not stop after an individual task or phase. Make routine reversible implementation decisions within the approved scope without asking for confirmation. If a task is blocked, leave it unchecked, document the blocker and continue independent eligible tasks. Do not bypass required approvals, tests, permissions or security constraints.

Continue until all authorized tasks are complete, no independent eligible work remains, I request a stop, or the execution environment reaches its limits. Persist progress after each task so another agent can resume without this conversation.

Do not commit, push, open a pull request, deploy or rewrite history unless separately authorized. When Git operations are authorized, use the configured owner identity and applicable authorship policy. At the end, summarize completed tasks, checks actually run, remaining work and blockers.
```

## 8. Resume or switch agents

Ensure the next session has the previous session's actual changes (same workspace, authorized branch/PR, or a transferred patch). Unpublished changes in one isolated cloud environment are not automatically visible in another.

```text
Read AGENTS.md and the relevant Spec Kit documents. Confirm the active feature and inspect the actual repository state, task checkboxes and previous verification evidence. Reconcile discrepancies and resume autonomous implementation from the next authorized, incomplete, dependency-ready task. Immediately check off each task in tasks.md only after its required verification succeeds. Record blockers and continue independent work. Keep going until all authorized work is complete, no eligible work remains, or execution limits are reached. Preserve resumable progress throughout.
```

To work on multiple features, explicitly authorize their scope and order. Avoid concurrent agents modifying the same branch or files without coordination.

## 9. Task completion and verification

The task checklist is persistent, not merely a chat summary:

```markdown
- [x] T001 Set up project (implemented and verified)
- [ ] T002 Implement feature (not yet verified)
- [ ] T003 Run acceptance tests
```

The supplied AGENTS.md already includes mandatory immediate checkbox updates in Section 5.1, with evidence, stable IDs, blocked tasks left unchecked and reopening when later evidence invalidates completion.

A checked task is not proof of quality by itself. Review actual code and evidence. If a device, game engine, browser, external service or required test environment is unavailable, leave the affected verification incomplete. Do not claim that unexecuted checks passed.

## 10. Cloud sessions

For Codex Cloud or Claude Code cloud sessions:

1. Prepare the integrations and instruction files in your Git repository and publish them yourself or through an authorized workflow.
2. Connect the repository to the cloud agent and select the correct branch and environment.
3. Configure project-specific dependencies, runtimes and test tools through the platform's supported setup mechanisms.
4. Install the Specify CLI in the environment only if needed by the workflow. Use the same reviewed version as local development. Restricted network access may require installation during environment setup or prepackaged dependencies.
5. Start a fresh session and ask the agent to verify it can read AGENTS.md, resolve the active feature, locate the installed skills and run the necessary checks.
6. Paste the master prompt or resume prompt. Review and preserve resulting changes before switching agents.

Cloud interfaces may not expose every CLI skill or runtime feature. When the native command is unavailable, explicitly ask the agent to read the relevant installed skill instructions and follow the existing specifications manually. Do not pretend a skill ran if it did not.

An instruction to keep going does not override usage limits, timeouts, permissions or platform restrictions. AGENTS.md cannot automatically restart sessions or guarantee persistence after abrupt termination.

## 11. Git identity and optional AI attribution

If you want new directly created commits to use only your own authorized Git identity, get your verified email or GitHub-provided noreply address from <https://github.com/settings/emails>. Configure each new workspace or clone (replace both placeholders):

```sh
git config --local user.name "YOUR_GITHUB_USERNAME"
git config --local user.email "YOUR_GITHUB_EMAIL"
git config --local author.name "YOUR_GITHUB_USERNAME"
git config --local author.email "YOUR_GITHUB_EMAIL"
git config --local committer.name "YOUR_GITHUB_USERNAME"
git config --local committer.email "YOUR_GITHUB_EMAIL"
git config --local user.useConfigOnly true
git var GIT_AUTHOR_IDENT
git var GIT_COMMITTER_IDENT
```

Git environment variables may override these settings. Verify effective identities before committing. Repository-local Git configuration is not transferred when cloning. Configure it again via an authorized setup script or workspace setup. Do not store authentication tokens in Markdown or commit them.

For Claude Code, merge the following optional attribution settings into `.claude/settings.json`; preserve existing hooks and settings installed by Spec Kit:

```json
{
  "attribution": {
    "commit": "",
    "pr": ""
  }
}
```

Optional publication prompt (only when you intend to authorize the operations):

```text
I authorize committing and pushing the verified changes to the explicitly selected feature branch. Follow AGENTS.md. Use only my configured, authorized Git identity for directly created commit author and committer metadata. Do not add optional AI co-author trailers. Verify the effective identities and inspect all outgoing commits and messages before pushing. If identity, permissions or required verification are not compliant, stop publication and report the issue. Do not force-push, rewrite published history, merge or deploy.
```

Inspect commits using:

```sh
git log -1 --format=fuller
git log -1 --format=%B
git log '@{upstream}..HEAD' --format=fuller
```

The last command requires a configured upstream; otherwise compare with the intended remote base and inspect all outgoing commits. Cloud providers may enforce app/bot attribution or create commits server-side. Git configuration and Markdown instructions cannot override mandatory platform metadata. GitHub's publishing actor and PR creator are distinct from commit authorship. Review the final remote commit before assuming the desired attribution was achieved.

## 12. Troubleshooting

| Problem | Action |
| --- | --- |
| `uv` or `specify` not found | Install the required CLI, refresh PATH, restart terminal and check version. |
| `--integration` unsupported | Check CLI version and official upgrade instructions. |
| Spec Kit skill missing | Confirm integration installation and start a new agent session; inspect skill directories and version-specific invocation syntax. |
| Wrong feature selected | Check feature discovery state and override variables; do not rely on branch alone. |
| Agent ignores task checkboxes | Confirm AGENTS.md is loaded, use the master prompt and check compliance with the existing Section 5.1. |
| Agent stops after one task | Confirm autonomous scope is authorized; use the resume prompt. |
| Verification unavailable | Record the missing environment/check, leave affected tasks incomplete and continue independent work. |
| Cloud changes missing in next session | Transfer or publish the prior session's branch/patch through an authorized workflow. |
| Wrong Git author | Inspect effective identity, environment overrides and outgoing commit metadata before publishing. |

## 13. Ongoing development with Living Artifacts

Use a single authoritative specification, plan and task list per capability. Git history preserves earlier versions. A new independent capability may get its own feature folder; do not duplicate an existing capability merely because it changes.

| Request | Workflow |
| --- | --- |
| Initial project | Constitution, specify, clarify, plan, tasks, analyze, implement, acceptance |
| New independent capability | New scoped feature, review dependencies and affected existing specs |
| Extend existing capability | Resolve existing feature, revise affected spec/plan/tasks in place |
| Bug violating approved behavior | Assess, fix, test; preserve intended requirements |
| Refactoring | Preserve functional requirements, revise technical plans when affected |
| Requirement change | Revise approved requirement and affected tests/tasks |
| Resume | Reconcile actual workspace and task evidence, continue eligible tasks |

Before any generation skill, confirm the resolved feature path and inspect expected writes. If a skill would recreate files or reset checkboxes, use a targeted revision instead. Do not assume analyze/converge merges documents automatically. Preserve stable IDs, append new tasks with unused IDs, and reopen affected tasks only when their acceptance criteria no longer hold. For changes spanning features, identify each task by feature path and ID.

Example: adding MFA to `specs/001-authentication/` updates its existing spec, plan (if design changes), and task list. Completed unaffected tasks remain checked; new MFA tasks start unchecked. A separate notifications feature may use its own directory. For a login bug, preserve the existing login requirement and track the repair and regression evidence in the bug record.

Use `.agent/prompts/incremental-change.md` or `.agent/prompts/bug-fix.md` with your actual request. The universal prompt in Section 7 also supports both.

### Bug workflow

Invoke the installed assess skill with the observed symptoms, reproduction steps and expected behavior. Review the diagnosis and scope, invoke fix for the approved correction, then test for targeted and regression verification. If the extension is unavailable, follow the equivalent scoped manual workflow in AGENTS.md. Do not rewrite approved requirements just to match broken code. Retain bug-specific records as supporting evidence, not a duplicate permanent spec.

## 14. Modular policies and reusable prompts

The `.agent/` directory is a custom template convention; AGENTS.md explicitly directs the agent to relevant policies. It is not auto-discovered by Spec Kit.

| Policy | Read when applicable |
| --- | --- |
| engineering, testing | Implementation |
| security | Security, permissions, external integrations or sensitive data |
| ui-ux, assets | Interfaces and non-code resources respectively |
| data | Persistent data, migrations, ML |
| performance | Performance and observability |
| release | CI, packaging and deployment |

Prompts are under `.agent/prompts/`: universal, initialize, implement, resume, incremental-change, bug-fix, review, finalize. Ask the agent to read the relevant file and provide your request. Do not assume these are native slash commands.

Authorization is separate: read-only, planning, implementation, checkpoint (local commits), publication (explicit remote branch), and release. Specify the permitted operations; autonomous implementation alone does not authorize pushing or deployment.

## 15. Automated validation and Git identity setup

The included scripts require Python 3.11+ and Git. Run from the intended repository root. Use `python3` if your environment does not expose `python`. These scripts are supplementary checks, not Git hooks, CI installation, authentication or publication tools.

| When | Command | Purpose |
| --- | --- | --- |
| New clone or cloud workspace, before authorized commits | `python scripts/agent/setup_git_identity.py` | Configure and verify authorized local Git identity |
| Initial setup and material artifact changes | `python scripts/agent/validate_policy.py` | Check required template files and recognizable task formatting and duplicate IDs |
| Feature/project acceptance | `python scripts/agent/validate_policy.py` | Repeat structural checks alongside actual project tests |
| After authorized commits, before pushing | `python scripts/agent/validate_policy.py --base origin/main` | Also check outgoing commit identities and recognizable AI co-author trailers; substitute correct base |

### Configure identity in Windows PowerShell

```powershell
$env:PROJECT_GIT_AUTHOR_NAME = "YOUR_GITHUB_USERNAME"
$env:PROJECT_GIT_AUTHOR_EMAIL = "YOUR_VERIFIED_GITHUB_EMAIL"
python scripts/agent/setup_git_identity.py
python scripts/agent/validate_policy.py
```

### Configure identity in Bash (Linux/macOS/cloud)

```bash
export PROJECT_GIT_AUTHOR_NAME="YOUR_GITHUB_USERNAME"
export PROJECT_GIT_AUTHOR_EMAIL="YOUR_VERIFIED_GITHUB_EMAIL"
python scripts/agent/setup_git_identity.py
python scripts/agent/validate_policy.py
```

Replace the placeholders with your authorized name and verified GitHub email or GitHub-provided noreply address from https://github.com/settings/emails. These are identity values, not authentication credentials. Do not commit tokens or secrets. Shell variables are normally session-scoped; configure them again in fresh sessions or use supported environment settings. Repository-local Git configuration persists in the same clone but does not transfer to new clones. Run the setup script again if identity changes or a fresh workspace requires it.

Expected successful setup output: `Repository-local identity configured and effective identities verified.` Check `git var GIT_AUTHOR_IDENT` and `git var GIT_COMMITTER_IDENT`. If environment overrides cause a mismatch, resolve only authorized settings before committing. The script writes local configuration before verifying it; failure does not roll those settings back.

### Cloud setup

Use the provider's supported environment/setup mechanisms to supply both identity variables and run the scripts in the intended repository. If the setup shell does not share variables with the agent process, supply them to the agent execution environment as well. A fresh workspace may need setup again. The basic validator does not require identity variables; outgoing commit validation does. If the platform does not permit shell setup or controls commits server-side, report the limitation and verify actual remote metadata where possible.

### Before pushing authorized commits

```bash
git fetch origin
python scripts/agent/validate_policy.py --base origin/main
```

Fetch only when network access is permitted. Choose the actual remote destination/base: for an existing remote feature branch use its remote tracking ref; for a new branch use the reviewed base such as `origin/main` or `origin/develop`. Check the destination and outgoing range explicitly; an incorrect base can include unrelated commits or omit intended ones. A new repository with no comparison commit needs manual inspection of all intended commits. Both identity variables must be set for this check.

The validator checks commits reachable from HEAD but not the supplied base. It requires exact name/email matches for both author and committer and detects known AI co-author patterns. It does not detect every possible unauthorized trailer, validate mandatory disclosures, prove functional correctness or guarantee remote attribution. Inspect all intended commit messages and metadata separately. A passing empty range does not verify any commits.

### Let the agent run the scripts

AGENTS.md now defines when agents should run the scripts: at workspace initialization, material artifact changes, acceptance milestones and before authorized publication. Identity setup is conditional on authorization and configured identity values. A failed check must be investigated; unresolved publication failures block the push. If a script is unavailable, perform equivalent checks where possible and report the limitation. No automatic hooks are installed.

Add project-specific CI tests, build checks, secret scanning, dependency scanning and branch protection as appropriate. Local checks are not server-side enforcement. Do not enable automatic publication or bypass mandatory attribution or signing.

## 16. Upgrades and template smoke test

Record the reviewed CLI and extension versions for reproducibility. Consult the official upgrade guide before changing versions; save existing work, review generated file diffs, preserve living artifacts and customized policies, inspect hooks, and confirm both integrations still resolve the correct feature. Do not upgrade without authorization.

Before relying on the template, test in a disposable repository: initialize Spec Kit; confirm both agents read AGENTS.md and applicable policies; create a small feature; implement and verify a task; confirm its checkbox persists; extend the same feature without generating duplicates; exercise a bug fix; verify a deliberately failed check stays open; resume from a transferred workspace or branch; inspect authorized commit metadata. Validate unavailable checks are reported honestly. Repeat in your actual cloud environments. These smoke tests are not pre-executed by this template.

## 17. Official references

- [Spec Kit repository](https://github.com/github/spec-kit)
- [Installation guide](https://github.github.com/spec-kit/installation.html)
- [Spec-driven development quickstart](https://github.github.com/spec-kit/quickstart.html)
- [Integration management](https://github.github.com/spec-kit/integrations/)
- [Codex integration](https://github.com/github/spec-kit/blob/main/docs/integrations/codex.md)
- [Claude Code integration](https://github.com/github/spec-kit/blob/main/docs/integrations/claude.md)
- [Claude Code settings](https://code.claude.com/docs/en/settings)
- [Codex repository instructions](https://learn.chatgpt.com/docs/agent-configuration/agents-md)
- [Git configuration reference](https://git-scm.com/docs/git-config)

- [Living artifact persistence](https://github.github.com/spec-kit/how-to/persisting-specs.html)
- [Evolving specifications](https://github.github.com/spec-kit/how-to/evolving-specs.html)
- [Upgrade guide](https://github.github.com/spec-kit/upgrade.html)
- [Extension overview](https://github.github.com/spec-kit/extensions/overview.html)

Installation, integrations and persistence guidance was retained from the v2.0 guide reviewed on 5 December 2026. The v2.1 revision adds script usage, a Mermaid workflow and the detailed prompt; it does not reverify external installation instructions. Skill names and extension registration can vary by version. The template has not been exercised end to end with Spec Kit, Codex Cloud or Claude Code Cloud.
