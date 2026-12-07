
<!-- README.md is generated from README.Rmd. Please edit that file -->

# {rjd3production} <a href="https://rjdverse.github.io/rjd3production/"><img src="man/figures/logo.png" align="right" height="150" style="float:right; height:150px;"/></a>

<!-- badges: start -->

[![CRAN
status](https://www.r-pkg.org/badges/version/rjd3production)](https://CRAN.R-project.org/package=rjd3production)

[![R-CMD-check](https://github.com/InseeFr/rjd3production/actions/workflows/R-CMD-check.yml/badge.svg)](https://github.com/InseeFr/rjd3production/actions/workflows/R-CMD-check.yml)
[![lint](https://github.com/InseeFr/rjd3production/actions/workflows/lint.yml/badge.svg)](https://github.com/InseeFr/rjd3production/actions/workflows/lint.yml)
[![GH Pages
built](https://github.com/InseeFr/rjd3production/actions/workflows/pkgdown.yml/badge.svg)](https://github.com/InseeFr/rjd3production/actions/workflows/pkgdown.yml)
[![Codecov test
coverage](https://codecov.io/gh/InseeFr/rjd3production/graph/badge.svg)](https://app.codecov.io/gh/InseeFr/rjd3production)

<!-- badges: end -->

<div data-align="center">

## [🇫🇷 README en français](#présentation) \| [🇬🇧 README in english](#overview)

</div>

### Présentation

**{rjd3production}** aide les producteurs de données CVS-CJO à mettre en
place des chaînes de production en utilisant
[JDemetra+](https://jdemetra.org/).

Pour plus d’information sur les processus de production de données
désaisonnalisées consulter <https://prod.jdemetra.org/>

Les utilisateurs de l’interface graphique peuvent automatiser un grand
nombre d’opérations intensives en “clics”.

Il permet notamment de :

- Identifier des SA-Items par leur nom

- Créer un calendrier français et des régresseurs de calendrier
  compatibles avec JDemetra+

- Sélectionner le jeux de regresseurs de calendrier optimal pour une ou
  plusieurs séries

- Manipuler les régresseurs de calendrier et les outliers d’un Workspace
  JDemetra+ selon la dynamique suivante:

  - Les fonctions `import_XXX()` et `export_XXX()` permettent de
    convertir les data.frame contenant les outliers et régresseurs de
    calendrier en fichiers et inversement

  - Les fonctions `retrieve_XXX()` et `assign_XXX()` permettent
    d’extraire (resp. d’assigner) les outliers et régresseurs de
    calendrier d’un workspace

``` mermaid

flowchart LR
    %% Objects
    WS["WS<br/>(JDemetra+<br/>workspace)"]
    DF_OUT["outliers_df<br/>(data.frame)"]
    DF_TD["td_df<br/>(data.frame)"]
    YAML_OUT["outliers YAML<br/>(outliers_&lt;ws_name&gt;.yml)"]
    YAML_TD["TD YAML<br/>(td_&lt;ws_name&gt;.yml)"]
    SERIES["Series<br/>(time series data)"]

    %% Outliers workflow
    DF_OUT -->|"assign_outliers()"| WS
    WS -->|"retrieve_outliers()"| DF_OUT
    DF_OUT -->|"export_outliers()"| YAML_OUT
    YAML_OUT -->|"import_outliers()"| DF_OUT

    %% TD workflow
    SERIES -->|"select_td()"| DF_TD
    WS -->|"retrieve_td()"| DF_TD
    DF_TD -->|"export_td()"| YAML_TD
    YAML_TD -->|"import_td()"| DF_TD
    DF_TD -->|"assign_td()"| WS

    %% Styles
    classDef ws fill:#e6f2ff,stroke:#4a7ebb,stroke-width:1px;
    classDef df fill:#e9f7ef,stroke:#2e8b57,stroke-width:1px;
    classDef yaml fill:#fff3e0,stroke:#cc8400,stroke-width:1px;
    classDef series fill:#f5e6ff,stroke:#7a3db8,stroke-width:1px;

    class WS ws
    class DF_OUT,DF_TD df
    class YAML_OUT,YAML_TD yaml
    class SERIES series
```

## Installation

**{rjd3production}** s’appuie sur le package
[**{rJava}**](https://CRAN.R-project.org/package=rJava)

L’exécution des packages rjd3 nécessite **Java 21 ou plus**. La manière
de mettre en place une telle configuration dans R est expliquée
[ici](https://doc.jdemetra.org/#Rconfig).

### Latest release

Pour obtenir la dernière release :

- Depuis le CRAN :

``` r
install.packages("rjd3production")
```

- Depuis GitHub :

``` r
# install.packages("remotes")
remotes::install_github("InseeFr/rjd3production@*release")
```

- De
  [r-universe](https://TanguyBarthelemy.r-universe.dev/rjd3production) :

``` r
install.packages("rjd3production", repos = c("https://TanguyBarthelemy.r-universe.dev", "https://cloud.r-project.org"))
```

### Version de développement

Vous pouvez installer la version de développement de
**{rjd3production}** depuis \[GitHub\] (<https://github.com/>) avec :

``` r
# install.packages("remotes")
remotes::install_github("InseeFr/rjd3production")
```

<!-- ### Usage -->

<!-- #### Chargement du package -->

<!-- ```{r fr-loading-rjd3production, eval = TRUE} -->

<!-- library("rjd3production") -->

<!-- ``` -->

### Overview

**{rjd3production}** helps setting up a production process of seasonally
adjusted (SA) data with [JDemetra+](https://jdemetra.org/).

Form more information on this type of statistical production check out
<https://prod.jdemetra.org/>.

Users of the Graphical User Interface can automate many operations which
would otherwise be click-intensive.

In particular, it allows to:

- Identify SA-items by name

- Create JDemetra+-compatible (French) calendars and calendar regressors

- Select optimal calendar regressors for one or several series

- Wrangle calendar regressors and outliers in a workspace with the
  following dynamics:

  - The `import_XXX()` and `export_XXX()` functions convert data.frames
    containing calendar outliers and regressors into files, and vice
    versa.
  - The `retrieve_XXX()` and `assign_XXX()` functions extract (resp.
    assign) calendar outliers and regressors from a workspace.

``` mermaid

flowchart LR
    %% Objects
    WS["WS<br/>(JDemetra+<br/>workspace)"]
    DF_OUT["outliers_df<br/>(data.frame)"]
    DF_TD["td_df<br/>(data.frame)"]
    YAML_OUT["outliers YAML<br/>(outliers_&lt;ws_name&gt;.yml)"]
    YAML_TD["TD YAML<br/>(td_&lt;ws_name&gt;.yml)"]
    SERIES["Series<br/>(time series data)"]

    %% Outliers workflow
    DF_OUT -->|"assign_outliers()"| WS
    WS -->|"retrieve_outliers()"| DF_OUT
    DF_OUT -->|"export_outliers()"| YAML_OUT
    YAML_OUT -->|"import_outliers()"| DF_OUT

    %% TD workflow
    SERIES -->|"select_td()"| DF_TD
    WS -->|"retrieve_td()"| DF_TD
    DF_TD -->|"export_td()"| YAML_TD
    YAML_TD -->|"import_td()"| DF_TD
    DF_TD -->|"assign_td()"| WS

    %% Styles
    classDef ws fill:#e6f2ff,stroke:#4a7ebb,stroke-width:1px;
    classDef df fill:#e9f7ef,stroke:#2e8b57,stroke-width:1px;
    classDef yaml fill:#fff3e0,stroke:#cc8400,stroke-width:1px;
    classDef series fill:#f5e6ff,stroke:#7a3db8,stroke-width:1px;

    class WS ws
    class DF_OUT,DF_TD df
    class YAML_OUT,YAML_TD yaml
    class SERIES series
```

### Installation

**{rjd3production}** relies on the
[**{rJava}**](https://CRAN.R-project.org/package=rJava) package

Running rjd3 packages requires **Java 21 or higher**. Instructions on
how to set up this configuration in R are available
[here](https://doc.jdemetra.org/#Rconfig).

To get the latest release:

- From CRAN :

``` r
install.packages("rjd3production")
```

- From GitHub:

``` r
# install.packages("remotes")
remotes::install_github("InseeFr/rjd3production@*release")
```

- From
  [r-universe](https://TanguyBarthelemy.r-universe.dev/rjd3production):

``` r
install.packages("rjd3production", repos = c("https://TanguyBarthelemy.r-universe.dev", "https://cloud.r-project.org"))
```

### Development version

You can install the development version of **{rjd3production}** from
[GitHub](https://github.com/) with:

``` r
# install.packages("remotes")
remotes::install_github("InseeFr/rjd3production")
```

<!-- ### Usage -->

<!-- #### Loading the package -->

<!-- ```{r en-loading-rjd3production, eval = TRUE} -->

<!-- library("rjd3production") -->

<!-- ``` -->
