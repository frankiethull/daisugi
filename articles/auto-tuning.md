# auto-tuning

## Auto-tuning machines

Most boosting engines expose a wall of hyperparameters: depth, learning
rate, subsampling, regularization, number of trees. Tuning them well
usually means a search, and the search often costs more than the fit.

Two daisugi engines take the opposite bet. They tune themselves, each
with a single knob that trades compute for accuracy:

- **Perpetual** is budget-driven. One `budget` parameter scales how hard
  the booster works, monitoring loss stabilization and stopping when
  improvement plateaus.
- **hyperbox** is preset-driven. One `mode` parameter picks an ensemble
  portfolio (`"fast"`, `"standard"`, `"best"`) of diverse boosting
  chains, stacked out-of-fold so no external tuning search is needed.

Same family, different mechanisms: perpetual adapts one booster,
hyperbox stacks many.

### Prepare Dataset

``` r

library(daisugi)
library(forested)
library(rsample)
set.seed(5311)

splits <- rsample::initial_split(forested::forested)
training <- rsample::training(splits)
testing <- rsample::testing(splits)

x_train <- training |>
  dplyr::select(-forested, -tree_no_tree, -land_type, -county)
y_train <- training |> dplyr::select(forested) |> dplyr::pull()

x_test <- testing |>
  dplyr::select(-forested, -tree_no_tree, -land_type, -county)
y_test <- testing |> dplyr::select(forested) |> dplyr::pull()
```

### perpetual

The budget is the whole interface. Raise it for more predictive power,
lower it for speed.

``` r

perpetual_trees <- grow_perpetual_trees(
  x_train,
  y_train,
  budget = 0.5
)
#> Downloading uv...Done!

harvest_perpetual_trees(perpetual_trees, x_test) |> head()
#> [1] 0 0 0 0 0 0
```

### hyperbox

The mode preset is the whole interface. `"fast"` fits a single chain,
`"standard"` (the default) stacks a handful of chains out-of-fold, and
`"best"` stacks the full portfolio at noticeably higher cost. Native
categorical and missing-value handling comes along for free.

``` r

hyperbox_trees <- grow_hyperbox_trees(
  x_train,
  y_train,
  mode = "fast"
)

harvest_hyperbox_trees(hyperbox_trees, x_test) |> head()
#> [1] 0 0 0 0 0 0
```

Because hyperbox cross-fits internally for its ensembling, the fitted
object also carries out-of-fold predictions for the training rows, an
honest error estimate with no extra work:

``` r

head(hyperbox_trees$oof)
#> [1] 0.575658813 0.924492713 0.996461667 0.003952787 0.006372063 0.998875883
```

### Which knob?

- Reach for **perpetual** when you want one adaptive booster and a
  smooth compute dial.
- Reach for **hyperbox** when you want an ensemble’s robustness without
  running a tuning search, and can spend the extra fit time that
  stacking chains costs.

Either way, the tuning loop is inside the engine, not around it.
