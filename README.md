# dotfiles

Managed with [chezmoi](https://www.chezmoi.io).

## Setup

```sh
chezmoi init --apply ssh://git@forgejo-ssh.beaver-cloud.ts.net/kevindurb/dotfiles.git
```

## Daily use

- `chezmoi edit ~/path/to/file` then `chezmoi apply`
- `chezmoi add ~/path/to/file` to start managing a file
- `chezmoi re-add` after editing managed files in place

## Packages

Packages are declared in [`.chezmoidata/packages.yaml`](.chezmoidata/packages.yaml)
and installed by `run_onchange_install-packages.sh.tmpl`, which re-runs whenever
the package list changes.

The lists are split by operating system (`common`, `darwin`, `linux`).

Homebrew formulae, casks, npm and uv packages are installed by Homebrew Bundle.

Flatpak packages are installed with `flatpak install --user` from the
`flathub` remote, so no root privileges are needed. They are only installed on
machines that have `flatpak` installed.

## DevPod workspaces

Install the desktop AppImage with `brew install --cask devpod`. The Linux cask
does not include the CLI, so install the pinned CLI release separately into
`~/.local/bin` for terminal workflows. Both use the same `~/.devpod` state.

`script/setup` is the DevPod dotfiles entrypoint. It applies configuration in
container mode, skipping host packages, desktop files, and Chezmoi Git
auto-commit/push. In the `dev-agents` image it also connects per-workspace agent
state and initializes OpenCode, Claude Code, and Pi without copying host
credentials or sessions.

Configure the local rootless Podman provider:

```sh
devpod provider add docker
devpod provider set-options docker -o DOCKER_PATH=/usr/bin/podman
devpod context set-options \
  -o DOTFILES_URL=ssh://git@forgejo-ssh.beaver-cloud.ts.net/kevindurb/dotfiles.git \
  -o DOTFILES_SCRIPT=script/setup
```

Configure the homelab provider with RWO workspace volumes and no cluster role.
Images are public, so pull secrets are disabled; this also avoids the host's
root-only `/run/containers` auth path during workspace setup. Workspaces must
reference a prebuilt image: DevPod does not build devcontainers inside
Kubernetes.

```sh
devpod provider add kubernetes
devpod provider set-options kubernetes \
  -o KUBERNETES_CONTEXT=borg-cluster.beaver-cloud.ts.net \
  -o KUBERNETES_NAMESPACE=devpod \
  -o STORAGE_CLASS=zfs-local \
  -o PVC_ACCESS_MODE=RWO \
  -o DISK_SIZE=20Gi \
  -o CREATE_NAMESPACE=true \
  -o WORKSPACE_VOLUME_MOUNT=/workspaces \
  -o KUBERNETES_PULL_SECRETS_ENABLED=false \
  -o RESOURCES=requests.cpu=500m,requests.memory=1Gi,limits.cpu=4,limits.memory=8Gi
```

`WORKSPACE_VOLUME_MOUNT=/workspaces` keeps agent state beside the repository.
The named `agent-state-${devcontainerId}` volume becomes a dedicated Podman
volume locally and a separate `subPath` on the same workspace PVC in Kubernetes.
Deleting a Kubernetes workspace deletes its pod and PVC, so agent state survives
recreation but not deletion.

Create workspaces from Git URLs and connect with SSH:

```sh
devpod up <repository> --provider docker --id <project>-local --ide none
devpod ssh <project>-local
```

Run Neovim and agent TUIs inside tmux in the workspace. For OpenCode's web/app
UI, run `opencode pair` in the workspace and forward the shown localhost port
over SSH; do not expose a public listener. Claude Remote Control runs with
`claude --remote-control` after signing in to that workspace.

OpenCode configuration/data, Claude's `CLAUDE_CONFIG_DIR`, and Pi's agent
configuration and sessions persist per workspace under `/workspaces/.agent-state`.
OpenCode's transient service registration remains ephemeral. Deleting workspace
storage deletes those credentials and sessions; pushed Git history is the
source-of-truth for project work.

Herdr hooks and plugins remain host-only in the current workspace profile.

## Checks

Run `script/check-container` to validate base and agent profiles in isolated
homes. `script/setup` is safe to run repeatedly and performs a headless Neovim
plugin bootstrap from `nvim-pack-lock.json`.
