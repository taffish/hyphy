#!/bin/sh
set -eu
smoke_root=/opt/hyphy/share/taffish-smoke
stage=${1:-}
case "$stage" in identity|identity-serial|help|hbl|slac|compressed|mpi|aicc|fubar) ;; *)
  echo 'usage: hyphy-smoke {identity|identity-serial|help|hbl|slac|compressed|mpi|aicc|fubar}' >&2; exit 64;; esac
smoke_tmp=$(mktemp -d /tmp/taffish-hyphy.XXXXXXXX)
finish() {
  rc=$?
  if [ "$rc" -ne 0 ]; then
    printf 'FAIL stage=%s exit=%s\n' "$stage" "$rc" >&2
    for log in "$smoke_tmp"/*.log; do [ ! -f "$log" ] || tail -n 80 "$log" >&2; done
  fi
  rm -rf "$smoke_tmp"
  exit "$rc"
}
trap finish EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
cd "$smoke_tmp"
export OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1
case "$stage" in
  identity|identity-serial)
    commands='hyphy HYPHYMP HYPHYMPI'
    if [ "$stage" = identity-serial ]; then commands='hyphy HYPHYMP'; fi
    for command in $commands; do
      test "$(command -v "$command")" = "/opt/hyphy/bin/$command"
      "$command" --version >"$command.log" 2>&1
      case "$command" in HYPHYMPI) flavor=MPI ;; *) flavor=MP ;; esac
      test "$(wc -l < "$command.log")" -eq 1
      # Match the exact version/flavor while allowing upstream SIMD/zlib details.
      grep -Ex "HYPHY 2\\.5\\.104\\(${flavor}\\) for Linux on $(uname -m)([[:space:]].*)?" "$command.log"
    done
    grep -Fx 'upstream_commit=8756090f34916767d1c1f743cdd38a0adfc1a78e' /opt/hyphy/share/doc/taffish/source.txt
    test -f /opt/hyphy/share/hyphy/TemplateBatchFiles/files.lst
    ;;
  help)
    hyphy --help >help.log 2>&1
    for marker in 'CPU=integer' MEME BUSTED GARD SUPPRESS_STATUS_UPDATES; do grep -Fq "$marker" help.log; done
    hyphy CPU=1 slac --help >slac-help.log 2>&1
    grep -Fq 'alignment [required]' slac-help.log
    ;;
  hbl|aicc)
    if [ "$stage" = hbl ]; then script=language; marker=TAFFISH_HYPHY_HBL_OK;
    else script=aicc; marker=TAFFISH_HYPHY_AICC_OK; fi
    hyphy CPU=1 "$smoke_root/$script.bf" >run.log 2>&1
    grep -Fx "$marker" run.log
    ;;
  slac|compressed)
    source=cd2-reduced.fna
    if [ "$stage" = compressed ]; then source=$source.gz; fi
    cp "$smoke_root/$source" "$source"
    hyphy CPU=1 ENV=RANDOM_SEED=123 slac --alignment "$source" \
      --branches All --samples 0 --output result.json >run.log 2>&1
    test -s result.json
    grep -Fq 'SLAC' result.json
    grep -Fq 'Single Likelihood Ancestor Counting' run.log
    ;;
  mpi)
    mpirun -np 2 HYPHYMPI CPU=1 "$smoke_root/mpi.bf" >run.log 2>&1
    grep -Fx TAFFISH_HYPHY_MPI_OK run.log
    ;;
  fubar)
    # Preserve upstream assertions and use a fresh writable fixture per run.
    for threads in 1 2 4 0; do
      cp -R "$smoke_root/fubar" "fubar-$threads"
      OMP_NUM_THREADS=4 hyphy CPU=4 "ENV=NUMBER_THREADS=$threads;" "fubar-$threads/FUBAR-phase1.wbf" >"fubar-$threads.log" 2>&1
      test -s "fubar-$threads/data/FUBAR-phase1.fas.FUBAR.json"
    done
    ;;
esac
printf 'PASS %s\n' "$stage"
