# tests/testthat/test-engine.R — engine correctness checks
test_that('dgp is deterministic given a seed', {
  a <- pistar::dgp(100, 8, 4, seed = 42)
  b <- pistar::dgp(100, 8, 4, seed = 42)
  expect_identical(a$X, b$X)
  expect_true(all(a$X >= 0 & a$X <= 3))
})

test_that('battery returns 13 flags and scores with NA-safe lengths', {
  set.seed(1)
  ref <- pistar::dgp(200, 8, 4, seed = 7)
  cb <- pistar::calibrate_reference(ref$X, ref$X + 1, ncat = 4)
  d <- pistar::dgp(200, 8, 4, seed = 8)
  set.seed(9)
  idx <- sort(sample(1:200, 20))
  aiP <- array(0, dim = c(200, 8, 4))
  for (k in seq_along(idx)) for (j in 1:8) {
    cum <- plogis(2 * d$a[j] * (d$theta[idx[k]] - d$b[j, ]))
    aiP[idx[k], j, ] <- pistar::cum2cat(cum)
  }
  Xc <- pistar::overwrite(d$X, idx, 'ai_coherent', 99, 4, aiP2 = aiP)
  bt <- pistar::battery(as.data.frame(Xc), as.data.frame(Xc + 1), cb$thr, ncat = 4)
  expect_length(bt$flags, 13)
  expect_length(bt$scores, 13)
  expect_true(all(vapply(bt$flags, function(f) length(f) == 200, logical(1))))
})

test_that('twin patch flags duplicated constant vectors as perfect similarity', {
  X <- matrix(sample(0:3, 60 * 5, TRUE), 60, 5)
  X[1, ] <- 2; X[2, ] <- 2   # two identical constant rows
  X[3, ] <- 0                # a unique constant row
  tw <- pistar::twin_fun(X)
  expect_equal(tw[1], 1)     # identical duplicate -> 1
  expect_true(tw[3] <= 0)    # unique constant -> 0 (not NA)
  expect_true(all(!is.na(tw)))
})

test_that('alpha_fun is exact on degenerate and tau-equivalent samples', {
  X3 <- matrix(c(1, 2, 2, 3, 3, 4, 4, 5), ncol = 2)   # tau-equivalent: equal variances, perfect correlation
  expect_equal(pistar::alpha_fun(X3), 1)
  set.seed(5)
  X2 <- cbind(rnorm(3000), rnorm(3000), rnorm(3000))  # independent items, large n
  expect_lt(abs(pistar::alpha_fun(X2)), .1)
})

test_that('metrics handles the no-true-positives convention', {
  m <- pistar::metrics(c(0, 1, rep(0, 8)), c(rep(1, 5), rep(0, 5)))   # flags 1 contaminated
  expect_equal(unname(m['sensitivity']), .2)
  expect_equal(unname(m['f1']), 1/3)
  m2 <- pistar::metrics(rep(NA_real_, 10), rep(0, 10))                # not scorable -> f1 NA
  expect_true(is.na(unname(m2['f1'])))
})

test_that('run_sim_grid is deterministic and matches the seed protocol', {
  g1 <- pistar::run_sim_grid(nItem = 8, nCat = 4, n = 120,
    patterns = c('ai_coherent', 'straightline'), rates = c(.10, .20), nRep = 1,
    ncat_fit = 4, e2e = TRUE, psi = TRUE, out_prefix = NULL)
  g2 <- pistar::run_sim_grid(nItem = 8, nCat = 4, n = 120,
    patterns = c('ai_coherent', 'straightline'), rates = c(.10, .20), nRep = 1,
    ncat_fit = 4, e2e = TRUE, psi = TRUE, out_prefix = NULL)
  expect_identical(g1$detection, g2$detection)
  expect_true(nrow(g1$detection) == 2 * 2 * 1 * 13)
  expect_true(all(c('any13', 'classic5') %in% unique(g1$e2e$rule)))
  expect_true(!is.null(g1$psi))
})
