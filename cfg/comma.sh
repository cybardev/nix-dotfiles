if [ "$1" = "-s" ]; then
  shift
  nix-shell -p $@
elif [ "$1" = "-F" ]; then
  shift; nixpkgs="$1"
  shift; prog="$1"; shift
  nix shell "$nixpkgs#$prog" --command $prog $@
else
  prog="$1"; shift
  nix-shell -p $prog --run "$prog $@"
fi
