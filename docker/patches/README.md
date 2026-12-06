# HyPhy 2.5.104 local numerical bracketing fix

`bracket-direction.patch` applies only to the official tag commit
`8756090f34916767d1c1f743cdd38a0adfc1a78e`, with zero patch fuzz and verified
original/patched file hashes. It is a TAFFISH-maintained patch, not an upstream
release fix. The upstream source and bundled fixture retain their MIT notices.

In `_LikelihoodFunction::Bracket`, when both endpoint likelihoods exceed the
midpoint, the original code follows the previous direction. In the reproduced
FUBAR Phase 1 failure, the left improvement was approximately 29.37698 while
the right improvement was only 8.44e-10, yet it moved right and remained saturated.
The patch selects the larger already-evaluated endpoint; ties retain the prior
direction. It adds no likelihood evaluations, epsilon, clipping or changed limits.

This changes the common numerical optimizer implementation and may change fitted
results. It does not change statistical models, likelihood formulas, scientific
thresholds, alignment filtering, the original FUBAR assertions or CLI defaults.
Neither forced single threading nor disabled NEON is used as the fix.

Validation must include the original counterexample, normal controls, multiple
thread counts, seeds and sequence orders, plus FEL/MEME/aBSREL/BUSTED/RELAX/FUBAR
regressions on both native platforms. Passing packaging tests does not establish
global optimality or production scientific equivalence. Never silently carry this
patch to a different upstream version; reassess and drop it if upstream fixes it.

The image stores this patch and its digest under `/opt/hyphy/share/doc/taffish/`.
