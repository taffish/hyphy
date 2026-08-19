#!/bin/sh
set -eu

smoke_root=/opt/hyphy/share/taffish-smoke

case "${1:-}" in
  identity)
    test "$(command -v hyphy)" = /opt/hyphy/bin/hyphy
    test "$(command -v HYPHYMP)" = /opt/hyphy/bin/HYPHYMP
    test "$(command -v HYPHYMPI)" = /opt/hyphy/bin/HYPHYMPI
    hyphy --version | grep -F 'HYPHY 2.5.101'
    HYPHYMP --version | grep -F 'HYPHY 2.5.101'
    HYPHYMPI --version | grep -F 'HYPHY 2.5.101'
    grep -F 'upstream_commit=646e16eb4243e5e5588ac340483fcb987552751d' \
      /opt/hyphy/share/doc/taffish/source.txt
    test -f /opt/hyphy/share/hyphy/TemplateBatchFiles/files.lst
    ;;
  help)
    output="$(hyphy --help)"
    printf '%s\n' "$output" | grep -F 'CPU=integer'
    printf '%s\n' "$output" | grep -F 'MEME'
    printf '%s\n' "$output" | grep -F 'BUSTED'
    printf '%s\n' "$output" | grep -F 'GARD'
    hyphy slac --help | grep -F 'alignment [required]'
    ;;
  hbl)
    output="$(hyphy "$smoke_root/language.bf")"
    printf '%s\n' "$output" | grep -F 'TAFFISH_HYPHY_HBL_OK'
    ;;
  slac)
    smoke_tmp="$(mktemp -d /tmp/taffish-hyphy-slac.XXXXXX)"
    trap 'rm -rf "$smoke_tmp"' EXIT HUP INT TERM
    hyphy CPU=1 slac \
      --alignment "$smoke_root/cd2-reduced.fna" \
      --branches All \
      --samples 0 \
      --output "$smoke_tmp/slac.json" \
      > "$smoke_tmp/stdout.txt"
    test -s "$smoke_tmp/slac.json"
    grep -F 'SLAC' "$smoke_tmp/slac.json"
    grep -F 'Single Likelihood Ancestor Counting' "$smoke_tmp/stdout.txt"
    ;;
  compressed)
    smoke_tmp="$(mktemp -d /tmp/taffish-hyphy-gzip.XXXXXX)"
    trap 'rm -rf "$smoke_tmp"' EXIT HUP INT TERM
    hyphy CPU=1 slac \
      --alignment "$smoke_root/cd2-reduced.fna.gz" \
      --branches All \
      --samples 0 \
      --output "$smoke_tmp/slac-gzip.json" \
      > "$smoke_tmp/stdout.txt"
    test -s "$smoke_tmp/slac-gzip.json"
    grep -F 'SLAC' "$smoke_tmp/slac-gzip.json"
    ;;
  mpi)
    smoke_tmp="$(mktemp -d /tmp/taffish-hyphy-mpi.XXXXXX)"
    trap 'rm -rf "$smoke_tmp"' EXIT HUP INT TERM
    mpirun -np 2 HYPHYMPI "$smoke_root/mpi.bf" \
      > "$smoke_tmp/stdout.txt" 2> "$smoke_tmp/stderr.txt"
    grep -F 'TAFFISH_HYPHY_MPI_OK' "$smoke_tmp/stdout.txt"
    ;;
  *)
    echo "usage: hyphy-smoke {identity|help|hbl|slac|compressed|mpi}" >&2
    exit 64
    ;;
esac
