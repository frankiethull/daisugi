#' Grow hyperbox Trees
#'
#' Pure-Rust CPU gradient-boosted decision trees with zero-HPO
#' multi-chain automatic ensembling, via the `hyperbox-gbdt` Python
#' package. The `mode` preset picks the ensemble size: `"fast"` is a
#' single chain, `"standard"` (default) stacks a handful of chains
#' out-of-fold, `"best"` stacks the full portfolio and takes
#' noticeably longer. Native categorical and missing-value handling.
#'
#' @param x a data X
#' @param y a data Y
#' @param mode ensemble preset: "fast", "standard", or "best"
#' @param folds number of folds for the out-of-fold ensembling
#' @param task a task
#' @param ... other eng args passed to `HyperboxClassifier()` or
#'   `HyperboxRegressor()` (e.g. `random_state`, `cat_features`,
#'   `n_jobs`)
#'
#' @returns a fitted model, with out-of-fold predictions in `oof`
#'
#' @export
grow_hyperbox_trees <- \(
  x,
  y,
  mode = "standard",
  folds = 5L,
  task = "classification",
  ...
) {
  if (is.data.frame(x)) {
    x <- as.matrix(x)
  }
  if (is.factor(y) && task == "classification") {
    y <- as.integer(y) - 1L
  }

  if (task == "classification") {
    hyperbox <- daisugi:::.pkg_env$hyperbox$HyperboxClassifier(
      mode = mode,
      n_folds = as.integer(folds),
      ...
    )
  } else if (task == "regression") {
    hyperbox <- daisugi:::.pkg_env$hyperbox$HyperboxRegressor(
      mode = mode,
      n_folds = as.integer(folds),
      ...
    )
  } else {
    stop("task must be 'classification' or 'regression'")
  }

  model <- hyperbox$fit(x, y)

  ret <- list(fit = model, oof = as.numeric(model$oof_))

  class(ret) <- c("daisugi_hyperbox_mother", "daisugi_mother", class(ret))

  ret
}


#' Harvest hyperbox Trees
#'
#' @param fit a fitted hyperbox model
#' @param x a set of predictors
#' @param ... placeholder
#'
#' @returns predictions
#'
#' @export
harvest_hyperbox_trees <- \(fit, x, ...) {
  if (is.data.frame(x)) {
    x <- as.matrix(x)
  }
  #TODO: probas
  fit$fit$predict(x)
}
