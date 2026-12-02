flake="nixpkgs"; shell=""

while [ $# -gt 0 ]; do
  case "$1" in
    -s) shell=1; shift ;;
    -F) flake="$2"; shift 2 ;;
     *) break ;;
  esac
done

if [ -n "$shell" ]; then
  for p; do set -- "$@" "$flake#$p"; shift; done
  nix shell $@
else
  prog="$1"; shift
  nix shell "$flake#$prog" -c $prog $@
fi
