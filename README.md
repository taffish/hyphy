# HyPhy

HyPhy tests evolutionary hypotheses using sequence alignments and phylogenetic trees.

HyPhy is developed by the [HyPhy project](https://www.hyphy.org/). [TAFFISH](https://taffish.com) maintains this package and its container images.

> If you find TAFFISH useful in your research, please [cite our paper](https://doi.org/10.1093/bioinformatics/btag825).

**TAFFISH Tool** · `hyphy` · `2.5.104-r1`

📖 **Documentation** — Find installation instructions and package help on [TAFFISH Hub](https://taffish.github.io/en/apps/hyphy/2.5.104-r1/).\
📦 **Container images** — Available on [Docker Hub](https://hub.docker.com/r/taffish/hyphy) and [GHCR](https://github.com/taffish/hyphy/pkgs/container/hyphy).

**[Installation](#installation) · [Quick Start](#quick-start) · [Usage](#usage) · [Inputs and Outputs](#inputs-and-outputs) · [Technical Details](#technical-details) · [Citation](#license-and-citation)**

## What's Included

HyPhy 2.5.104 includes built-in analyses and the HyPhy Batch Language interpreter.

- `hyphy` is the default OpenMP program. `HYPHYMP` points to the same executable.
- `HYPHYMPI` supports local MPI jobs. Multi-node execution has not been validated.

The additional `hyphy-analyses` collection is separate. Use verified local inputs because the HBL `GetURL` function disables TLS verification.

## Installation

New to TAFFISH? [Install TAFFISH](https://github.com/taffish/taffish-docs/blob/main/en/quick-start.en.md#install-taffish) and prepare a supported container backend first.

Container platforms: `linux/amd64`, `linux/arm64`.

```sh
taf update
taf install hyphy 2.5.104-r1
```

## Quick Start

Use a copy of the codon alignment `coding-alignment.nex` with an embedded tree whose tip names match the sequences. Work in a fresh writable directory.

```sh
taf-hyphy-v2.5.104-r1 hyphy CPU=8 ENV=RANDOM_SEED=123 slac  --alignment coding-alignment.nex  --branches All  --output coding-alignment.SLAC.json
```

Open `coding-alignment.SLAC.json` for the SLAC results and check the terminal for any errors.

## Usage

### Release Changes

Official tag `2.5.104` fixes GARD/MPI exit and non-interactive logging issues.
This is a tag-only upstream version; it is not a GitHub Release.
See the [fixed upstream source](https://github.com/veg/hyphy/tree/8756090f34916767d1c1f743cdd38a0adfc1a78e).

This TAFFISH build includes one explicitly disclosed
[numerical bracketing patch](docker/patches/README.md). When both tested endpoints
improve on the midpoint, it follows the better endpoint instead of an inherited
direction. This addresses the reproduced saturated-branch failure in the official
FUBAR Phase 1 regression. It changes optimizer search behavior, not statistical
models, likelihood formulas, input filtering, or default inference thresholds.
Fitted results can change; do not label this binary as an unmodified upstream
build or assume bitwise equivalence with old analyses. The patch and checksums
are included in the image provenance.

Install this release with
`taf install hyphy 2.5.104-r1`. The installed command is `taf-hyphy`.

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

### Command Mode

`taf-hyphy hyphy ...`, `taf-hyphy HYPHYMPI ...`, and
`taf-hyphy mpirun ...` run explicit packaged executables. This is the
recommended form for analyses and MPI jobs.

Use `taf-hyphy -- --help`, `taf-hyphy -- --version`, or `taf-hyphy -- -i`
when the first argument for the default `hyphy` command starts with `-`.

### TAFFISH help

```sh
taf-hyphy-v2.5.104-r1 --help
```

See [this release on TAFFISH Hub](https://taffish.github.io/en/apps/hyphy/2.5.104-r1/) for the original help and, where available, structured guides, parameters and command previews.

## Inputs and Outputs

### Inputs

| Input | Meaning | Notes |
| --- | --- | --- |
| Alignment | Nucleotide, codon, or amino-acid sequences | Supported formats include FASTA, NEXUS, PHYLIP, and MEGA; individual analyses impose additional requirements. |
| Tree | Newick phylogeny | May be embedded in NEXUS/FASTA input or passed separately where the analysis exposes `--tree`. Branch labels select foreground/test sets. |
| HBL file | Custom HyPhy Batch Language program | Can load the packaged standard library or user-supplied HBL modules. |
| JSON/snapshot | Prior result or saved fit | Method-specific restart, post-processing, or visualization input. |

For codon methods, use an in-frame alignment, a consistent genetic code, no
unhandled stop codons, and sequence names that match the tree tips. Run each
analysis with `--help` to see its exact required and conditional arguments.

### Outputs

Modern standard analyses normally write a structured JSON report through
`--output`; default names are often derived from the alignment path. Methods
may also create model-fit snapshots, trees, tables, or Markdown-style progress
on stdout. Output ownership and overwrite behavior are defined by each HBL
analysis, so use an explicit output path in scripted runs.

## Technical Details

Release: [v2.5.104-r1](https://github.com/taffish/hyphy/tree/v2.5.104-r1) · [Package manifest](https://github.com/taffish/hyphy/blob/93857fd30f1a9f0d2fa472bd4a8f1621c27be87d/taffish.toml) · Image: `ghcr.io/taffish/hyphy:2.5.104-r1`

<details>
<summary>Package overview</summary>

`hyphy` packages [HyPhy](https://github.com/veg/hyphy) for TAFFISH.

Package identity:

- name: `hyphy`
- command: `taf-hyphy`
- kind: `tool`
- version: `2.5.104-r1`
- license: Apache-2.0
- upstream: [veg/hyphy](https://github.com/veg/hyphy)
- upstream tag: `2.5.104`
- container image: `ghcr.io/taffish/hyphy:2.5.104-r1`
- runtime identity: `HYPHY 2.5.104(MP)` or `HYPHY 2.5.104(MPI)` for Linux

</details>

<details>
<summary>What This App Packages</summary>

HyPhy is a programmable platform for evolutionary hypothesis testing with
phylogenies. It supplies standard analyses for site-, branch-, and gene-level
selection, recombination, molecular-clock and model testing, plus the HyPhy
Batch Language (HBL) for custom analyses.

The app exposes upstream `hyphy` without an app-specific argument shim. It is
built from the pinned official `2.5.104` archive with the disclosed local patch
for native `linux/amd64` and `linux/arm64`, and includes the complete installed
standard analysis library.

</details>

<details>
<summary>Scope</summary>

Supported runtime surfaces are:

- `hyphy`: OpenMP-enabled command-line analyses and direct HBL execution
- `HYPHYMP`: upstream-compatible alias for the same multithreaded executable
- `HYPHYMPI`: MPI-enabled HBL and analyses, launched through `mpirun`
- standard analyses listed by `hyphy --help`, including SLAC, FEL, MEME,
  FUBAR, BUSTED, aBSREL, RELAX, GARD, FADE, PRIME, BGM, and utilities

HyPhy consumes prepared alignments and trees; it does not replace an aligner
or general-purpose tree inference program. The separate `hyphy-analyses`
repository is not bundled, but additional HBL files can be supplied normally.

The current 2.5.104 CMake project builds the Linux CLI/OpenMP and MPI
executables; it does not define the shared-library target mentioned by legacy
upstream README text. Consequently this app does not claim or package
`libhyphy`, Python bindings, or R bindings.

</details>

<details>
<summary>Container Contents</summary>

- `hyphy` and `HYPHYMP`: OpenMP multithreaded HyPhy 2.5.104
- `HYPHYMPI` and `mpirun`: MPI executable and Open MPI launcher
- `/opt/hyphy/share/hyphy/`: complete upstream analyses, models, genetic
  codes, HBL libraries, and small upstream data resources
- OpenBLAS, zlib, libcurl, OpenMP, and Open MPI runtime libraries
- `/opt/hyphy/share/doc/`: upstream license/release notes, pinned source
  provenance, and installed Debian package inventory

No compiler, headers, CMake tree, source checkout, Python, or R runtime is in
the final image.

The validated local images occupy 225,089,049 bytes on arm64 and 215,671,890
bytes on amd64 (uncompressed engine size, not registry download size).
Runtime libraries account for most of this; build tools and package-download
caches are excluded. No further large, safely removable runtime component was
identified within the supported CLI/OpenMP/MPI scope.

</details>

<details>
<summary>Backend Selection</summary>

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

</details>

<details>
<summary>Resources and Platform</summary>

Native images support `linux/amd64` and `linux/arm64`. OpenMP analyses use
`CPU=N` as a maximum; automatic tuning may select fewer threads. If omitted,
HyPhy may see all CPUs exposed by the container backend.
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

For repeatability, record the app, method/model, input, seed, and effective
thread settings. To request a fixed number of threads instead of automatic
tuning, use the upstream environment setting (keep the inner quotes through
TAFFISH command mode):

```sh
taf-hyphy hyphy CPU=4 "'ENV=NUMBER_THREADS=4;RANDOM_SEED=123;'" slac \
  --alignment coding.nex --branches All --samples 0 --output fixed.SLAC.json
```

The requested count is bounded by `CPU=N` and available OpenMP resources.
Parallel reductions and optimization paths can vary with thread count/platform;
a fixed seed alone does not guarantee identical fits. Inspect convergence and
validate inference on your own data; package regression tests are not production
scientific acceptance.

For portable amd64 images the build disables build-host AVX and SSE4
auto-detection and uses the generic HyPhy kernel. arm64 keeps the upstream
ARMv8 NEON path. This avoids QEMU/runner-specific binaries while retaining the
normal OpenMP and BLAS implementations on both architectures.

</details>

<details>
<summary>GUI and Companion Boundary</summary>

This is a CLI/HBL app, not a GUI app. Current official documentation describes
the old local HyPhy desktop GUIs as out of date and unsupported. They are not
included.

[Datamonkey](https://www.datamonkey.org/) is a separate online analysis
service, and [HyPhy Vision](https://vision.hyphy.org/) is a separate online
viewer for HyPhy JSON. Neither is a HyPhy 2.5.104 entry point or runtime
dependency, so neither is embedded in this container. Uploading biological
data or result JSON to those services leaves the local TAFFISH execution
boundary; review privacy and institutional policy first.

Upstream also documents a WebAssembly/browser build that produces JavaScript,
WASM, data, and resource assets through Emscripten. That is an alternative
deployment surface rather than a dependency of the native CLI, so it is not
bundled here. A future browser package should be a dedicated GUI/service app
and pass the TAFFISH GUI rules and checklist independently.

</details>

<details>
<summary>Network and Security Boundary</summary>

Normal local analyses and all package smoke tests run without a network.
HyPhy's HBL language nevertheless includes the libcurl-backed `GetURL`
primitive, and some historical bundled handbook examples reference old HTTP
URLs. In upstream 2.5.104, `GetURL` disables TLS peer and host verification.
Do not rely on it for trusted or sensitive downloads. Fetch remote inputs with
a verified external process, check their hashes, and then pass local files to
HyPhy.

</details>

<details>
<summary>Testing</summary>

Release validation covers exact version/provenance, analysis help, direct HBL,
plain/gzip SLAC outputs, two-rank MPI, AICc and the unchanged upstream FUBAR
Phase 1 guard. The FUBAR guard runs with fixed 1/2/4 and automatic thread
selection; fixtures are copied to fresh writable scratch. An installed model
library remains read-only, including when shared through a real host bind.

The patched candidate passed the original counterexample, direction unit checks,
thread/seed/input-order controls and official FEL, MEME, aBSREL, BUSTED, RELAX
and normal FUBAR regressions on native arm64 and amd64. Normal arm64 NEON is
retained; a separate non-NEON control was also tested. Original upstream test
assertions were not relaxed.

Final local images passed 126 exact smoke executions and 155 real wrapper calls
across arm64 Docker/Podman and xjp native amd64 Docker/Podman/Apptainer.
These include offline and ordinary-user read-only execution, persistent outputs,
GARD/MPI exits, quoting, shared-library write rejection and failure diagnostics.
Infrastructure/transport failures were retained separately; complete affected
wrapper groups passed after recovery. These are pre-publication local results,
not evidence that a public tag or image has already been released.

Build-time checks are limited to serial identity, help, tiny HBL and linkage.
MPI initialization and full analyses run after building, so BuildKit restrictions
are not mistaken for unsupported ARM64. Compilers, source/build trees and APT
download/list caches are excluded from runtime.

Single-host MPI is the packaged validation scope, not multi-node scheduler/ABI
integration, exhaustive validation of every HBL method or scientific acceptance
of production alignments. Post-publication CI/GHCR/Index are checked separately.

</details>

## Troubleshooting

- If `slac` is reported as a missing executable, use
  `taf-hyphy hyphy slac ...`; bare `slac` is intercepted by command mode.
- If an analysis prompts unexpectedly, run `taf-hyphy hyphy ANALYSIS --help`
  and supply every required or conditionally required keyword.
- For tree/alignment errors, check tip-name equality, codon frame, stop codons,
  genetic code, and branch-label syntax.
- For MPI errors, start with two local ranks and avoid multiplying OpenMP
  threads per rank unintentionally.

## License and Citation

TAFFISH packaging: `Apache-2.0`.

Upstream license information: MIT.

TAFFISH app packaging: Apache-2.0. HyPhy remains MIT licensed.
The upstream-derived CD2 smoke fixture retains its notice in
`NOTICE` and `THIRD_PARTY_LICENSES/HyPhy.txt`; image-side upstream and Debian
dependency notices are retained in their installed documentation paths.

Please cite HyPhy as requested upstream:

Kosakovsky Pond SL, Poon AFY, Velazquez R, et al. HyPhy 2.5—A Customizable
Platform for Evolutionary Hypothesis Testing Using Phylogenies. *Molecular
Biology and Evolution*. 2020;37(1):295-299.
[doi:10.1093/molbev/msz197](https://doi.org/10.1093/molbev/msz197).

### Citing TAFFISH

Han K et al. [TAFFISH: shell-native command-level reproducibility for bioinformatics](https://doi.org/10.1093/bioinformatics/btag825). *Bioinformatics*. 2026;42(12):btag825.
