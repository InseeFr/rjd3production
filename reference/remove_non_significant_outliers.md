# Remove non-significant outliers from a JDemetra+ workspace

This function scans a JDemetra+ workspace (`.xml`) and removes
regression outliers whose p-values are above a given threshold. Both the
estimation specification and the reference specification are updated
accordingly, and the workspace file is saved in place.

Typical use case: after estimation with user pre-specified outliers,
outliers with weak statistical significance (e.g. `p > 0.3`) are dropped
to simplify the regression specification.

## Usage

``` r
remove_non_significant_outliers(
  ws_path,
  threshold = 0.3,
  spec_type = NULL,
  verbose = TRUE
)
```

## Arguments

- ws_path:

  \[[character](https://rdrr.io/r/base/character.html)\] Path to a
  JDemetra+ workspace file (usually with extension `.xml`).

- threshold:

  \[[numeric](https://rdrr.io/r/base/numeric.html)\] Maximum p-value for
  keeping an outlier. Outliers with `Pr(>|t|) > threshold` are removed.
  Default is `0.3`.

- spec_type:

  Character. Indicating the type of spec where the outliers whould be
  extracted. Accepted values : "Reference" or "Estimation".

- verbose:

  Boolean indicating whether to print additional information. Default is
  `TRUE`.

## Value

The function invisibly returns `NULL`, but it **modifies the workspace
file in place** (saved at the same location as `ws_path`).

## Details

The function:

- iterates over all the series (SA-Items) in the workspace,

- identifies outliers in the `regarima` specification,

- checks their p-values in the pre-processing regression summary,

- removes those with p-values above the threshold from both
  `estimationSpec` and, if present, `referenceSpec`,

- saves the workspace file.

## Examples

``` r

library("rjd3workspace")
library("rjd3x13")
library("rjd3toolkit")

# \donttest{
new_spec <- x13_spec() |>
    add_outlier(type = "LS", date = "1990-01-01")
jws <- create_ws_from_data(x = ABS[, 1, drop = FALSE], spec = new_spec)
path_ws <- tempfile(pattern = "ws", fileext = ".xml")
save_workspace(jws, file = path_ws)
#> The workspace will be written to /tmp/RtmpQIPoGk/ws20c0329427de.xml.

# Remove non-significant outliers (p > 0.3) from a workspace
remove_non_significant_outliers(
    path_ws,
    threshold = 0.3,
    spec_type = c("Reference", "Estimation")
)
#> 
#> 🏷 WS  ws20c0329427de 
#> 📌 SAI n° 1 
#> [1] "X0.2.09.10.M"
#>         series            name type       date
#> 1 X0.2.09.10.M LS (1990-01-01)   LS 1990-01-01
#> 💾 Saving WS file
#> The workspace will be written to /tmp/RtmpQIPoGk/ws20c0329427de.xml.
#> A workspace already exists and will be overwritten.
# }
```
