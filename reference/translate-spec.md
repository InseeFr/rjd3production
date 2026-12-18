# Reverse Engineering of rjd3 Specifications

This family of functions reconstructs executable R code from a X13
specification object. the generated code uses only the packages
{rjd3toolkit} and {rjd3x13}.

The main entry point is `rev_spec()`, which aggregates all
reverse-generating helpers.

## Usage

``` r
rev_spec(x)
```

## Arguments

- x:

  A JDemetra+ specification object

## Value

Each `rev_XXX()` function returns a character string containing
executable R code, or `NULL` when the corresponding part of the
specification is equal to the default one. `rev_spec()` returns a
complete multi-line pipeline.

## Details

The functions are taking a specification (argument `x` ) as input and
returns A corresponding code that generates the object `x`.

`rev_spec()` is the main function and calls all other helper functions
(`rev_XXX`). These helper functions (auxiliary functions) do NOT provide
sufficient code to reproduce the specification, but only the part
dedicated to them (outliers, trading days regressors, x11 filters,
etc.).

The generated code is not unique: different codes can generate the same
specification.

The generated pipeline always starts from the default specification
[`rjd3x13::x13_spec()`](https://rjdverse.github.io/rjd3x13/reference/x13_spec.html)
(the `RSA4` preset). The returned code only contains the differences
between `x` and this default specification: a `set_XXX()` call is
omitted when the corresponding part of the specification is unchanged,
and within each call only the arguments whose value differs from the
default one are redefined. This produces the most compact code that
reproduces the specification from
[`x13_spec()`](https://rjdverse.github.io/rjd3x13/reference/x13_spec.html).

When the specification is equal to the default one, `rev_spec()` simply
returns
[`rjd3x13::x13_spec()`](https://rjdverse.github.io/rjd3x13/reference/x13_spec.html).

## Examples

``` r

spec_init <- rjd3x13::x13_spec("RSA3") |>
    rjd3toolkit::set_basic(type = "All") |>
    rjd3toolkit::set_automodel(enabled = FALSE)
code <- rev_spec(spec_init)
cat(code)
#> rjd3x13::x13_spec() |>
#>   rjd3toolkit::set_automodel(
#>      enabled = FALSE
#>  ) |>
#>  rjd3toolkit::set_easter(
#>      test = "NO",
#>      enabled = FALSE
#>  ) |>
#>  rjd3toolkit::set_tradingdays(
#>      test = "NO",
#>      autoadjust = FALSE,
#>      option = "NONE",
#>      leapyear = "NONE",
#>      stocktd = 0L
#>  )
spec_rebuilt <- eval(parse(text = code))
```
