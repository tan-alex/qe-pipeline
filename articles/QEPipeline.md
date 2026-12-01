# Getting started

This walks through the pipeline on RescuShell, a set of chat logs from a
virtual engineering internship where students design an exoskeleton for
rescue workers. The data ships with the package, along with a codebook
and regex list that GPT drafted for it, so everything below except the
GPT steps runs offline.

``` r

library(QEPipeline)

dir <- system.file("extdata/RescuShell", package = "QEPipeline")
data_file <- file.path(dir, "RSdata.csv")
codebook_file <- file.path(dir, "codebook.xlsx")
regex_file <- file.path(dir, "regex_list.xlsx")
```

## 1. Look for topics

An LDA topic model gives a quick sense of what the data is about.
[`describe_topics()`](https://tan-alex.github.io/qe-pipeline/reference/describe_topics.md)
turns the topics into text that can be added to the context for GPT.

``` r

topics <- lda_topics(read.csv(data_file), "text", k = 5, seed = 1)
cat(describe_topics(topics))
#> Topics found with LDA:
#> Topic 1: good, one, rom, nicd, also, safety, interval, yes, use, can
#> Topic 2: best, payload, just, one, agility, recharge, agree, well, nicd, cost
#> Topic 3: prototypes, think, will, payload, can, safety, recharge, yes, material, agility
#> Topic 4: think, rom, notebook, safety, agree, batch, sensor, like, power, design
#> Topic 5: agility, think, best, prototypes, payload, actuator, one, like, design, recharge
```

## 2. Draft a codebook and regexes with GPT

These steps call the OpenAI API, so they need a key. Any
OpenAI-compatible endpoint works through the `qepipeline.model` and
`qepipeline.base_url` options.

``` r

set_api_key("YOUR_KEY")
options(qepipeline.model = "gpt-4o")

context <- "Chat logs from RescuShell, a virtual internship where engineering students
design an exoskeleton for rescue workers while balancing requests from consultants."

brainstorm_codes(data_file, "text", context, output_file = "codebook.xlsx")

draft_regexes(
  file_path = data_file,
  text_column = "text",
  codebook_file = "codebook.xlsx",
  dictionary_file = "regex_list.xlsx",
  context = context
)
```

Review both files before moving on. The codebook and regex list used
below are the ones GPT drafted for this data.

``` r

readxl::read_excel(codebook_file)
#> # A tibble: 7 × 2
#>   code                  definition                                              
#>   <chr>                 <chr>                                                   
#> 1 CommunicationWithTeam Indicates if the text reflects communication or coordin…
#> 2 DesignProcess         Indicates if the text discusses the steps or procedures…
#> 3 TechnicalDiscussion   Indicates if the text engages in deep technical deliber…
#> 4 DecisionMaking        Indicates if the text discusses the decision-making pro…
#> 5 UtilizingResources    Indicates if the text shows use of provided resources s…
#> 6 PerformanceTradeoff   Indicates if the text shows weighing of performance tra…
#> 7 ProblemSolving        Indicates if the text shows troubleshooting or overcomi…
head(readxl::read_excel(regex_file))
#> # A tibble: 6 × 2
#>   code                  regex                    
#>   <chr>                 <chr>                    
#> 1 CommunicationWithTeam thanks                   
#> 2 CommunicationWithTeam Hi @                     
#> 3 CommunicationWithTeam good luck                
#> 4 CommunicationWithTeam @[a-zA-Z0-9-.]*:         
#> 5 CommunicationWithTeam @[a-zA-Z0-9@]*[[:space:]]
#> 6 CommunicationWithTeam ^I agree
```

## 3. Code the data

``` r

coded <- apply_regexes(data_file, "text", regex_file, output_file = tempfile(fileext = ".xlsx"))
#> Warning: One or more parsing issues, call `problems()` on your data frame for details,
#> e.g.:
#>   dat <- vroom(...)
#>   problems(dat)
#> Rows: 3824 Columns: 13
#> ── Column specification ────────────────────────────────────────────────────────
#> Delimiter: ","
#> chr (8): UserName, Condition, C.Level.Pre, C.Change, Timestamp, GroupName, G...
#> dbl (5): CONFIDENCE.Pre, CONFIDENCE.Post, CONFIDENCE.Change, ActivityNumber,...
#> 
#> ℹ Use `spec()` to retrieve the full column specification for this data.
#> ℹ Specify the column types or set `show_col_types = FALSE` to quiet this message.
#> Base rates:
#>                                        Code   Base_Rate
#> CommunicationWithTeam CommunicationWithTeam 0.169456067
#> DecisionMaking               DecisionMaking 0.001569038
#> DesignProcess                 DesignProcess 0.115324268
#> PerformanceTradeoff     PerformanceTradeoff 0.006799163
#> ProblemSolving               ProblemSolving 0.004707113
#> TechnicalDiscussion     TechnicalDiscussion 0.017520921
#> UtilizingResources       UtilizingResources 0.003138075
#> Coded data saved to '/tmp/RtmpFw0DKs/file1dfb1011173d.xlsx'.
```

### Or train a classifier

Regexes are cheap and easy to read, but miss phrasing they don’t list. A
fine-tuned BERT-style model is another option, and once trained it codes
data locally at no cost per line. GPT pre-labels a sample, a person
corrects it, and the model learns from the corrected labels. This needs
Python with `torch` and `transformers`.

``` r

data <- read.csv(data_file)
label_sample(data, "text", codebook_file, n = 500, output_file = "labels.xlsx")

# Correct labels.xlsx by hand, then
fit <- train_classifier("labels.xlsx", "text", model = "microsoft/deberta-v3-small")
fit$agreement  # kappa against the held-out human labels

coded <- classify(data, "text", fit$model_dir)
```

[`compare_codes()`](https://tan-alex.github.io/qe-pipeline/reference/compare_codes.md)
gives the same agreement table for any two sets of codes, such as regex
codes against a person’s.

## 4. Check the codes

Before trusting a code, a person should rate a sample of lines.
[`derive()`](https://tan-alex.github.io/qe-pipeline/reference/derive.md)
shows what the error rates you will accept mean for precision, recall
and kappa, and
[`ps_kappa()`](https://tan-alex.github.io/qe-pipeline/reference/ps_kappa.md)
gives the sample size needed to show kappa is above a threshold.

``` r

base_rate <- mean(coded$DesignProcess)
derive(list(b1 = base_rate, FDR = 0.05, FOR = 0.05))[c("precision", "recall", "kappa")]
#> $precision
#> [1] 0.9500008
#> 
#> $recall
#> [1] 0.712379
#> 
#> $kappa
#> [1] 0.7859999
ps_kappa(0.65, base_rate)
#> $n
#> [1] 52
#> 
#> $power
#> [1] 0.2267456
#> 
#> $cost
#> [1] 229.3319
```

[`run_app()`](https://tan-alex.github.io/qe-pipeline/reference/run_app.md)
opens a Shiny app for doing the rating itself.

## 5. Epistemic Network Analysis

Build an ENA model with a means rotation between the two game
conditions, then move the nodes onto a circle so the vertical spread is
easier to read.

``` r

codes <- unique(readxl::read_excel(regex_file)$code)
coded <- as.data.frame(coded)

acc <- rENA::ena.accumulate.data(
  units = coded[, c("Condition", "UserName")],
  conversation = coded[, c("Condition", "GroupName")],
  codes = coded[, codes],
  window.size.back = 4
)
set <- rENA::ena.make.set(
  acc,
  rotation.by = rENA::ena.rotate.by.mean,
  rotation.params = list(
    acc$meta.data$Condition == "FirstGame",
    acc$meta.data$Condition == "SecondGame"
  )
)
set <- move_nodes_to_unit_circle_vertically(set)
```

``` r

nodes <- as.data.frame(set$rotation$nodes)
units <- as.data.frame(set$model$centroids)
first <- set$meta.data$Condition == "FirstGame"
r <- max(sqrt(nodes$MR1^2 + nodes$SVD2^2))
scale <- r / max(abs(c(units$MR1, units$SVD2)))

plot(nodes$MR1, nodes$SVD2, pch = 19, asp = 1,
     xlim = c(-r, r) * 1.3, ylim = c(-r, r) * 1.2, xlab = "MR1", ylab = "SVD2")
symbols(0, 0, circles = r, add = TRUE, inches = FALSE, fg = "grey")
text(nodes$MR1, nodes$SVD2, nodes$code, pos = 3, cex = 0.7)
points(units$MR1 * scale, units$SVD2 * scale, col = ifelse(first, "red", "blue"), cex = 0.6)
legend("bottomright", c("First game", "Second game"), col = c("red", "blue"), pch = 1, bty = "n")
```

![](QEPipeline_files/figure-html/unnamed-chunk-10-1.png)

Centroids are scaled up to the size of the circle so both fit on one
plot.

## 6. Cluster the units

[`cluster_units()`](https://tan-alex.github.io/qe-pipeline/reference/cluster_units.md)
runs k-means on each unit’s connection weights (or on its position in
the ENA space), and
[`plot_clusters()`](https://tan-alex.github.io/qe-pipeline/reference/plot_clusters.md)
shows the result in 3D.

``` r

clusters <- cluster_units(set, k = 2, seed = 123)
table(clusters$Condition, clusters$cluster)
#>             
#>               1  2
#>   FirstGame  14 12
#>   SecondGame 18  4
```

To add the clusters to your own metadata, join on the unit columns, e.g.
`merge(metadata, clusters[c("UserName", "cluster")], by = "UserName")`.

## Parsing your own transcripts

For interview or focus group transcripts in PDF or text form,
[`process_files()`](https://tan-alex.github.io/qe-pipeline/reference/process_files.md)
and
[`process_pdfs_dynamic()`](https://tan-alex.github.io/qe-pipeline/reference/process_pdfs_dynamic.md)
turn them into a table with one row per speaker turn, and
[`contextify()`](https://tan-alex.github.io/qe-pipeline/reference/contextify.md)
summarizes a study description into context for the GPT prompts.
