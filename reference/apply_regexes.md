# Apply a Regex Dictionary to Data

Reads your data from a CSV file, loads an XLSX file containing the regex
dictionary, and applies the regex patterns for binary coding. The XLSX
file should have columns "code" and "regex". If a code appears multiple
times, all its regexes will be combined. The final coded output is saved
as an XLSX file.

## Usage

``` r
apply_regexes(
  file_path,
  text_column,
  dictionary_file,
  output_file = "coded_data.xlsx"
)
```

## Arguments

- file_path:

  Path to the CSV file containing your data.

- text_column:

  Name of the column containing text to be analyzed.

- dictionary_file:

  Path to the XLSX file with the regex dictionary.

- output_file:

  Name of the XLSX file where binary-coded results will be saved.
