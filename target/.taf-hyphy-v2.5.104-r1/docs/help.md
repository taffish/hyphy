hyphy 2.5.104-r1

Purpose:
  Run evolutionary hypothesis tests, selection/recombination analyses,
  or custom HyPhy Batch Language (HBL) programs on prepared data.

Usage:
  taf-hyphy -- --help
  taf-hyphy -- --version
  taf-hyphy hyphy ANALYSIS [options]
  taf-hyphy hyphy FILE.bf [arguments]

Common workflows:
  Find the required inputs for a method:
    taf-hyphy hyphy slac --help
    taf-hyphy hyphy meme --help

  Run SLAC on a codon alignment with an embedded tree:
    taf-hyphy hyphy CPU=8 ENV=RANDOM_SEED=123 slac \
      --alignment coding.nex --branches All --output coding.SLAC.json

  Run a custom HBL program or open the interactive selector:
    taf-hyphy hyphy analysis.bf
    taf-hyphy -- -i

  Run two local MPI ranks with one thread per rank:
    TAFFISH_CONTAINER_BACKEND=docker taf-hyphy mpirun -np 2 HYPHYMPI \
      CPU=1 gard --alignment alignment.nex --output docker.GARD.json
    TAFFISH_CONTAINER_BACKEND=podman taf-hyphy mpirun -np 2 HYPHYMPI \
      CPU=1 gard --alignment alignment.nex --output podman.GARD.json
    TAFFISH_CONTAINER_BACKEND=apptainer taf-hyphy mpirun -np 2 HYPHYMPI \
      CPU=1 gard --alignment alignment.nex --output apptainer.GARD.json

Commands:
  hyphy / HYPHYMP  OpenMP CLI and HBL interpreter (same executable).
  HYPHYMPI        MPI executable; launch through mpirun.
  hyphy ANALYSIS --help lists required and conditional method arguments.

Inputs and outputs:
  Alignments: FASTA, NEXUS, PHYLIP or MEGA; requirements vary by method.
  Trees: matching Newick tip names, embedded or --tree when supported.
  Codon methods: in-frame alignment, correct genetic code, valid stop codons.
  HBL: local programs; prior JSON/fits may be method-specific inputs.
  --output normally writes result JSON; methods may add fits, trees or tables.
  Use a new writable work directory, keep inputs backed up and set output paths.
  The wrapper shares this directory; methods may overwrite outputs or write
  adjacent sidecars. Move working copies of inputs here when necessary.

Resources and runtime:
  Native linux/amd64 and linux/arm64; Docker or Podman on macOS.
  Apptainer needs matching native Linux and site-permitted user namespaces.
  Standard analyses/models/genetic codes are bundled, readable and offline:
    /opt/hyphy/share/hyphy
  No external database/model download is needed for these analyses.
  A complete custom library under the working directory can be selected with:
    taf-hyphy hyphy LIBPATH=./my-library analysis.bf
  Limit OpenMP with CPU=N; MPI starts N separate processes, with memory per rank.
  CPU is a thread limit; automatic tuning may select fewer threads.
  Record thread/seed settings for repeated runs; rounding can vary.
  For fixed threads see ENV=NUMBER_THREADS examples in the README.
  Multi-node MPI is not validated; use a site-tested installation instead.

Troubleshooting:
  "slac: not found": use taf-hyphy hyphy slac, not taf-hyphy slac.
  Unexpected prompts: inspect ANALYSIS --help and supply all required options.
  Data errors: check codon frame, tip names, genetic code and branch labels.
  For paths containing spaces, preserve literal quotes through command mode:
    taf-hyphy hyphy "'analysis folder/analysis.bf'"
  HBL GetURL disables upstream TLS verification: fetch and verify inputs
  externally, then pass local files. Do not use it for trusted downloads.
  No local desktop GUI is supplied. Online Datamonkey/HyPhy Vision are
  separate services; consider data privacy before uploading inputs/results.

Wrapper options:
  --help       This usage help.
  --version    Wrapper version; use -- --version for HyPhy itself.
  --compile    Show generated wrapper shell.
  --           Pass option-leading arguments to the default hyphy command.

Further help:
  https://github.com/taffish/hyphy
  https://www.hyphy.org/getting-started/
  https://hyphy.org/tutorials/CLI-tutorial/
