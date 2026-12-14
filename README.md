# terrakube-lab-sample

Harmless Terraform sample (random, time, null and local providers, no cloud credentials) used to
try [Terrakube](https://terrakube.io) on a local kind cluster. The point of the lab is the
git-driven workflow:

| Git event | Terrakube run | Visible as |
|---|---|---|
| push to `main` | custom template **Plan, approve, apply** (pauses for manual approval in the UI) | run in the UI |
| pull request, any branch | template **Plan** (plan only) | commit status `Terrakube - <org> - <workspace>` on the PR |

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
4. **Workspace**: Workspaces > New > Version control workflow > the GitHub App provider > this
   repository, branch `main`, working directory `/`.
5. **Webhook**: workspace Settings > Webhook > enable, then two triggers:
   - Push, branch `main`, template *Plan and apply*.
   - Pull request, any branch, template *Plan*. Leave "Post the plan on pull requests" off.
   Saving creates the webhook on this repo, pointing at the tunnel URL.

The tunnel URL changes on every restart: rerun the tunnel script and save the workspace webhook
again.

## Try it
- Open a PR that changes `greeting` in `main.tf`: a plan-only run appears and the PR gets a
  Terrakube status.
- Merge it: a *Plan, approve, apply* run starts on `main` and waits after the plan; approve it in the
  UI, then look at the state, outputs and logs (also in the MinIO console).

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
