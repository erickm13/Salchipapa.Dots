<a id="readme-top"></a>

<div align="center">

[![CI][ci-shield]][ci-url]
[![Stars][stars-shield]][stars-url]
[![Last commit][commit-shield]][commit-url]
[![License][license-shield]][license-url]

<a href="https://github.com/erickm13/Salchipapa.Dots">
  <img src="images/logo.gif" alt="Salchipapa" width="96" height="96">
</a>

<h3 align="center">Salchipapa.Dots</h3>

<p align="center">
  A fast, minimal terminal setup for Linux and WSL2, installed with one interactive script.
  <br />
  <a href="#installation"><strong>Install »</strong></a>
  <br />
  <br />
  <a href="#screenshots">Screenshots</a>
  &middot;
  <a href="https://github.com/erickm13/Salchipapa-Shell">Desktop (Salchipapa-Shell)</a>
  &middot;
  <a href="https://github.com/erickm13/Salchipapa.Dots/issues/new?labels=bug">Report a bug</a>
</p>
</div>

<details>
  <summary>Table of Contents</summary>
  <ol>
    <li>
      <a href="#about-the-project">About The Project</a>
      <ul>
        <li><a href="#screenshots">Screenshots</a></li>
        <li><a href="#built-with">Built With</a></li>
      </ul>
    </li>
    <li>
      <a href="#getting-started">Getting Started</a>
      <ul>
        <li><a href="#prerequisites">Prerequisites</a></li>
        <li><a href="#installation">Installation</a></li>
        <li><a href="#manual-installation">Manual Installation</a></li>
        <li><a href="#fonts">Fonts</a></li>
      </ul>
    </li>
    <li><a href="#usage">Usage</a></li>
    <li><a href="#repository-structure">Repository Structure</a></li>
    <li><a href="#tests">Tests</a></li>
    <li><a href="#star-history">Star History</a></li>
    <li><a href="#contributing">Contributing</a></li>
    <li><a href="#license">License</a></li>
    <li><a href="#acknowledgments">Acknowledgments</a></li>
  </ol>
</details>

---

## About The Project

**Salchipapa.Dots** sets up a complete development environment in the terminal: shell, editor,
multiplexer, terminal emulator and a curated set of CLI tools. It runs on Debian/Ubuntu, Arch Linux
and WSL2, and it works on its own. On Arch with
[Salchipapa-Shell](https://github.com/erickm13/Salchipapa-Shell) it also follows the desktop theme live.

| Tool        | Options                                    |
| ----------- | ------------------------------------------ |
| Shell       | Fish, Zsh                                  |
| Multiplexer | Herdr, Zellij, Tmux                        |
| Editor      | Neovim (LazyVim)                           |
| Terminal    | Kitty, Foot, Ghostty, Alacritty, WezTerm   |
| Prompt      | Starship                                   |
| CLI tools   | zoxide, atuin, fzf, carapace, fd, eza, bat, lazygit, delta, yazi |
| AI agents   | Claude Code, Codex, opencode, Copilot CLI, Gemini CLI (you pick) |

### Screenshots

<p align="center">
  <img src="images/nvimSetup.png" width="48%" alt="Neovim">
  <img src="images/nvimSetupAlacritty.png" width="48%" alt="Neovim in Alacritty">
  <br>
  <img src="images/terminal.png" width="48%" alt="Terminal">
</p>

### Built With

* [![Neovim][neovim-shield]][neovim-url]
* [![Fish][fish-shield]][fish-url]
* [![Lua][lua-shield]][lua-url]
* [![Bash][bash-shield]][bash-url]
* [![Python][python-shield]][python-url]
* [![Homebrew][homebrew-shield]][homebrew-url]

<p align="right">(<a href="#readme-top">back to top</a>)</p>

---

## Getting Started

There are three ways to install: the **Homebrew tap** (easiest), the **install script**, or a
**manual setup**.

### Prerequisites

- Linux (Debian-based or Arch Linux) or WSL2
- `sudo` privileges
- A [Nerd Font](https://www.nerdfonts.com/font-downloads) in your terminal. This setup uses
  **IosevkaTerm Nerd Font** (see [Fonts](#fonts)).

### Installation

#### Homebrew (recommended)

The dotfiles are packaged as a Homebrew formula in [erickm13/homebrew-tap](https://github.com/erickm13/homebrew-tap):

```bash
brew tap erickm13/tap
brew install salchipapa-dots
sudo salchipapa-dots
```

The formula is updated automatically on every release by GitHub Actions.

#### Install script

```bash
git clone https://github.com/erickm13/Salchipapa.Dots.git
cd Salchipapa.Dots
chmod +x install.sh
./install.sh
```

The interactive menu's **Install** option does the complete setup: packages, shell, Neovim,
multiplexer, symlinks and Lazy sync. It needs `sudo` to install packages.

The installer detects the distro automatically:

- **Debian/Ubuntu** → `apt` for system packages and **Homebrew** for the tools.
- **Arch Linux** → `pacman` for everything (no Homebrew), `yay` is installed from the AUR,
  and `carapace` comes from its GitHub release. Run it as your normal user, not as root
  (`makepkg` refuses to build as root).
- **WSL** (either distro) → extra WSL-only setup: installs `mpv` and `yt-dlp` on Windows with
  `winget` (GPU decoding / 4K), `win32yank` for the Neovim clipboard, `wslu` (`wslview`), a kitty
  wrapper that renders through D3D12, and a `mpv` wrapper in /usr/local/bin so every `mpv` call
  (yt-x, yazi, terminal) uses the Windows mpv, translating Linux file paths.
  Choosing **Wezterm** as the terminal on WSL installs WezTerm **on Windows** (native, much
  smoother than a Linux terminal through WSLg), the IosevkaTerm Nerd Font for Windows if missing,
  and copies the config to the Windows home pointing at the current distro.

Every step reports its result: **✔** done (or already there), **⚠** skipped, **✖** failed with the
reason. A failed step doesn't stop the install: each section says if something failed, and the final
summary lists every failed step and the log (`~/.cache/salchipapa-dots/install-*.log`). If something
unexpected still stops it, it prints the command and line that failed and the log path.

Optional prompts during the install:

- **AI agents & dev CLIs** (pick several, e.g. `1 3 4`, `a` = all): Claude Code (native installer),
  Codex and opencode (pacman on Arch, npm elsewhere), Copilot CLI, Gemini CLI, Angular CLI.
  The npm ones are installed with **mise** (`mise use -g npm:<pkg>`), as your user and without sudo,
  so upgrading Node doesn't lose them.
- **Configs to link** (pick several): Neovim (+ Lazy sync), Starship, Fastfetch, Atuin (history on
  Ctrl+R/Up, per-directory Up, secret filter), Yazi (file manager), Claude Code hooks.
  Each one **replaces** the existing config, so leave out what your desktop already manages
  (e.g. caelestia's starship and fastfetch).
- **Extras** (pick several): spotify_player and yt-x (package + config; yt-x also brings mpv and yt-dlp),
  and typioca (typing test like Monkeytype; AUR on Arch, Homebrew on Debian).
- **Git & GitHub** → log in with the GitHub CLI (browser + one-time code) or with a token
  (it goes straight to `gh`, never to the log), set your git name/email (empty = taken from your
  GitHub account) and `gh auth setup-git`. Runs before the vault clone, so a private vault works.
- **Spotify** (only if you picked spotify_player) → the `client_id` of your own Spotify app, saved in
  `~/.config/salchipapa-dots/spotify-client-id` (outside the repo; `spotify_player` reads it with
  `client_id_command`).
- **Obsidian vault** → your vault repo URL. It becomes the shared memory of Claude Code, Codex,
  opencode and Copilot CLI (see [`SalchipapaObsidian`](SalchipapaObsidian/README.md)); an empty
  vault gets the PARA structure and templates.

### Manual Installation

Follow these steps (Debian/Ubuntu with Zsh) if you prefer a manual setup or the installer fails.

1. **Update your system**

   ```bash
   sudo apt update && sudo apt upgrade
   sudo apt install build-essential curl git ca-certificates
   ```

2. **Install Homebrew and set up your PATH**

   ```bash
   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
   echo >> ~/.bashrc
   echo 'eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"' >> ~/.bashrc
   eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
   ```

3. **Install dependencies**

   ```bash
   brew install gcc nvim zsh zsh-autocomplete zsh-syntax-highlighting zsh-autosuggestions carapace fzf zoxide atuin zellij fd eza bat mise
   ```

4. **Install Node.js and CLI tools**

   ```bash
   mise use -g node@lts
   mise use -g npm:@google/gemini-cli npm:@angular/cli
   echo 'eval "$(mise activate zsh)"' >> ~/.zshrc   # fish: `mise activate fish | source` (already in SalchipapaFish)
   ```

5. **Set Zsh as your default shell**

   ```bash
   echo "/home/linuxbrew/.linuxbrew/bin/zsh" | sudo tee -a /etc/shells
   chsh -s /home/linuxbrew/.linuxbrew/bin/zsh $USER
   ```

6. **Link the Zsh configuration**

   ```bash
   rm -f ~/.zshrc
   ln -s ~/Salchipapa.Dots/SalchipapaZsh/.zshrc ~/.zshrc
   source ~/.zshrc
   ```

7. **Install Oh My Zsh** (when asked to overwrite `.zshrc`, choose **No**, then `source ~/.zshrc`)

   ```bash
   sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
   ```

8. **Link Zellij and Neovim**

   ```bash
   mkdir -p ~/.config
   ln -s ~/Salchipapa.Dots/SalchipapaZellij/zellij/ ~/.config/zellij
   ln -s ~/Salchipapa.Dots/SalchipapaNvim/nvim/ ~/.config/nvim
   ```

9. **Sync Neovim plugins**

   ```bash
   nvim --headless "+Lazy! sync" +qa
   ```

### Fonts

This setup is designed for **IosevkaTerm Nerd Font**, which provides the icons and glyphs used by
Neovim, the multiplexers and Starship.

1. Download **IosevkaTerm** from [nerdfonts.com/font-downloads](https://www.nerdfonts.com/font-downloads)
2. Install it on your system (on WSL2, install it on **Windows**, since that's where your terminal renders)
3. Set it as the font in your terminal emulator

**Foot** is the exception: its config uses **PlemolJP Console NF** (IBM Plex Mono + IBM Plex Sans JP,
with Nerd Font icons) in the *Text* weight, falling back to **JetBrains Mono Nerd Font**. On Arch,
choosing Foot in the installer installs both (`ttf-plemoljp-bin` from the AUR, via yay, and
`ttf-jetbrains-mono-nerd`).

<p align="right">(<a href="#readme-top">back to top</a>)</p>

---

## Usage

Open a new terminal after installing. In fish, type **`keys`** for a cheat sheet of the commands,
abbreviations, fzf bindings, git and lazygit shortcuts.

**AI agents.** Whatever you picked in the installer (Claude Code, Codex, opencode, Copilot CLI,
Gemini CLI) is on your PATH. Node.js comes from **mise** (`mise use -g node@lts`; per-project versions
from `mise.toml`, `.nvmrc` or `.node-version`). If you linked an Obsidian vault, every agent shares it
as long-term memory.

**Quick check:**

```bash
fish --version && nvim --version | head -1 && starship --version
which claude codex opencode gemini   # the agents you installed
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

---

## Repository Structure

```
Salchipapa.Dots/
├── install.sh              → Installer with interactive menu
├── SalchipapaFish/         → Fish configuration (functions, abbreviations, fzf, prompt)
├── SalchipapaZsh/          → Zsh configuration (plugins, themes, aliases)
├── SalchipapaNvim/         → Neovim setup (LazyVim, plugins, LSP)
├── SalchipapaHerdr/        → Herdr config + keybinding guide (README.md); only config.toml is linked
├── SalchipapaZellij/       → Zellij layouts and configuration
├── SalchipapaTmux/         → Tmux configuration
├── SalchipapaFoot/         → Foot terminal configuration
├── SalchipapaKitty/        → Kitty terminal configuration
├── SalchipapaGhostty/      → Ghostty terminal configuration (themes and shaders)
├── SalchipapaAlacritty/    → Alacritty terminal configuration
├── SalchipapaWezterm/      → WezTerm terminal configuration
├── SalchipapaYazi/         → Yazi file manager (openers, rules, plugins)
├── SalchipapaLazygit/      → Lazygit configuration
├── SalchipapaGit/          → Git aliases, delta, and multi-account SSH scripts
├── SalchipapaFastfetch/    → Fastfetch settings and presets
├── SalchipapaAtuin/        → Atuin (shell history) configuration
├── SalchipapaSpotify/      → spotify_player configuration
├── SalchipapaYtx/          → yt-x (YouTube in the terminal) configuration
├── SalchipapaClaude/       → Claude Code hooks (validation, dangerous-command guard, secret scan)
├── SalchipapaObsidian/     → Obsidian vault as shared memory of the AI agents (auto sync, session welcome, nightly daily note)
├── SalchipapaOpenClaw/     → OpenClaw on a VPS as the vault's manager: capture via Telegram, nightly ingest, queries
├── homebrew-tap/           → Homebrew formula (published in the homebrew-tap repo)
├── tests/                  → check.sh (syntax/lint) and obsidian.sh (agent memory), run by the CI
└── images/                 → Logo and screenshots used in this README
```

Related repos: [erickm13/homebrew-tap](https://github.com/erickm13/homebrew-tap) (the
`salchipapa-dots` formula, auto-updated on each release) and
[erickm13/Salchipapa-Shell](https://github.com/erickm13/Salchipapa-Shell) (the Hyprland desktop).

<p align="right">(<a href="#readme-top">back to top</a>)</p>

---

## Tests

The CI (`.github/workflows/ci.yml`) runs on every push and pull request. Both scripts also run locally:

```bash
bash tests/check.sh     # syntax + lint: bash, shellcheck, fish, python, javascript, json, workflows
bash tests/obsidian.sh  # agent memory (SalchipapaObsidian) in a throwaway HOME: setup, sync, welcome, hooks
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

---

## Star History

<a href="https://www.star-history.com/?repos=erickm13%2FSalchipapa.Dots&type=date&legend=top-left">
 <picture>
   <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/chart?repos=erickm13/Salchipapa.Dots&type=date&theme=dark&legend=top-left&sealed_token=k6OUAdaAcemMHVApavelO-b4-_z7O0x5zoxQ3RM5G3tVG8XYja1bX1bfEesUdUdWEkTOwj-EOUn-pcS9cfxgTpSQnaF5rd0JTWbe7-qORaSmRgs9UVjqhg" />
   <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/chart?repos=erickm13/Salchipapa.Dots&type=date&legend=top-left&sealed_token=k6OUAdaAcemMHVApavelO-b4-_z7O0x5zoxQ3RM5G3tVG8XYja1bX1bfEesUdUdWEkTOwj-EOUn-pcS9cfxgTpSQnaF5rd0JTWbe7-qORaSmRgs9UVjqhg" />
   <img alt="Star History Chart" src="https://api.star-history.com/chart?repos=erickm13/Salchipapa.Dots&type=date&legend=top-left&sealed_token=k6OUAdaAcemMHVApavelO-b4-_z7O0x5zoxQ3RM5G3tVG8XYja1bX1bfEesUdUdWEkTOwj-EOUn-pcS9cfxgTpSQnaF5rd0JTWbe7-qORaSmRgs9UVjqhg" />
 </picture>
</a>

<p align="right">(<a href="#readme-top">back to top</a>)</p>

---

## Contributing

These are my personal dotfiles, but issues and pull requests are welcome. If something breaks on your
distro, [open an issue](https://github.com/erickm13/Salchipapa.Dots/issues/new?labels=bug) with the
install log (`~/.cache/salchipapa-dots/install-*.log`).

---

## License

Distributed under the MIT License. See [`LICENSE`](LICENSE) for more information.

---

## Acknowledgments

```
⠀⠀⠀⠀⠀⠀⠀⠀⣠⣴⣶⡋⠉⠙⠒⢤⡀⠀⠀⠀⠀⠀⢠⠖⠉⠉⠙⠢⡄⠀
⠀⠀⠀⠀⠀⠀⢀⣼⣟⡒⠒⠀⠀⠀⠀⠀⠙⣆⠀⠀⠀⢠⠃⠀⠀⠀⠀⠀⠹⡄
⠀⠀⠀⠀⠀⠀⣼⠷⠖⠀⠀⠀⠀⠀⠀⠀⠀⠘⡆⠀⠀⡇⠀⠀⠀⠀⠀⠀⠀⢷
⠀⠀⠀⠀⠀⠀⣷⡒⠀⠀⢐⣒⣒⡒⠀⣐⣒⣒⣧⠀⠀⡇⠀⢠⢤⢠⡠⠀⠀⢸
⠀⠀⠀⠀⠀⢰⣛⣟⣂⠀⠘⠤⠬⠃⠰⠑⠥⠊⣿⠀⢴⠃⠀⠘⠚⠘⠑⠐⠀⢸
⠀⠀⠀⠀⠀⢸⣿⡿⠤⠀⠀⠀⠀⠀⢀⡆⠀⠀⣿⠀⠀⡇⠀⠀⠀⠀⠀⠀⠀⣸
⠀⠀⠀⠀⠀⠈⠿⣯⡭⠀⠀⠀⠀⢀⣀⠀⠀⠀⡟⠀⠀⢸⠀⠀⠀⠀⠀⠀⢠⠏
⠀⠀⠀⠀⠀⠀⠀⠈⢯⡥⠄⠀⠀⠀⠀⠀⠀⡼⠁⠀⠀⠀⠳⢄⣀⣀⣀⡴⠃⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⢱⡦⣄⣀⣀⣀⣠⠞⠁⠀⠀⠀⠀⠀⠀⠈⠉⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⢀⣤⣾⠛⠃⠀⠀⠀⢹⠳⡶⣤⡤⣄⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⣠⢴⣿⣿⣿⡟⡷⢄⣀⣀⣀⡼⠳⡹⣿⣷⠞⣳⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⢰⡯⠭⠹⡟⠿⠧⠷⣄⣀⣟⠛⣦⠔⠋⠛⠛⠋⠙⡆⠀⠀⠀⠀⠀⠀⠀
⠀⠀⢸⣿⠭⠉⠀⢠⣤⠀⠀⠀⠘⡷⣵⢻⠀⠀⠀⠀⣼⠀⣇⠀⠀⠀⠀⠀⠀⠀
⠀⠀⡇⣿⠍⠁⠀⢸⣗⠂⠀⠀⠀⣧⣿⣼⠀⠀⠀⠀⣯⠀⢸⠀⠀⠀⠀⠀⠀⠀

S A L C H I P A P A   N E O V I M
```

Created by **Salchipapa** · [@erickm13](https://github.com/erickm13)

* [Gentleman.Dots](https://github.com/Gentleman-Programming/Gentleman.Dots) by Gentleman-Programming, the inspiration for this repo
* [craftzdog/dotfiles](https://github.com/craftzdog/dotfiles) for several git and fish ideas
* [LazyVim](https://www.lazyvim.org/), [Starship](https://starship.rs/) and every tool listed above
* [Best-README-Template](https://github.com/othneildrew/Best-README-Template) for this README's layout

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- MARKDOWN LINKS & IMAGES -->
[ci-shield]: https://img.shields.io/github/actions/workflow/status/erickm13/Salchipapa.Dots/ci.yml?branch=main&style=for-the-badge&label=CI
[ci-url]: https://github.com/erickm13/Salchipapa.Dots/actions/workflows/ci.yml
[stars-shield]: https://img.shields.io/github/stars/erickm13/Salchipapa.Dots?style=for-the-badge
[stars-url]: https://github.com/erickm13/Salchipapa.Dots/stargazers
[commit-shield]: https://img.shields.io/github/last-commit/erickm13/Salchipapa.Dots?style=for-the-badge
[commit-url]: https://github.com/erickm13/Salchipapa.Dots/commits/main
[license-shield]: https://img.shields.io/github/license/erickm13/Salchipapa.Dots?style=for-the-badge
[license-url]: https://github.com/erickm13/Salchipapa.Dots/blob/main/LICENSE
[neovim-shield]: https://img.shields.io/badge/Neovim-57A143?style=for-the-badge&logo=neovim&logoColor=white
[neovim-url]: https://neovim.io/
[fish-shield]: https://img.shields.io/badge/Fish-34C534?style=for-the-badge&logo=fishshell&logoColor=white
[fish-url]: https://fishshell.com/
[lua-shield]: https://img.shields.io/badge/Lua-2C2D72?style=for-the-badge&logo=lua&logoColor=white
[lua-url]: https://www.lua.org/
[bash-shield]: https://img.shields.io/badge/Bash-4EAA25?style=for-the-badge&logo=gnubash&logoColor=white
[bash-url]: https://www.gnu.org/software/bash/
[python-shield]: https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white
[python-url]: https://www.python.org/
[homebrew-shield]: https://img.shields.io/badge/Homebrew-FBB040?style=for-the-badge&logo=homebrew&logoColor=black
[homebrew-url]: https://brew.sh/
