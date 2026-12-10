{
  lib,
  stdenv,
  mkShell,
  python313,
  uv,
  ruff,
  basedpyright,
  zlib,
}:
let
  python = python313;
in
mkShell {
  packages = [
    python
    uv
    ruff
    basedpyright
  ];

  env = {
    UV_PYTHON = "${python}/bin/python";
    UV_PYTHON_DOWNLOADS = "never";
  }
  // lib.optionalAttrs stdenv.hostPlatform.isLinux {
    LD_LIBRARY_PATH = lib.makeLibraryPath [
      stdenv.cc.cc.lib
      zlib
    ];
  };
}
