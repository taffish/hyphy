hyphy 2.5.101-r1

Purpose:
  Run HyPhy evolutionary hypothesis tests, standard selection and
  recombination analyses, or custom HyPhy Batch Language (HBL) programs.

Usage:
  taf-hyphy -- --help
  taf-hyphy -- --version
  taf-hyphy hyphy ANALYSIS [options]
  taf-hyphy hyphy FILE.bf [arguments]
  taf-hyphy mpirun -np N HYPHYMPI ANALYSIS [options]

Common workflows:
  Inspect one standard analysis:
    taf-hyphy hyphy slac --help
    taf-hyphy hyphy meme --help

  Run an OpenMP analysis:
    taf-hyphy hyphy CPU=8 slac --alignment coding.nex \
      --branches All --output coding.SLAC.json

  Run a custom HBL program:
    taf-hyphy hyphy analysis.bf argument1 "argument 2"

  Run an MPI analysis:
    taf-hyphy mpirun -np 4 HYPHYMPI gard \
      --alignment alignment.nex --output alignment.GARD.json

  Start the interactive upstream selector:
    taf-hyphy -- -i

Packaged commands:
  hyphy      OpenMP-enabled default CLI and HBL interpreter.
  HYPHYMP    Upstream-compatible alias for hyphy.
  HYPHYMPI   MPI-enabled HyPhy executable.
  mpirun     Open MPI launcher for HYPHYMPI.

Analysis discovery and help:
  taf-hyphy -- --help
  taf-hyphy hyphy ANALYSIS --help
  taf-hyphy -- --version

Inputs:
  Alignment   FASTA, NEXUS, PHYLIP, or MEGA sequence alignment.
  Tree        Newick tree, embedded or supplied with --tree when supported.
  HBL file    Custom analysis using packaged or user HBL libraries.
  JSON        Method-specific prior result, fit, or visualization result.

Key outputs:
  *.json      Structured standard-analysis result from --output.
  Other files Method-specific fits, snapshots, trees, and tables.
  stdout      Analysis banner, progress, summaries, and diagnostics.

Platform and resources:
  Native linux/amd64 and linux/arm64 images are provided.
  Set CPU=N for OpenMP thread limits. MPI uses one HYPHYMPI process per rank.
  Runtime and memory depend on taxa, sites, models, partitions, and sampling.
  The complete standard library is in /opt/hyphy/share/hyphy.

Boundaries:
  Use "taf-hyphy hyphy ANALYSIS ..."; a bare analysis name is treated as an
  executable by TAFFISH command mode.
  Inputs must already be aligned and trees prepared; no aligner is bundled.
  The old desktop GUIs are unsupported and not packaged.
  Datamonkey and HyPhy Vision are separate online services, not local commands.
  The alternative WebAssembly/browser bundle is not part of this native app.
  No libhyphy shared library or Python/R language binding is packaged.
  HBL GetURL exists but upstream disables TLS verification; prefer verified
  external downloads and local input files.
  Production scientific validity is outside the package smoke-test boundary.

Detailed documentation:
  https://github.com/taffish/hyphy
  https://www.hyphy.org/getting-started/
  https://hyphy.org/tutorials/CLI-tutorial/

Wrapper options:
  taf-hyphy --help       Show this TAFFISH help.
  taf-hyphy --version    Show TAFFISH wrapper version.
  taf-hyphy --compile    Print generated wrapper shell code.
  taf-hyphy -- --help    Pass --help to the default hyphy command.

Notes:
  Codon analyses require in-frame data, a matching genetic code, valid stops,
  and tree tip names that exactly match alignment sequence names.
