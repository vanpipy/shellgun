# Shellgun

> Shot every shelled problem with shelled bullet.

## Binaries

| Command | Description |
|---------|-------------|
| `git-push-current-branch` | Push current branch to origin |
| `security-configure` | Server security hardening orchestrator |
| `speckit-configure` | Speckit configuration orchestrator |

## Install

```bash
sudo make install
```

This installs:
- `git-push-current-branch`, `linux-env-setup`, and `android-dev-setup` to `/usr/local/bin/`
- Standalone `security-configure` and `speckit-configure` to `/usr/local/bin/`
- Bash completion to `/usr/local/share/bash-completion/completions/`
- Zsh completion to `/usr/local/share/zsh/site-functions/`

`linux-env-setup` leaves the default editor and APT sources alone. `--reinstall neovim`
replaces Neovim without deleting existing editor configuration. On Kali, `--kali-mirror`
can add the Tsinghua mirror on a system without an existing Kali rolling source; to
switch an existing source, edit that source explicitly instead.

## Makefile Targets

| Target | Description |
|--------|-------------|
| `make security-configure` | Build `lib/security-configure` from source |
| `make install` | Install all to `/usr/local/bin/` (default) |
| `make uninstall` | Remove all installed files |
| `make clean` | Remove `lib/` build directory |

## Auto-Completion

**Bash** — add to `~/.bashrc`:
```bash
source /usr/local/share/bash-completion/completions/security-configure
```

**Zsh** — add to `~/.zshrc`:
```bash
fpath=(/usr/local/share/zsh/site-functions $fpath)
```

Then reload shell.

## Uninstall

```bash
sudo make uninstall
```
