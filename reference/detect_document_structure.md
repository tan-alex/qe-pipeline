# Detect document structure using GPT.

This function sends a sample of the document text to GPT and asks it to
describe the structure, including how speaker names are indicated and
how dialogue text follows. It returns a list of suggested parsing rules
(e.g., a delimiter and a regex pattern).

## Usage

``` r
detect_document_structure(sample_text)
```

## Arguments

- sample_text:

  A character string containing a sample of the document text.

## Value

A list containing suggested parsing rules. For example: list(delimiter =
" : ", pattern = "^(\S+)\s\*:\s\*(.\*)\$")
