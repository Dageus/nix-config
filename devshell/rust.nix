{
  mkShell,
  rustPlatform,
  cargo,
  rustc,
  clippy,
  rustfmt,
  rust-analyzer,
  cargo-nextest,
  cargo-edit,
  pkg-config,
  openssl,
}:
mkShell {
  nativeBuildInputs = [
    cargo
    rustc
    clippy
    rustfmt
    rust-analyzer
    cargo-nextest
    cargo-edit
    pkg-config
  ];

  buildInputs = [ openssl ];

  env.RUST_SRC_PATH = "${rustPlatform.rustLibSrc}";
}
