# QEPipeline

[![R-CMD-check](https://github.com/tan-alex/qe-pipeline/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/tan-alex/qe-pipeline/actions/workflows/R-CMD-check.yaml)

**QEPipeline** is an R package that automates qualitative coding for
Quantitative Ethnography. It is meant for people with little experience
in qualitative coding, and makes it quick to analyze focus group
interviews, customer feedback and similar text.

It uses GPT to: - **Parse** interview transcripts into a table with one
row per speaker turn. - **Summarize context** from any documentation
about the data. - **Draft a codebook** of qualitative codes for the data
and research questions. - **Draft regexes** for each code, which are
then applied to code the data.

It also includes: - **An optional BERT classifier** trained on GPT
pre-labels that a person has corrected, as an alternative to regexes. -
**Sampling statistics** for checking codes against a human rater (from
Shaffer & Cai’s *Perfect Sampling*). - **LDA topic modeling** for
exploring the data before drafting a codebook. - **ENA support**,
including k-means clustering of units and moving nodes onto a circle
after a means rotation. - **A Shiny app** that covers drafting and
applying regexes, sample size calculations, code validation and
plausibility checks.

## Installation

``` r

# install.packages("remotes")
remotes::install_github("tan-alex/qe-pipeline")
```

## Usage

``` r

library(QEPipeline)
set_api_key("YOUR_KEY")

context <- contextify("study_description.html")
brainstorm_codes("data.csv", "text", context, output_file = "codebook.xlsx")

# Review codebook.xlsx, then
draft_regexes("data.csv", "text", "codebook.xlsx", dictionary_file = "regex_list.xlsx", context = context)

# Review regex_list.xlsx, then
coded <- apply_regexes("data.csv", "text", "regex_list.xlsx", output_file = "coded_data.xlsx")

# Or do all of this in the app
run_app()
```

The model defaults to `gpt-4o`. To use another model or any
OpenAI-compatible provider:

``` r

options(qepipeline.model = "gpt-4o-mini", qepipeline.base_url = "https://api.openai.com/v1")
```

See the [getting started
guide](https://tan-alex.github.io/qe-pipeline/articles/QEPipeline.html)
for a full walkthrough on the RescuShell data, from regexes to an ENA
model.

## Example data

The RescuShell data in `inst/extdata/RescuShell/` is the example dataset
from [rENA](https://cran.r-project.org/package=rENA). It comes with a
GPT-drafted codebook and regex list.

The package was first built on the Latino National Survey Focus Group
Data, 2006 ([ICPSR 29601](https://doi.org/10.3886/ICPSR29601.v1)). ICPSR
terms don’t allow redistribution, so those transcripts aren’t in this
repo, but you can download the public-use PDFs from ICPSR and parse them
with
[`process_pdfs_dynamic()`](https://tan-alex.github.io/qe-pipeline/reference/process_pdfs_dynamic.md).

## Authors

Alexander Tan, with contributions from
[ashiqwisc](https://github.com/ashiqwisc). The sampling and metric range
functions are by Zhiqiang Cai.

## License

GPL-3. See [LICENSE](https://tan-alex.github.io/qe-pipeline/LICENSE).
