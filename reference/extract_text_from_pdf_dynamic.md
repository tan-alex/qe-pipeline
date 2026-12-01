# Extract and structure text from a PDF file with dynamic structure detection.

Reads a PDF file, uses GPT to detect its structure, and extracts text
accordingly. Identifies speakers and their associated dialogue while
capturing metadata.

## Usage

``` r
extract_text_from_pdf_dynamic(pdf_path)
```

## Arguments

- pdf_path:

  The file path to the PDF document.

## Value

A tibble containing extracted text with columns: Group, Location,
Language, Speaker, and Text.
