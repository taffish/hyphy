# hyphy

`hyphy` packages [HyPhy](https://github.com/veg/hyphy) for TAFFISH.

Package identity:

- name: `hyphy`
- command: `taf-hyphy`
- kind: `tool`
- version: `2.5.103-r1`
- license: Apache-2.0
- upstream: [veg/hyphy](https://github.com/veg/hyphy)
- upstream tag: `2.5.103`
- container image: `ghcr.io/taffish/hyphy:2.5.103-r1`
- runtime identity: `HYPHY 2.5.103(MP)` or `HYPHY 2.5.103(MPI)` for Linux

## What This App Packages

HyPhy is a programmable platform for evolutionary hypothesis testing with
phylogenies. It supplies standard analyses for site-, branch-, and gene-level
selection, recombination, molecular-clock and model testing, plus the HyPhy
Batch Language (HBL) for custom analyses.

The app exposes upstream `hyphy` without an app-specific argument shim. It is
built from the exact `2.5.103` source archive for native `linux/amd64` and
`linux/arm64`, and includes the complete installed standard analysis library.

## Release Changes

Upstream 2.5.103 supersedes 2.5.102, whose executable still reported 2.5.101.
It includes GARD AICc/preflight and breakpoint-coordinate fixes, optimizer
numerical-error handling, and BUSTED-PH/contrast-MEME corrections. This app
builds the official 2.5.103 source without changing scientific algorithms.
See the [upstream release](https://github.com/veg/hyphy/releases/tag/2.5.103).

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

The current 2.5.103 CMake project builds the Linux CLI/OpenMP and MPI
executables; it does not define the shared-library target mentioned by legacy
upstream README text. Consequently this app does not claim or package
`libhyphy`, Python bindings, or R bindings.

## Container Contents

- `hyphy` and `HYPHYMP`: OpenMP multithreaded HyPhy 2.5.103
- `HYPHYMPI` and `mpirun`: MPI executable and Open MPI launcher
- `/opt/hyphy/share/hyphy/`: complete upstream analyses, models, genetic
  codes, HBL libraries, and small upstream data resources
- OpenBLAS, zlib, libcurl, OpenMP, and Open MPI runtime libraries
- `/opt/hyphy/share/doc/`: upstream license/release notes, pinned source
  provenance, and installed Debian package inventory

No compiler, headers, CMake tree, source checkout, Python, or R runtime is in
the final image.

## Usage

After the maintainer publishes this candidate, install with
`taf install hyphy 2.5.103-r1`. The installed command is `taf-hyphy`.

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
taf-hyphy hyphy CPU=8 ENV=RANDOM_SEED=123 slac \
  --alignment coding-alignment.nex \
  --branches All \
  --output coding-alignment.SLAC.json
```

Run a custom HBL program:

```sh
taf-hyphy hyphy analysis.bf argument1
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

## Backend Selection

Ordinary analyses use the same wrapper command on Docker, Podman, or Apptainer.
For example, the following launch two local MPI ranks; use an MPI-capable
analysis such as GARD:

```sh
TAFFISH_CONTAINER_BACKEND=docker taf-hyphy mpirun -np 2 HYPHYMPI CPU=1 gard --alignment alignment.nex --output docker.GARD.json
TAFFISH_CONTAINER_BACKEND=podman taf-hyphy mpirun -np 2 HYPHYMPI CPU=1 gard --alignment alignment.nex --output podman.GARD.json
TAFFISH_CONTAINER_BACKEND=apptainer taf-hyphy mpirun -np 2 HYPHYMPI CPU=1 gard --alignment alignment.nex --output apptainer.GARD.json
```

Apptainer requires native Linux of a matching architecture and the site's normal
user/network-namespace permissions. On macOS use Docker or Podman; do not treat
a VM/emulated image as native Linux evidence. Multi-node MPI, cluster launcher
integration, host/container MPI ABI matching and scheduler policies are not
validated here. Use a site-tested HyPhy/MPI installation for multi-node work.

The wrapper makes the current working directory available for inputs and
persistent outputs. Work in a new analysis directory and explicitly choose
output paths; upstream methods may also write adjacent fit/sidecar files.
Keep original inputs backed up or use a writable working copy.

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
MPI jobs use one process per rank and additional memory per rank. Runtime and
memory vary strongly with alignment length, taxon count, model, partitions,
and resampling settings.

The standard library lives at `/opt/hyphy/share/hyphy`. It is selected through
the upstream `HYPHY_PATH` mechanism and is also compiled into the executable's
default path. Advanced users can override it per invocation with
`LIBPATH=/path`; the replacement library must be complete and readable inside
the container. Place it under the wrapper's working directory, for example
`taf-hyphy hyphy LIBPATH=./my-library analysis.bf`. There is no automatic
download or resource-discovery layer to disable.

Resource classification: these are small source-versioned statistical model
definitions, genetic codes and HBL support data, not separately downloaded ML
weights or a large external database family. They ship read-only once per image
and are reusable by ordinary users without a writable installation tree.
User alignments, trees, custom HBL and fitted models are project-specific
inputs/outputs. Consequently a personal/system-wide download installer,
catalog selection, resume and shared-resource auto-mount are not applicable;
do not create a second mutable copy of the bundled library. Its upstream MIT
license and source provenance are retained. Sites may share their own prepared
inputs read-only via normal backend binds; no app-managed external repository
is assumed.

For repeatability, pin both `CPU=N` and `ENV=RANDOM_SEED=N` as well as input,
model, analysis and app version. Parallel floating-point reductions can differ
with thread count/platform; package smoke is not a scientific equivalence claim.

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
viewer for HyPhy JSON. Neither is a HyPhy 2.5.103 entry point or runtime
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
URLs. In upstream 2.5.103, `GetURL` disables TLS peer and host verification.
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
a two-rank `MPISend`/`MPIReceive` round trip, and valid/singular AICc cases.
The current candidate passed 91 fresh exact probes and 69 real wrapper checks:

| Capability | Docker | Podman | Apptainer |
| --- | --- | --- | --- |
| Native amd64 exact offline smoke | PASS normal + read-only | PASS normal + read-only | PASS contained read-only SIF |
| Native arm64 exact offline smoke | PASS normal + read-only | Not separately validated | Not separately validated |
| Ordinary-user bound output, custom HBL/library, local two-rank MPI | PASS on amd64 | PASS on amd64 | PASS on amd64 |

The arm64 exact suite includes HBL, SLAC, gzip, MPI and AICc. Additional local
arm64 wrapper checks were interrupted when Docker Desktop stopped; they are
not counted as a complete wrapper pass. The native-platform and backend axes
above are independently covered; no app-specific backend/mount/architecture
coupling was found. ARM64 Podman/Apptainer combinations and multi-node MPI are
not separately validated. Actual post-publication Index/Action failures must
be repaired through a new immutable release, never by replacing an old tag.

Uncompressed image sizes are 216,130,655 bytes (amd64) and 225,470,175 bytes
(arm64). On amd64 the installed HyPhy tree is 11 MiB; runtime libraries dominate
the image. Source, build tools and apt download/list caches are excluded; no
large, clearly dispensable runtime payload was identified.

Build-time checks
are limited to version, help, tiny HBL and library linkage; MPI and full analysis
smoke run at runtime. This does not replace scientific validation on production
alignments or exhaustive verification of all upstream methods.

## License and Citation

TAFFISH app packaging: Apache-2.0. HyPhy remains MIT licensed.
The upstream-derived CD2 smoke fixture retains its notice in
`NOTICE` and `THIRD_PARTY_LICENSES/HyPhy.txt`; image-side upstream and Debian
dependency notices are retained in their installed documentation paths.

Please cite HyPhy as requested upstream:

Kosakovsky Pond SL, Poon AFY, Velazquez R, et al. HyPhy 2.5—A Customizable
Platform for Evolutionary Hypothesis Testing Using Phylogenies. *Molecular
Biology and Evolution*. 2020;37(1):295-299.
[doi:10.1093/molbev/msz197](https://doi.org/10.1093/molbev/msz197).
