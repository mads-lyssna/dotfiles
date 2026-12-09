# Dotfiles

Apple Silicon Mac workstation configuration for `madeleine.ostoja`.

## Stack

- **Nix + Home Manager** — CLI tools, shell configuration, managed links, and user services
- **Homebrew** — GUI applications, fonts, and platform-specific CLIs
- **mise** — language runtimes and global ecosystem CLIs
- **Worktrunk** — worktree creation and personal worktree hooks

## First-time setup

Install the Xcode Command Line Tools, wait for installation to finish, then clone over HTTPS and run the bootstrap:

```bash
xcode-select --install
/usr/bin/git clone https://github.com/mads-lyssna/dotfiles.git ~/dotfiles
cd ~/dotfiles
./scripts/bootstrap.sh
```

`bootstrap.sh` requires macOS on Apple Silicon, user `madeleine.ostoja`, `/Users/madeleine.ostoja`, a completed CLT installation, and this repository at `~/dotfiles`. It installs Homebrew and Determinate Nix when absent, creates a local lockfile from current inputs, applies Home Manager, reconciles the Brewfile, installs mise tools, applies macOS defaults, enables the repository hook, and starts GitHub HTTPS authentication.

Home Manager conflicts are saved with a timestamped `home-manager-backup-*` suffix. Homebrew environment setup is managed in the Home Manager Zsh profile, so bootstrap does not modify `~/.zprofile`.

macOS defaults in `scripts/defaults.sh` are applied only during bootstrap, not by Home Manager or `sys sync`/`sys update`. Later preference changes are left alone unless you explicitly rerun bootstrap or the defaults script.

## Complete after bootstrap

- **1Password** — enable its SSH agent; Home Manager configures SSH to use `~/.1password/agent.sock`.
- **Hyperkey** — grant Accessibility permission and enable “Caps Lock as Hyper”.
- **Hammerspoon** — grant Accessibility permission and enable Launch at Login. Hyper+T opens Rex.
- **Rex** — complete the [Mac client setup](#rex) below.
- **Rectangle** — grant Accessibility permission and enable Launch at Login.
- **BetterDisplay** — grant the requested permissions and enable Launch at Login as needed.
- **Pearcleaner** — enable Sentinel for occasional orphan cleanup.
- **Time Machine** — add a backup disk and exclude `~/Code`, `~/.cache`, `/nix`, `/nix/store`, and `~/Library/Caches`.

Create three Spaces in Mission Control, then configure these shortcuts in System Settings → Keyboard → Keyboard Shortcuts:

| Action | Binding | Section |
| --- | --- | --- |
| Switch to Desktop 1–3 | Hyper+1–3 | Mission Control |

Pi asks before trusting projects and Zed does not trust all worktrees. Before using Worktrunk, open `~/Code` as the parent directory in each application and trust it once; worktrees below it then share that trust boundary.

## Maintenance

### Weekly

Home Manager expires generations older than 30 days and garbage-collects unreachable user-store paths weekly.

### Quarterly

```bash
sys update
```

This updates and reconciles Homebrew applications, updates all Nix inputs, applies Home Manager, and installs and upgrades configured mise tools. Use `sys update --shell` for only Nix and mise, or `sys update --apps` for only Homebrew.

`flake.lock` is local and ignored. Bootstrap creates it with current inputs, ordinary rebuilds retain those local pins, and `sys update` advances them without creating repository changes.

### Pi

Pi is installed through mise as `npm:@earendil-works/pi-coding-agent`, using mise-managed Node rather than a Nix-bundled runtime. `sys update --shell` upgrades it with the other mise tools. Run `pi update --extensions` separately to update installed Pi extensions.

Explore and Review run through `pi-subagents`. To migrate an existing installation, run these commands from a regular terminal, then restart Pi:

```bash
home-manager switch --flake "path:$HOME/dotfiles"
pi update --extensions
```

Home Manager links the agent definitions. Updating extensions removes Pipkin’s old agent tools and `/implement`; Pipkin remains installed for its other tools. Use `/subagents-fleet` to inspect runs. Explore and Review exclude the direct edit and write tools, but do not have the old Pipkin workers’ repository-read-only sandbox.

To migrate an existing Nix installation, run `sys sync --shell`. This removes the Home Manager package and installs Pi through mise. Open a new shell afterward. Configuration, credentials, sessions, and extensions in `~/.pi/agent/` are preserved.

### Rex

Home Manager links `configs/rex.lua` directly to `~/.config/rex/init.lua`. Run `rex config reload` after editing the shortcuts. If `~/.config/rex/init.lua` is an existing regular file, move it aside before applying Home Manager and copy any custom settings you want to keep into `configs/rex.lua`. The Mac client stores appearance and input settings separately from the Lua config:

1. In **Settings → Interface → Appearance**, set **Color scheme** to **Dark**. Under **Settings → Themes → Import Theme**, import `~/.config/rex/themes/catppuccin-macchiato.conf`. Home Manager supplies the upstream Catppuccin Ghostty palette for the configured flavor; Rex supports that format directly. Import it again if the upstream colors change.
2. Under **Settings → Terminal → Typography**, select **MonaspiceNe Nerd Font** at **15 pt**. Turn on **Ligatures** under **Advanced Font Settings**. Under **Keyboard**, set **Option key** to send Alt on the left only. Under **Cursor**, set **Blink speed** to **Normal**.
3. Under **Settings → General → Startup**, enable **Show a window when Rex opens**. For finish notifications without shell alerts, turn off **Terminal notifications** and **Play sounds**, then enable system notifications for **Done** under **Notifications → Program Activity**.

Pi has native program status and session resume support in Rex; it does not need an extension. Use **Notifications → Program Activity** to control Pi’s tab indicators and alerts.

The Brewfile installs [Leaf](https://github.com/DeepanshuMishraa/leaf). After applying Home Manager, run `leaf rex install` if you want its command-palette actions. Leaf writes a managed block directly to `configs/rex.lua` through the symlink. That block includes absolute paths and can change as you open documents. Run `leaf rex install` on each Mac that uses the palette actions to generate paths for that machine.

For Cmd-click Markdown previews beside the current Rex pane, run `leaf rex links on`. This does not require the palette actions. It makes Leaf the macOS default Markdown opener; `leaf rex links off` restores your previous default.

If replacing Otty on an existing machine, run these commands from another terminal. Install Rex and apply Home Manager before removing Otty:

```bash
brew install --cask rex-app
home-manager switch --flake "path:$HOME/dotfiles"
```

Open Rex and reload Hammerspoon’s config. Once Hyper+T opens Rex, quit Otty and remove its Pi extension and app data. Restart any open Pi instances so they unload the extension.

```bash
rm -f "$HOME/.pi/agent/extensions/otty-integration.ts"
brew uninstall --cask --zap otty
```

### On demand

```bash
sys cleanup
```

This removes stale Homebrew artifacts and then optimises the Nix store.

### Command boundaries

- `sys sync` reconciles Nix, mise, and Homebrew.
- `sys sync --apps` reconciles only the Brewfile.
- `sys sync --shell` updates the `agents` input, applies Home Manager, and installs and prunes mise tools.
- `sys update` performs the complete quarterly update.
- `sys update --apps` updates Homebrew, upgrades its packages, and reconciles the Brewfile.
- `sys update --shell` updates every Nix input, applies Home Manager, and installs and upgrades mise tools.
- Both sync and update accept `--shell --apps` together.
- `sys cleanup` reclaims disk space without updating dependencies.

App reconciliation uninstalls Homebrew packages absent from the Brewfile without prompting and removes the local data listed by each removed cask’s zap rules. It does not force installation over conflicts.

To roll back Home Manager without updating inputs:

```bash
home-manager switch --rollback
```

## Common operations

**Add a native CLI tool:** add it to `home.packages` in `home.nix`, or use its Home Manager module in the relevant file under `modules/`, then run `sys sync --shell`.

**Add a global runtime or ecosystem CLI:** edit `programs.mise.globalConfig` in `modules/mise.nix`, then run `sys sync --shell`.

**Add a GUI application:** add a cask to `Brewfile`, then run `sys sync --apps`.

**Add a configuration file:** create it under `configs/`, add an out-of-store link in `home.nix`, then run `sys sync --shell`. Changes to linked files are live immediately, but Home Manager rollback cannot undo those edits.

**Try a tool ephemerally:**

```bash
nix shell nixpkgs#whatever
```

**Inspect Home Manager changes:**

```bash
home-manager generations
nix profile diff-closures --profile ~/.local/state/nix/profiles/home-manager
```

## Ownership boundaries

Native workstation tools such as `bat`, `ripgrep`, `fd`, and `fzf` belong in Nix. Node, pnpm, Python, Ruby, and personal npm CLIs belong in mise. Repository build, test, and runtime tooling belongs in that repository.

Databases, queues, and other stateful development services are not host installs. Repositories own them through platform simulators, disposable remote resources, or project-scoped local services. Worktrunk creates worktrees and runs personal setup hooks; repositories must still work with a plain `git worktree add`.

## Linting and recovery

The repository hook calls the same checks available manually:

```bash
./scripts/lint.sh
```

It checks Nix formatting and evaluation, Bash syntax and ShellCheck, strict JSON, plist validity, and trailing whitespace. Bootstrap configures `core.hooksPath` to `.githooks`.

Useful verification and recovery commands:

```bash
nix eval --no-write-lock-file "path:$HOME/dotfiles#homeConfigurations.\"madeleine.ostoja\".activationPackage.drvPath"
brew bundle check --file=~/dotfiles/Brewfile
home-manager switch --rollback
```
