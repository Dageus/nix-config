{
  mkShell,
  go,
  gopls,
  gotools,
  golangci-lint,
  delve,
}:
mkShell {
  packages = [
    go
    gopls
    gotools
    golangci-lint
    delve
  ];
}
