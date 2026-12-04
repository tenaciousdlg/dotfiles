# dotfiles

Personal zsh setup: oh-my-zsh + powerlevel10k, aliases, functions, and small
CLI tools. `bootstrap.sh` symlinks everything into `$HOME` so this repo and
the live config are always the same file — no manual copy/paste to fall out
of sync.

## Layout

- `.zshrc`, `.aliases`, `.gitconfig`, `.vimrc`, `.p10k.zsh`, `gitignore_global` (→ `~/.gitignore`) — symlinked directly into `$HOME`
- `vscode/settings.json` — symlinked to VS Code's User settings (macOS path; skipped if VS Code isn't installed)
- `.zshrc.local.example` — template for machine/account-specific values that shouldn't be public (real file lives at `~/.zshrc.local`, gitignored, sourced automatically if present)
- `functions/*.zsh` — sourced automatically by `.zshrc`
- `bin/*` — symlinked into `~/bin`
- `templates/` — reusable snippets to copy into other projects (not symlinked); see `templates/direnv-vault/README.md`
- `hooks/pre-commit` — set as `core.hooksPath` in `.gitconfig`, so it runs before every commit in every repo on this machine

## Tools this config expects

`brew install zoxide direnv kubectx fzf` — frecency-based `cd` (`z`), per-project
env loading, kube context/namespace switching (`kctx`/`kns`), and fuzzy
history/file search (Ctrl-R/Ctrl-T/Alt-C). All four are hooked into `.zshrc`
behind `command -v` checks, so a machine without them just skips the hook.

`brew install gitleaks` — scans staged changes for secrets before every
commit, across every repo, regardless of that repo's own `.gitignore`
coverage (`hooks/pre-commit`). If it's missing, the hook prints a warning
and lets the commit through unscanned rather than blocking — install it
rather than relying on that fallback.

## One-time CLI setup (not managed by bootstrap.sh)

Some tool state lives outside `$HOME`'s dotfiles and isn't symlinked, but is
worth reproducing on a fresh machine:

```bash
# Azure CLI: default output is raw JSON and prints experimental-command
# warnings on every call — table output + quieter logging matches how
# aws/gcloud output already behaves here.
az config set core.output=table
az config set core.only_show_errors=true
az config set core.collect_telemetry=no
```

## Restoring a Mac's apps and tools

Three Brewfiles, split 2026-11-13 so work-only tools (`prism` above all)
never land on the personal Mac:

- `Brewfile` — both Macs
- `Brewfile.personal` — the M5 Air (personal)
- `Brewfile.work` — the M5 Pro (work, company-managed via Jamf)

Edit them by hand. `brew bundle dump` writes ONE file of everything installed,
so dumping over `Brewfile` would undo the split; dump to a scratch file and
move new lines into the right one. `vscode/extensions.txt` is still a
snapshot (`code --list-extensions > vscode/extensions.txt`). On a new Mac:

```bash
brew bundle --file=~/github/dotfiles/Brewfile
brew bundle --file=~/github/dotfiles/Brewfile.personal   # or Brewfile.work on the M5 Pro
xargs -L1 code --install-extension < ~/github/dotfiles/vscode/extensions.txt
go install golang.org/x/tools/cmd/goimports@latest golang.org/x/tools/gopls@latest honnef.co/go/tools/cmd/staticcheck@latest
npm install -g repomix
bun install -g @oh-my-pi/pi-coding-agent
```

Jamf-managed apps (Chrome, Docker, Office, Zoom, Slack, 1Password ...) come
from Self Service, not from the Brewfile.

`brew bundle cleanup` sees only the file it is given, so pass both, or it
will offer to remove the other file's tools:
`cat Brewfile Brewfile.personal | brew bundle cleanup --file=-`.

## Install

```bash
git clone git@github.com:tenaciousdlg/dotfiles.git ~/github/dotfiles
cd ~/github/dotfiles
./bootstrap.sh
source ~/.zshrc
```

Re-running `bootstrap.sh` is safe. Any existing file at a target path that
isn't already the expected symlink is backed up as `<file>.bak` before the
symlink is created.
