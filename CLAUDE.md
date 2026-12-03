# Dotfiles

25+ year old Unix dotfiles repo. Home-rolled zsh since ~2000, no frameworks.

## Memory MCP

This repo (and dotfiles-private) have been ingested into the memory MCP knowledge graph. Query the memory graph first before reading files. Use it to answer questions about structure, load order, relationships, and "where stuff is" before falling back to filesystem exploration.

**Critical zsh gotcha:** `setopt vi` in options.zsh resets all keybindings, so every file that binds keys must be sourced after options.zsh. Core keybindings go in keys.zsh. Plugin keybindings go in plugins.zsh, after `antidote load` (some bindings can only be made once the plugin manager has loaded).

**Distro file contract:** Each distro file (darwin.zsh, linux.zsh, etc.) must set `$ANTIDOTE_ZSH` to the platform-specific path of antidote's `antidote.zsh`. This is required by plugins.zsh.

## User Preferences

- Colorblind - don't suggest syntax highlighting
- Home row keyboard ergonomics - avoid Ctrl combos, no arrow key suggestions
- Prefers lightweight, cross-platform, old-school Unix tools over modern replacements (e.g., find over fd, grep over ripgrep)
- Prefers C tooling over Rust/go
- No Python tooling directly on the Mac: Python's packaging is a mess, so Python tools run in Docker (e.g. `files/bin/mnamer` wraps the official image). Never `pip install` into Homebrew's Python. Homebrew formulae that happen to use Python (yt-dlp, awscli, tvnamer) are fine, since they bundle their own dependencies.  (Even then, still prefer docker)
- No shell frameworks (oh-my-zsh, prezto, etc.)
- Keep FreeBSD scripts in attic as historical artifacts
- Don't add navigation aliases (.., ..., -)
- SSH config is local-only (not in repo) for security

## Brew

- macOS support is Apple Silicon only (Intel support removed 2026-12): hardcode `/opt/homebrew`, no chip detection.
- `Brewfile.basic` - core packages needed everywhere
- `Brewfile.home` - additional packages for home machine
- install_homebrew.sh installs basic, prints message about home
