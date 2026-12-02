{ pkgs, ... }:
{
  home.packages = [
    (pkgs.runCommand "comma" { } ''
      install -Dm755 ${../cfg/comma.sh} $out/bin/,
    '')
  ];
}
