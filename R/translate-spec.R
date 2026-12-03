#' @importFrom rlang expr_text
keep_format <- function(x) {
    if (is.list(x)) {
        output <- x |>
            lapply(FUN = rlang::expr_text) |>
            lapply(FUN = paste0, collapse = "\n\t")
    } else {
        output <- rlang::expr_text(x)
    }
    return(output)
}

make_call_code <- function(pkg_fn, spec_args) {
    paste0(
        pkg_fn,
        "(\n\t",
        paste(
            names(spec_args),
            "=",
            keep_format(spec_args),
            collapse = ",\n\t"
        ),
        "\n)"
    )
}

drop_default_args <- function(args, defaults) {
    for (nm in union(names(args), names(defaults))) {
        if (identical(args[[nm]], defaults[[nm]])) {
            args[[nm]] <- NULL
        }
    }
    return(args)
}

restore_group <- function(args, all_args, group) {
    if (any(group %in% names(args))) {
        for (nm in intersect(group, names(all_args))) {
            args[[nm]] <- all_args[[nm]]
        }
    }
    return(args)
}

outliers_to_args <- function(x) {
    outliers <- x$regarima$regression$outliers
    if (is.null(outliers)) {
        return(list())
    }

    spec_args <- list()
    spec_args$type <- vapply(
        X = outliers,
        FUN = "[[",
        FUN.VALUE = character(1L),
        "code"
    )
    spec_args$date <- vapply(
        X = outliers,
        FUN = "[[",
        FUN.VALUE = character(1L),
        "pos"
    )
    spec_args$name <- vapply(
        X = outliers,
        FUN = "[[",
        FUN.VALUE = character(1L),
        "name"
    )
    spec_args$coef <- outliers |>
        lapply(FUN = "[[", "coef") |>
        lapply(FUN = "[[", "value") |>
        lapply(FUN = function(coeff) {
            if (is.null(coeff)) {
                coeff <- 0L
            }
            return(coeff)
        }) |>
        as.double()

    return(spec_args)
}

rev_add_outlier <- function(x, default_spec = NULL) {
    if (is.null(default_spec)) {
        default_spec <- rjd3x13::x13_spec()
    }
    spec_args <- drop_default_args(
        args = outliers_to_args(x),
        defaults = outliers_to_args(default_spec)
    )
    if (length(spec_args) == 0L) {
        return(NULL)
    }
    return(make_call_code("rjd3toolkit::add_outlier", spec_args))
}

ramps_to_args <- function(x) {
    ramps <- x$regarima$regression$ramps
    if (is.null(ramps)) {
        return(list())
    }

    spec_args <- list()
    spec_args$start <- vapply(
        X = ramps,
        FUN = "[[",
        FUN.VALUE = character(1L),
        "start"
    )
    spec_args$end <- vapply(
        X = ramps,
        FUN = "[[",
        FUN.VALUE = character(1L),
        "end"
    )
    spec_args$name <- vapply(
        X = ramps,
        FUN = "[[",
        FUN.VALUE = character(1L),
        "name"
    )
    spec_args$coef <- ramps |>
        lapply(FUN = "[[", "coef") |>
        lapply(FUN = "[[", "value") |>
        lapply(FUN = function(coeff) {
            if (is.null(coeff)) {
                coeff <- 0L
            }
            return(coeff)
        }) |>
        as.double()

    return(spec_args)
}

rev_add_ramp <- function(x, default_spec = NULL) {
    if (is.null(default_spec)) {
        default_spec <- rjd3x13::x13_spec()
    }
    spec_args <- drop_default_args(
        args = ramps_to_args(x),
        defaults = ramps_to_args(default_spec)
    )
    if (length(spec_args) == 0L) {
        return(NULL)
    }
    return(make_call_code("rjd3toolkit::add_ramp", spec_args))
}

rev_one_usrdefvar <- function(spec_args) {
    spec_args$label <- spec_args$name

    group_name <- strsplit(x = spec_args$id, split = ".", fixed = TRUE)[[1L]]
    spec_args$group <- group_name[1L]
    spec_args$name <- group_name[2L]
    spec_args$id <- NULL

    if (!is.null(spec_args$coef)) {
        spec_args$coef <- spec_args$coef$value
    }

    code <- paste0(
        "rjd3toolkit::add_usrdefvar(\n\t",
        paste(
            names(spec_args),
            "=",
            keep_format(spec_args),
            collapse = ",\n\t"
        ),
        "\n)"
    )
    return(code)
}

rev_add_usrdefvar <- function(x, default_spec = NULL) {
    if (is.null(default_spec)) {
        default_spec <- rjd3x13::x13_spec()
    }
    users <- x$regarima$regression$users
    if (identical(users, default_spec$regarima$regression$users)) {
        return(NULL)
    }
    code <- vapply(
        x$regarima$regression$users,
        FUN = rev_one_usrdefvar,
        FUN.VALUE = character(1L)
    ) |>
        paste(collapse = " |>\n")
    return(code)
}

x11_to_args <- function(x) {
    spec_args <- x$x11

    spec_args$lsigma <- spec_args$lsig
    spec_args$lsig <- NULL
    spec_args$usigma <- spec_args$usig
    spec_args$usig <- NULL
    spec_args$fcasts <- spec_args$nfcasts
    spec_args$nfcasts <- NULL
    spec_args$bcasts <- spec_args$nbcasts
    spec_args$nbcasts <- NULL
    spec_args$seasonal.comp <- spec_args$seasonal
    spec_args$seasonal <- NULL
    spec_args$henderson.filter <- spec_args$henderson
    spec_args$henderson <- NULL
    spec_args$seasonal.filter <- spec_args$sfilters
    spec_args$sfilters <- NULL
    spec_args$calendar.sigma <- spec_args$sigma
    spec_args$sigma <- NULL
    spec_args$sigma.vector <- spec_args$vsigmas
    spec_args$vsigmas <- NULL
    spec_args$exclude.forecast <- spec_args$excludefcasts
    spec_args$excludefcasts <- NULL

    spec_args$mode <- switch(
        spec_args$mode,
        UNKNOWN = "UNDEFINED",
        spec_args$mode
    )
    spec_args$seasonal.filter <- gsub(
        pattern = "FILTER_",
        replacement = "",
        x = spec_args$seasonal.filter,
        fixed = TRUE
    )
    spec_args$bias <- switch(
        spec_args$bias,
        RATIO = NA,
        spec_args$bias
    )
    if (length(spec_args$sigma.vector) == 0L) {
        spec_args$sigma.vector <- NULL
    }

    return(spec_args)
}

rev_set_x11 <- function(x, default_spec = NULL) {
    if (is.null(default_spec)) {
        default_spec <- rjd3x13::x13_spec()
    }
    spec_args <- drop_default_args(
        args = x11_to_args(x),
        defaults = x11_to_args(default_spec)
    )
    if (length(spec_args) == 0L) {
        return(NULL)
    }
    return(make_call_code("rjd3x13::set_x11", spec_args))
}

transform_to_args <- function(x) {
    spec_args <- x$regarima$transform

    spec_args$fun <- switch(
        spec_args$fn,
        LEVEL = "NONE",
        spec_args$fn
    )
    spec_args$fn <- NULL

    return(spec_args)
}

rev_set_transform <- function(x, default_spec = NULL) {
    if (is.null(default_spec)) {
        default_spec <- rjd3x13::x13_spec()
    }
    spec_args <- drop_default_args(
        args = transform_to_args(x),
        defaults = transform_to_args(default_spec)
    )
    if (length(spec_args) == 0L) {
        return(NULL)
    }
    return(make_call_code("rjd3toolkit::set_transform", spec_args))
}

easter_to_args <- function(x) {
    spec_args <- x$regarima$regression$easter
    spec_args$enabled <- toupper(spec_args$type) != "UNUSED"
    if (spec_args$type == "JULIAN") {
        spec_args$julian <- TRUE
    }

    spec_args$type <- NULL

    if (!is.null(spec_args$coefficient)) {
        spec_args$coef <- spec_args$coefficient$value
        spec_args$coef.type <- spec_args$coefficient$type
    }
    spec_args$coefficient <- NULL

    return(spec_args)
}

rev_set_easter <- function(x, default_spec = NULL) {
    if (is.null(default_spec)) {
        default_spec <- rjd3x13::x13_spec()
    }
    spec_args <- drop_default_args(
        args = easter_to_args(x),
        defaults = easter_to_args(default_spec)
    )
    if (length(spec_args) == 0L) {
        return(NULL)
    }
    return(make_call_code("rjd3toolkit::set_easter", spec_args))
}

basic_to_args <- function(x) {
    spec_args <- c(x$regarima$basic, x$regarima$basic$span)
    spec_args$frequency <- NULL
    spec_args$span <- NULL
    names(spec_args)[
        names(spec_args) == "preliminaryCheck"
    ] <- "preliminary.check"

    return(spec_args)
}

rev_set_basic <- function(x, default_spec = NULL) {
    if (is.null(default_spec)) {
        default_spec <- rjd3x13::x13_spec()
    }
    spec_args <- drop_default_args(
        args = basic_to_args(x),
        defaults = basic_to_args(default_spec)
    )
    if (length(spec_args) == 0L) {
        return(NULL)
    }
    return(make_call_code("rjd3toolkit::set_basic", spec_args))
}

estimate_to_args <- function(x) {
    spec_args <- c(x$regarima$estimate, x$regarima$estimate$span)
    spec_args$span <- NULL

    return(spec_args)
}

rev_set_estimate <- function(x, default_spec = NULL) {
    if (is.null(default_spec)) {
        default_spec <- rjd3x13::x13_spec()
    }
    spec_args <- drop_default_args(
        args = estimate_to_args(x),
        defaults = estimate_to_args(default_spec)
    )
    if (length(spec_args) == 0L) {
        return(NULL)
    }
    return(make_call_code("rjd3toolkit::set_estimate", spec_args))
}

automodel_to_args <- function(x) {
    spec_args <- x$regarima$automodel
    spec_args$acceptdefault <- spec_args$acceptdef
    spec_args$acceptdef <- NULL
    spec_args$ljungboxlimit <- spec_args$ljungbox
    spec_args$ljungbox <- NULL
    spec_args$reducecv <- spec_args$predcv
    spec_args$predcv <- NULL
    spec_args$fct <- NULL

    return(spec_args)
}

rev_set_automodel <- function(x, default_spec = NULL) {
    if (is.null(default_spec)) {
        default_spec <- rjd3x13::x13_spec()
    }
    spec_args <- drop_default_args(
        args = automodel_to_args(x),
        defaults = automodel_to_args(default_spec)
    )
    if (length(spec_args) == 0L) {
        return(NULL)
    }
    return(make_call_code("rjd3toolkit::set_automodel", spec_args))
}

arima_to_args <- function(x) {
    spec_args <- c(x$regarima$arima, x$regarima$regression$mean)
    spec_args$mean <- spec_args$value
    spec_args$value <- NULL
    spec_args$mean.type <- spec_args$type
    spec_args$type <- NULL
    if ("phi" %in% names(spec_args) && is.null(spec_args$phi)) {
        spec_args$p <- NULL
    } else if (is.null(spec_args$phi)) {
        spec_args$p <- 0L
    } else {
        spec_args$p <- ncol(spec_args$phi)
        spec_args$coef <- c(spec_args$coef, as.numeric(spec_args$phi[1L, ]))
        spec_args$coef.type <- c(
            spec_args$coef.type,
            as.character(spec_args$phi[2L, ])
        )
    }
    if ("theta" %in% names(spec_args) && is.null(spec_args$theta)) {
        spec_args$q <- NULL
    } else if (is.null(spec_args$theta)) {
        spec_args$q <- 0L
    } else {
        spec_args$q <- ncol(spec_args$theta)
        spec_args$coef <- c(spec_args$coef, as.numeric(spec_args$theta[1L, ]))
        spec_args$coef.type <- c(
            spec_args$coef.type,
            as.character(spec_args$theta[2L, ])
        )
    }
    if ("bphi" %in% names(spec_args) && is.null(spec_args$bphi)) {
        spec_args$bp <- NULL
    } else if (is.null(spec_args$bphi)) {
        spec_args$bp <- 0L
    } else {
        spec_args$bp <- ncol(spec_args$bphi)
        spec_args$coef <- c(spec_args$coef, as.numeric(spec_args$bphi[1L, ]))
        spec_args$coef.type <- c(
            spec_args$coef.type,
            as.character(spec_args$bphi[2L, ])
        )
    }
    if ("btheta" %in% names(spec_args) && is.null(spec_args$btheta)) {
        spec_args$bq <- NULL
    } else if (is.null(spec_args$btheta)) {
        spec_args$bq <- 0L
    } else {
        spec_args$bq <- ncol(spec_args$btheta)
        spec_args$coef <- c(spec_args$coef, as.numeric(spec_args$btheta[1L, ]))
        spec_args$coef.type <- c(
            spec_args$coef.type,
            as.character(spec_args$btheta[2L, ])
        )
    }
    spec_args$phi <- NULL
    spec_args$theta <- NULL
    spec_args$bphi <- NULL
    spec_args$btheta <- NULL
    spec_args$period <- NULL

    return(spec_args)
}

rev_set_arima <- function(x, default_spec = NULL) {
    if (is.null(default_spec)) {
        default_spec <- rjd3x13::x13_spec()
    }
    all_args <- arima_to_args(x)
    spec_args <- drop_default_args(
        args = all_args,
        defaults = arima_to_args(default_spec)
    )
    # set_arima() splits `coef`/`coef.type` according to `p`, `q`, `bp` and
    # `bq` taken from the call (NA being interpreted as 0): the six arguments
    # are coupled and must be redefined together.
    spec_args <- restore_group(
        args = spec_args,
        all_args = all_args,
        group = c("p", "q", "bp", "bq", "coef", "coef.type")
    )
    if (length(spec_args) == 0L) {
        return(NULL)
    }
    return(make_call_code("rjd3toolkit::set_arima", spec_args))
}

benchmarking_to_args <- function(x) {
    spec_args <- x$benchmarking
    if (!is.null(spec_args$target)) {
        spec_args$target <- switch(
            spec_args$target,
            TARGET_CALENDARADJUSTED = "CALENDARADJUSTED",
            TARGET_ORIGINAL = "ORIGINAL",
            NA
        )
    }
    if (!is.null(spec_args$bias)) {
        spec_args$bias <- switch(
            spec_args$bias,
            BIAS_MULTIPLICATIVE = "MULTIPLICATIVE",
            BIAS_ADDITIVE = "ADDITIVE",
            BIAS_NONE = "NONE",
            NA
        )
    }

    return(spec_args)
}

rev_set_benchmarking <- function(x, default_spec = NULL) {
    if (is.null(default_spec)) {
        default_spec <- rjd3x13::x13_spec()
    }
    spec_args <- drop_default_args(
        args = benchmarking_to_args(x),
        defaults = benchmarking_to_args(default_spec)
    )
    if (length(spec_args) == 0L) {
        return(NULL)
    }
    return(make_call_code("rjd3toolkit::set_benchmarking", spec_args))
}

outlier_detection_to_args <- function(x) {
    spec_args <- c(x$regarima$outlier, x$regarima$outlier$span)
    spec_args$outliers.type <- vapply(
        X = spec_args$outliers,
        FUN = "[[",
        FUN.VALUE = character(1L),
        "type"
    )
    spec_args$critical.value <- vapply(
        X = spec_args$outliers,
        FUN = "[[",
        FUN.VALUE = numeric(1L),
        "va"
    )
    spec_args$outliers <- NULL
    spec_args$span <- NULL
    spec_args$tc.rate <- spec_args$monthlytcrate
    spec_args$monthlytcrate <- NULL
    spec_args$span.type <- spec_args$type
    spec_args$type <- NULL

    return(spec_args)
}

rev_set_outlier <- function(x, default_spec = NULL) {
    if (is.null(default_spec)) {
        default_spec <- rjd3x13::x13_spec()
    }
    all_args <- outlier_detection_to_args(x)
    spec_args <- drop_default_args(
        args = all_args,
        defaults = outlier_detection_to_args(default_spec)
    )
    # set_outlier() rebuilds the outliers list from `outliers.type` and
    # `critical.value` only when `outliers.type` is redefined: the two
    # arguments are coupled and must be redefined together.
    spec_args <- restore_group(
        args = spec_args,
        all_args = all_args,
        group = c("outliers.type", "critical.value")
    )
    # `defva` can only be redefined through `critical.value[1]`:
    # * when only `defva` differs from the default, `critical.value` is
    #   redefined as the scalar `defva` (the outliers list is left alone);
    # * an empty `critical.value` must not be redefined, as it would set
    #   `defva` to NA.
    if (
        "defva" %in% names(spec_args) && !"critical.value" %in% names(spec_args)
    ) {
        spec_args$critical.value <- spec_args$defva
    }
    if (
        "critical.value" %in%
            names(spec_args) &&
            length(spec_args$critical.value) == 0L
    ) {
        spec_args$critical.value <- NULL
    }
    spec_args$defva <- NULL
    if (length(spec_args) == 0L) {
        return(NULL)
    }
    return(make_call_code("rjd3toolkit::set_outlier", spec_args))
}

td_to_args <- function(x) {
    spec_args <- x$regarima$regression$td

    if (!is.null(spec_args$lpcoefficient)) {
        spec_args$leapyear.coef <- spec_args$lpcoefficient$value
        spec_args$leapyear.coef.type <- spec_args$lpcoefficient$type
    }
    spec_args$lpcoefficient <- NULL

    if (!is.null(spec_args$tdcoefficients)) {
        spec_args$coef <- as.numeric(spec_args$tdcoefficients[1L, ])
        if (!all(is.na(spec_args$coef)) && all(spec_args$coef == 0L)) {
            spec_args$coef <- NULL
        }
        spec_args$coef.type <- as.character(spec_args$tdcoefficients[2L, ])
    }
    spec_args$tdcoefficients <- NULL

    spec_args$calendar.name <- spec_args$holidays
    spec_args$holidays <- NULL

    spec_args$automatic <- switch(
        spec_args$auto,
        AUTO_NO = "UNUSED",
        gsub(
            x = spec_args$auto,
            pattern = "AUTO_",
            replacement = "",
            fixed = TRUE
        )
    )
    spec_args$auto <- NULL
    spec_args$option <- switch(
        spec_args$td,
        TD7 = "TradingDays",
        TD2 = "WorkingDays",
        gsub(x = spec_args$td, pattern = "TD_", replacement = "", fixed = TRUE)
    )
    spec_args$td <- NULL
    spec_args$leapyear <- spec_args$lp
    spec_args$lp <- NULL

    if (
        spec_args$option == "NONE" &&
            (length(spec_args$users) == 0L || is.null(spec_args$users)) &&
            !nzchar(spec_args$calendar.name) &&
            is.null(spec_args$coef)
    ) {
        spec_args$stocktd <- spec_args$w
    }
    spec_args$w <- NULL

    spec_args$uservariable <- spec_args$users
    spec_args$users <- NULL
    spec_args$ptest1 <- NULL
    spec_args$ptest2 <- NULL

    return(spec_args)
}

rev_set_tradingdays <- function(x, default_spec = NULL) {
    if (is.null(default_spec)) {
        default_spec <- rjd3x13::x13_spec()
    }
    spec_args <- drop_default_args(
        args = td_to_args(x),
        defaults = td_to_args(default_spec)
    )
    if (length(spec_args) == 0L) {
        return(NULL)
    }
    return(make_call_code("rjd3toolkit::set_tradingdays", spec_args))
}

#' @title Reverse Engineering of rjd3 Specifications
#'
#' @description
#' This family of functions reconstructs executable R code from a X13
#' specification object.
#' the generated code uses only the packages \{rjd3toolkit\} and \{rjd3x13\}.
#'
#' The main entry point is `rev_spec()`, which aggregates all reverse-generating
#'  helpers.
#'
#' @param x A JDemetra+ specification object
#'
#' @details
#'
#' The functions are taking a specification (argument `x` ) as input and returns
#'  A corresponding code that generates the object `x`.
#'
#' `rev_spec()` is the main function and calls all other helper functions
#' (`rev_XXX`). These helper functions (auxiliary functions) do NOT provide
#' sufficient code to reproduce the specification, but only the part dedicated
#' to them (outliers, trading days regressors, x11 filters, etc.).
#'
#' The generated code is not unique: different codes can generate the same
#' specification.
#'
#' The generated pipeline always starts from the default specification
#' `rjd3x13::x13_spec()` (the `RSA4` preset). The returned code only contains
#' the differences between `x` and this default specification: a `set_XXX()`
#' call is omitted when the corresponding part of the specification is
#' unchanged, and within each call only the arguments whose value differs
#' from the default one are redefined. This produces the most compact code
#' that reproduces the specification from `x13_spec()`.
#'
#' When the specification is equal to the default one, `rev_spec()` simply
#' returns `rjd3x13::x13_spec()`.
#'
#' @returns
#' Each `rev_XXX()` function returns a character string containing executable R
#' code, or `NULL` when the corresponding part of the specification is equal to
#' the default one.
#' `rev_spec()` returns a complete multi-line pipeline.
#'
#' @examplesIf rjd3jars::check_java_version(silent = TRUE)
#'
#' spec_init <- rjd3x13::x13_spec("RSA3") |>
#'     rjd3toolkit::set_basic(type = "All") |>
#'     rjd3toolkit::set_automodel(enabled = FALSE)
#' code <- rev_spec(spec_init)
#' cat(code)
#' spec_rebuilt <- eval(parse(text = code))
#'
#' @name translate-spec
#'
#' @export
rev_spec <- function(x) {
    default_spec <- rjd3x13::x13_spec()

    calls <- c(
        rev_add_outlier(x, default_spec),
        rev_add_ramp(x, default_spec),
        rev_add_usrdefvar(x, default_spec),
        rev_set_x11(x, default_spec),
        rev_set_automodel(x, default_spec),
        rev_set_arima(x, default_spec),
        rev_set_transform(x, default_spec),
        rev_set_easter(x, default_spec),
        rev_set_basic(x, default_spec),
        rev_set_estimate(x, default_spec),
        rev_set_outlier(x, default_spec),
        rev_set_tradingdays(x, default_spec),
        rev_set_benchmarking(x, default_spec)
    )

    if (length(calls) == 0L) {
        return("rjd3x13::x13_spec()")
    }

    code <- paste(calls, collapse = " |>\n") |>
        paste("rjd3x13::x13_spec() |>\n", ... = _) |>
        gsub(pattern = "\n", replacement = "\n\t", fixed = TRUE)

    return(code)
}
