# Evaluate Regex Hits for Each Code

Given a data frame, a text column, and a regex dictionary (an R list
where each key is a code and its value is a vector of regex patterns),
this function adds a new column for each code indicating the specific
regex patterns that matched each line of text.

## Usage

``` r
evaluate_regex_hits(data, text_column, regex_dict)
```

## Arguments

- data:

  A data frame containing the text data.

- text_column:

  A character string with the name of the column containing text.

- regex_dict:

  An R list of regex patterns (keys are codes, values are vectors of
  patterns).

## Value

The original data frame with additional columns (one per code)
containing the matching regexes.
