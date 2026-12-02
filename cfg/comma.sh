flake="nixpkgs"; shell=0

if [ "$1" = "-s" ]; then shell=1; shift
elif [ "$1" = "-F" ]; then shift; flake="$1"; shift
fi

if [ $shell -gt 0 ]; then
  for p; do set -- "$@" "$flake#$p"; shift; done
  nix shell $@
else prog="$1"; shift
  nix shell "$flake#$prog" --command $prog $@
fi
