#!/bin/sh
set -eu
smoke_root=/opt/hyphy/share/taffish-smoke
stage=${1:-}
case "$stage" in identity|help|hbl|slac|compressed|mpi|aicc) ;; *)
  echo 'usage: hyphy-smoke {identity|help|hbl|slac|compressed|mpi|aicc}' >&2; exit 64;; esac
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
  identity)
    for command in hyphy HYPHYMP HYPHYMPI; do
      test "$(command -v "$command")" = "/opt/hyphy/bin/$command"
      "$command" --version >"$command.log" 2>&1
      grep -E '^HYPHY 2\.5\.103\((MP|MPI)\) for Linux on ' "$command.log"
    done
    grep -Fx 'upstream_commit=1ac8cf4e82efff0d0de09c1ad822b775d0191c7a' /opt/hyphy/share/doc/taffish/source.txt
    test -f /opt/hyphy/share/hyphy/TemplateBatchFiles/files.lst
    ;;
  help)
    hyphy --help >help.log 2>&1
    for marker in 'CPU=integer' MEME BUSTED GARD; do grep -Fq "$marker" help.log; done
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
esac
printf 'PASS %s\n' "$stage"
