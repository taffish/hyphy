# hyphy

`hyphy` packages [HyPhy](https://github.com/veg/hyphy) for TAFFISH.

Package identity:

- name: `hyphy`
- command: `taf-hyphy`
- kind: `tool`
- version: `2.5.101-r1`
- license: Apache-2.0
- upstream: [veg/hyphy](https://github.com/veg/hyphy)
- upstream tag: `2.5.101`
- container image: `ghcr.io/taffish/hyphy:2.5.101-r1`
- runtime identity: `hyphy 2.5.101 for Linux on x86_64/arm64`

## What This App Packages

HyPhy is a programmable platform for evolutionary hypothesis testing with
phylogenies. It supplies standard analyses for site-, branch-, and gene-level
selection, recombination, molecular-clock and model testing, plus the HyPhy
Batch Language (HBL) for custom analyses.

The app exposes upstream `hyphy` without an app-specific argument shim. It is
built from the exact `2.5.101` source archive for native `linux/amd64` and
`linux/arm64`, and includes the complete installed standard analysis library.

## Scope

Supported runtime surfaces are:

- `hyphy`: OpenMP-enabled command-line analyses and direct HBL execution
- `HYPHYMP`: upstream-compatible alias for the same multithreaded executable
- `HYPHYMPI`: MPI-enabled HBL and analyses, launched through `mpirun`
- standard analyses listed by `hyphy --help`, including SLAC, FEL, MEME,
  FUBAR, BUSTED, aBSREL, RELAX, GARD, FADE, PRIME, BGM, and utilities

HyPhy consumes prepared alignments and trees; it does not replace an aligner
or general-purpose tree inference program. The separate `hyphy-analyses`
repository is not bundled, but additional HBL files can be supplied normally.

The current 2.5.101 CMake project builds the Linux CLI/OpenMP and MPI
executables; it does not define the shared-library target mentioned by legacy
upstream README text. Consequently this app does not claim or package
`libhyphy`, Python bindings, or R bindings.

## Container Contents

- `hyphy` and `HYPHYMP`: OpenMP multithreaded HyPhy 2.5.101
- `HYPHYMPI` and `mpirun`: MPI executable and Open MPI launcher
- `/opt/hyphy/share/hyphy/`: complete upstream analyses, models, genetic
  codes, HBL libraries, and small upstream data resources
- OpenBLAS, zlib, libcurl, OpenMP, and Open MPI runtime libraries
- `/opt/hyphy/share/doc/`: upstream license/release notes, pinned source
  provenance, and installed Debian package inventory

No compiler, headers, CMake tree, source checkout, Python, or R runtime is in
the final image.

## Usage

Show the upstream command summary and exact runtime identity:

```sh
taf-hyphy -- --help
taf-hyphy -- --version
```

HyPhy analyses are subcommands of the `hyphy` executable. Use the explicit
executable form so TAFFISH command mode does not interpret `slac` or `meme` as
a separate container executable:

```sh
taf-hyphy hyphy slac --help
taf-hyphy hyphy meme --help
```

Run SLAC on an in-frame codon alignment containing or accompanied by a tree:

```sh
taf-hyphy hyphy CPU=8 slac \
  --alignment coding-alignment.nex \
  --branches All \
  --output coding-alignment.SLAC.json
```

Run a custom HBL program:

```sh
taf-hyphy hyphy analysis.bf argument1 "argument 2"
```

Start the upstream interactive analysis selector in a terminal:

```sh
taf-hyphy -- -i
```

Use MPI when an analysis supports or requires it, such as GARD:

```sh
taf-hyphy mpirun -np 4 HYPHYMPI gard \
  --alignment alignment.nex \
  --output alignment.GARD.json
```

## Command Mode

`taf-hyphy hyphy ...`, `taf-hyphy HYPHYMPI ...`, and
`taf-hyphy mpirun ...` run explicit packaged executables. This is the
recommended form for analyses and MPI jobs.

Use `taf-hyphy -- --help`, `taf-hyphy -- --version`, or `taf-hyphy -- -i`
when the first argument for the default `hyphy` command starts with `-`.

## Inputs

| Input | Meaning | Notes |
| --- | --- | --- |
| Alignment | Nucleotide, codon, or amino-acid sequences | Supported formats include FASTA, NEXUS, PHYLIP, and MEGA; individual analyses impose additional requirements. |
| Tree | Newick phylogeny | May be embedded in NEXUS/FASTA input or passed separately where the analysis exposes `--tree`. Branch labels select foreground/test sets. |
| HBL file | Custom HyPhy Batch Language program | Can load the packaged standard library or user-supplied HBL modules. |
| JSON/snapshot | Prior result or saved fit | Method-specific restart, post-processing, or visualization input. |

For codon methods, use an in-frame alignment, a consistent genetic code, no
unhandled stop codons, and sequence names that match the tree tips. Run each
analysis with `--help` to see its exact required and conditional arguments.

## Outputs

Modern standard analyses normally write a structured JSON report through
`--output`; default names are often derived from the alignment path. Methods
may also create model-fit snapshots, trees, tables, or Markdown-style progress
on stdout. Output ownership and overwrite behavior are defined by each HBL
analysis, so use an explicit output path in scripted runs.

## Resources and Platform

Native images support `linux/amd64` and `linux/arm64`. OpenMP analyses use
`CPU=N`; if omitted, HyPhy may see all CPUs exposed by the container backend.
MPI jobs need at least two ranks and additional memory per rank. Runtime and
memory vary strongly with alignment length, taxon count, model, partitions,
and resampling settings.

The standard library lives at `/opt/hyphy/share/hyphy`. It is selected through
the upstream `HYPHY_PATH` mechanism and is also compiled into the executable's
default path. Advanced users can override it per invocation with
`LIBPATH=/path`.

For portable amd64 images the build disables build-host AVX and SSE4
auto-detection and uses the generic HyPhy kernel. arm64 keeps the upstream
ARMv8 NEON path. This avoids QEMU/runner-specific binaries while retaining the
normal OpenMP and BLAS implementations on both architectures.

## GUI and Companion Boundary

This is a CLI/HBL app, not a GUI app. Current official documentation describes
the old local HyPhy desktop GUIs as out of date and unsupported. They are not
included.

[Datamonkey](https://www.datamonkey.org/) is a separate online analysis
service, and [HyPhy Vision](https://vision.hyphy.org/) is a separate online
viewer for HyPhy JSON. Neither is a HyPhy 2.5.101 entry point or runtime
dependency, so neither is embedded in this container. Uploading biological
data or result JSON to those services leaves the local TAFFISH execution
boundary; review privacy and institutional policy first.

Upstream also documents a WebAssembly/browser build that produces JavaScript,
WASM, data, and resource assets through Emscripten. That is an alternative
deployment surface rather than a dependency of the native CLI, so it is not
bundled here. A future browser package should be a dedicated GUI/service app
and pass the TAFFISH GUI rules and checklist independently.

## Network and Security Boundary

Normal local analyses and all package smoke tests run without a network.
HyPhy's HBL language nevertheless includes the libcurl-backed `GetURL`
primitive, and some historical bundled handbook examples reference old HTTP
URLs. In upstream 2.5.101, `GetURL` disables TLS peer and host verification.
Do not rely on it for trusted or sensitive downloads. Fetch remote inputs with
a verified external process, check their hashes, and then pass local files to
HyPhy.

## Troubleshooting

- If `slac` is reported as a missing executable, use
  `taf-hyphy hyphy slac ...`; bare `slac` is intercepted by command mode.
- If an analysis prompts unexpectedly, run `taf-hyphy hyphy ANALYSIS --help`
  and supply every required or conditionally required keyword.
- For tree/alignment errors, check tip-name equality, codon frame, stop codons,
  genetic code, and branch-label syntax.
- For MPI errors, start with two local ranks and avoid multiplying OpenMP
  threads per rank unintentionally.

## Testing

Independent, fresh, network-disabled smoke containers verify exact version and
source provenance, command and analysis help, direct HBL standard-library
execution, a real SLAC JSON result from plain and gzip-compressed alignments,
and a two-rank `MPISend`/`MPIReceive` round trip. The same suite runs on both
declared architectures. It does not replace scientific validation on a
production alignment.

## License and Citation

TAFFISH app packaging: Apache-2.0. HyPhy remains MIT licensed.

Please cite HyPhy as requested upstream:

Kosakovsky Pond SL, Poon AFY, Velazquez R, et al. HyPhy 2.5—A Customizable
Platform for Evolutionary Hypothesis Testing Using Phylogenies. *Molecular
Biology and Evolution*. 2020;37(1):295-299.
[doi:10.1093/molbev/msz197](https://doi.org/10.1093/molbev/msz197).
