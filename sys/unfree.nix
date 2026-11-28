{ lib, ... }:
pkg:
builtins.elem (lib.getName pkg) [
  "vscode-extension-ms-vscode-remote-remote-containers"
  "vscode-extension-ms-dotnettools-csdevkit"
  "vscode-extension-ms-dotnettools-csharp"
  "brcm-firmware-sonoma-zstd"
  "signal-desktop-bin"
  "brcm-firmware"
  "lunarclient"
  "freej2me"
  "aseprite"
  "zsh-abbr"
  "lmstudio"
  "raycast"
  "cursor"
  "vscode"
  "zoom"
  "rar"
]
