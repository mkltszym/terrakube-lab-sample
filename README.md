# terrakube-lab-sample

Harmless Terraform sample (random, time and null providers, no cloud credentials) used to
try [Terrakube](https://terrakube.io) on a local kind cluster. One repo, two modules, two
workspaces; each workspace only reacts to changes under its own directory.

| Directory | Workspace | Role |
|---|---|---|
| `network/` | `lab-network` | Producer: creates a random name and exposes it as root-module outputs. |
| `app/` | `lab-app` | Consumer: reads the `network` outputs with `terraform_remote_state`. |

The git-driven workflow, per workspace (paths are `network/**` or `app/**`):

| Git event | Terrakube run | Visible as |
|---|---|---|
| push to `main` touching the workspace's directory | custom template **Plan, approve, apply** (pauses for manual approval in the UI) | run in the UI |
| pull request, any branch, touching the workspace's directory | template **Plan** (plan only) | commit status `Terrakube - <org> - <workspace>` on the PR |

Plan text is not posted on the PR and no GitHub Action is used; only commit statuses.

## Set it up from scratch
1. **Cluster and Terrakube**: follow the lab README (kind + Helm + `scripts/up.sh`), log in, create
   an organization with a `TERRAKUBE_ADMIN` team (Admin role). Run the cloudflared tunnel script so
   GitHub can reach the API.
2. **GitHub App** on the account that owns this repo (Settings > Developer settings > GitHub Apps):
   - Homepage URL and callback URL: shown in Terrakube under Organization > Settings > VCS
     providers > Add > GitHub > GitHub App.
   - Webhook: leave **Active unchecked**.
   - Repository permissions: Contents read, Metadata read, Commit statuses read and write,
     Webhooks read and write, Pull requests read and write. With the default "No access" Terrakube
     can read a public repo but fails to save a webhook ("can't manage webhooks").
   - Install the app on this repository, then generate a private key.
3. **Private key**: Terrakube wants PKCS#8: `openssl pkcs8 -topk8 -nocrypt -in key.pem`. Paste the
   result in the Terrakube form together with the App ID. Keep the key out of every repository.
4. **Workspaces**: Workspaces > New > Version control workflow > the GitHub App provider > this
   repository, branch `main`. Create two: `lab-network` with working directory `/network` and
   `lab-app` with working directory `/app`.
5. **Webhook** (on each workspace): Settings > Webhook > enable, tick **Share one webhook across
   this repository** (one GitHub hook serves both workspaces), then two triggers:
   - Push, branch `main`, changed files *Wildcards* `network/**` (or `app/**`), template
     *Plan, approve, apply*.
   - Pull request, any branch, same wildcard path, template *Plan*. Leave "Post the plan on pull
     requests" off.
   Saving creates the webhook on this repo, pointing at the tunnel URL. The path filter is what
   keeps a change under `app/` from starting a `lab-network` run, and the other way round.
6. **State sharing**: in `lab-network`, Settings > State shared must be ticked so other workspaces
   in the organization can read its outputs.

The tunnel URL changes on every restart: rerun the tunnel script and save the workspace webhook
again.

## Cross-workspace outputs
`app/main.tf` reads the `network` workspace with the standard `terraform_remote_state` data source
(backend `remote`, the Terrakube API as `hostname`, organization `lab`, workspace `lab-network`).
Only root-module outputs are readable, and the producer must have *State shared* enabled.
The first apply order matters: apply `lab-network` before `lab-app`, otherwise the `app` plan fails
because the outputs do not exist yet.

## Try it
- Open a PR that changes only a file under `network/`: only `lab-network` gets a plan-only run and
  a commit status. The same for `app/` and `lab-app`.
- Merge it: a *Plan, approve, apply* run starts for the matching workspace and waits after the
  plan; approve it in the UI, then look at the state, outputs and logs (also in the MinIO console).

## Approval template
The built-in *Plan and apply* template has no approval step and applies immediately. Create this
template in the organization (Settings, Templates) and use it for the push trigger:

```yaml
flow:
  - type: terraformPlan
    step: 100
  - type: approval
    step: 200
    team: TERRAKUBE_ADMIN
  - type: terraformApply
    step: 300
    requireSavedPlan: true
```

Always name a `team`; without one anyone who can read the run could approve it.
`requireSavedPlan` applies the exact plan you reviewed (Terrakube 2.34.0 or later).
