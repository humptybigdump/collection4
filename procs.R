fit_logit <- function(y, x = NULL, z = NULL, 
                      training_indices = NULL){
  n <- length(y) # sample size
  J <- length(unique(y)) # nr of choice options
  opts <- sort(unique(y))
  y_int <- match(y, opts) # y coded as integers
  if (is.null(training_indices)){
    training_indices <- sample.int(n = n, 
                                   size = floor(.7*n))
  }
  np <- 0 # start counting number of parameters
  if (is.null(x) & is.null(z)) stop()
  if (!is.null(x)){
    np <- np + (J-1)*ncol(x)
    ncol_x <- ncol(x)
  } else {
    # case of conditional logit (no x)
    ncol_x <- 0
  }
  if (!is.null(z)){
    # note: only a single regressor z is possible 
    np <- np + 1
    include_z <- TRUE
  } else {
    include_z <- FALSE
  }
  theta0 <- rep(0, np)
  opt <- optim(theta0, ff, y = y_int[training_indices], J = J, 
               x = x[training_indices,,drop=FALSE], 
               z = z[training_indices,],
               method = "BFGS")
  
  # Log score in test sample (larger score = better performance)
  logs_test <- -ff(opt$par, y_int[-training_indices], J, 
                   x = x[-training_indices,,drop=FALSE], 
                   z = z[-training_indices,])
  
  pars <- get_bg(opt$par, J, ncol_x, include_z)
  p_test <- get_probs(opt$par, J, 
                      length(y_int[-training_indices]), 
                      x = x[-training_indices,,drop = FALSE], 
                      z = z[-training_indices,,drop = FALSE])
  list(pars = pars, p_test = p_test, logs_test = logs_test)
}

ff <- function(theta, y, J, x = NULL, z = NULL){
  p <- get_probs(theta, J, n = length(y), x, z)
  log_score(y, p)
}

get_bg <- function(theta, J, ncol_x, include_z){
  b <- g <- NULL
  if (ncol_x > 0){
    b <- matrix(theta[1:((J-1)*ncol_x)], ncol_x, J-1)  
  }
  if (include_z){
    g <- theta[((J-1)*ncol_x)+1]   
  }
  list(b = b, g = g)
}

get_probs <- function(theta, J, n, x = NULL, z = NULL){
  if (!is.null(x)){
    ncol_x <- ncol(x)
  } else {
    ncol_x <- 0
  }
  include_z <- !is.null(z)
  pars <- get_bg(theta, J, ncol_x, include_z)
  aux <- rep(0, n)
  if (!is.null(x)){
    b <- cbind(0, pars$b)
    aux <- x %*% b
  }
  if (!is.null(z)){
    aux <- aux + z*pars$g
  }
  exp(aux)/rowSums(exp(aux))
}

log_score <- function(y_int, p){
  n <- length(y_int)
  log_score <- rep(NA, n)
  for (jj in 1:n){
    log_score[jj] <- log(p[jj, y_int[jj]])
  }
  -sum(log_score)
}