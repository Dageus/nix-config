{
  # Project skeletons: `nix flake init -t self#<name>` (see docs/FLAKE-TEMPLATES.md).
  # Files must be git-tracked, or nix won't see them.
  flake.templates = rec {
    rust = {
      path = ./rust;
      description = "Rust project: package, dev shell, .envrc";
      welcomeText = ''
        # Rust project created

        - `cargo init` if there's no Cargo.toml yet
        - `cargo generate-lockfile` so `nix build` has a Cargo.lock
        - `git add flake.nix .envrc` (nix only sees tracked files), then `direnv allow`
      '';
    };

    python = {
      path = ./python;
      description = "Python project: Python + uv dev shell, .envrc";
      welcomeText = ''
        # Python project created

        - `git add flake.nix .envrc` (nix only sees tracked files), then `direnv allow`
        - `uv init` if there's no pyproject.toml yet
        - `uv add <package>` for dependencies, `uv sync` to install them into .venv
      '';
    };

    go = {
      path = ./go;
      description = "Go project: package, dev shell, .envrc";
      welcomeText = ''
        # Go project created

        - `git add flake.nix .envrc` (nix only sees tracked files), then `direnv allow`
        - `go mod init <module path>` if there's no go.mod yet
        - set `pname` in flake.nix; after adding dependencies, set `vendorHash` (see the comment there)
      '';
    };

    default = rust;
  };
}
