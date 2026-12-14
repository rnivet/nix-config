# Nix Configuration Repository

## Build/Test Commands

### Nix Darwin (macOS)
- Build: `darwin-rebuild build --flake .#<hostname>`
- Switch: `darwin-rebuild switch --flake ~/.config/nix`
- Test: `darwin-rebuild test --flake .#<hostname>`

### Home Manager (Linux)
- Switch: `home-manager switch -b before-home-manager`
- Build: `home-manager build`
- Test: `home-manager check`

### General
- Update flakes: `nix flake update`
- Check configuration: `nix flake check`

## Secrets Management

This configuration uses **ragenix** (not agenix) for managing secrets with age encryption.

## Package Sources

- macOS GUI apps (`.app` bundles) go in Homebrew casks (`homebrew.casks` in `darwin.nix` for all hosts, `homebrew_extras.casks` in `hosts/*.nix` for one host); Home Manager modules may still manage their config with `package = null`
- Prefer nixpkgs for all other packages (`home.packages` via a `programs/*.nix` module, or `environment.systemPackages`)
- Use Homebrew (`homebrew_extras` in `hosts/*.nix`) only as a fallback when a package is not available in nixpkgs or doesn't build on darwin

## Code Style Guidelines

### Nix Files
- Use 2-space indentation
- Follow functional programming patterns
- Import modules at top of files
- Use descriptive attribute names
- Keep expressions pure and composable
- Use `lib.mkIf` for conditional configuration
- Separate concerns with modules (roles/, programs/, hosts/)

### Lua/Neovim Config
- 2-space indentation (as per nvim options.lua:29)
- Use `local opt = vim.opt` pattern
- Prefer vim.opt over vim.o for options
- Use lazy.nvim for plugin management
- Keep plugin configs in separate files under plugins/

### General
- Use meaningful commit messages
- Test configurations before switching
- Keep host-specific configs in hosts/ directory
- Use roles/ for reusable configuration modules
