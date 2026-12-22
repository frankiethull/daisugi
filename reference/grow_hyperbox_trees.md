# Grow hyperbox Trees

Pure-Rust CPU gradient-boosted decision trees with zero-HPO multi-chain
automatic ensembling, via the `hyperbox-gbdt` Python package. The `mode`
preset picks the ensemble size: `"fast"` is a single chain, `"standard"`
(default) stacks a handful of chains out-of-fold, `"best"` stacks the
full portfolio and takes noticeably longer. Native categorical and
missing-value handling.

## Usage

``` r
grow_hyperbox_trees(
  x,
  y,
  mode = "standard",
  folds = 5L,
  task = "classification",
  ...
)
```

## Arguments

- x:

  a data X

- y:

  a data Y

- mode:

  ensemble preset: "fast", "standard", or "best"

- folds:

  number of folds for the out-of-fold ensembling

- task:

  a task

- ...:

  other eng args passed to `HyperboxClassifier()` or
  `HyperboxRegressor()` (e.g. `random_state`, `cat_features`, `n_jobs`)

## Value

a fitted model, with out-of-fold predictions in `oof`
