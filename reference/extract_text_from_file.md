# Extract and structure text from a file.

Reads a file (PDF, DOCX, or TXT), extracts text, and structures it into
a data frame. Identifies speakers and their associated dialogue while
capturing the document title.

## Usage

``` r
extract_text_from_file(file_path, delimiter, header_size)
```

## Arguments

- file_path:

  The file path to the document.

- delimiter:

  A character string used to separate the speaker name and text. Default
  is " – " (space, en-dash, space).

- header_size:

  An integer specifying the number of header lines to skip before
  parsing dialogue. The title is extracted from the first line.

## Value

A tibble containing extracted text with columns: Title, Speaker, and
Text.
