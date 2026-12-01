# Process multiple PDF files with dynamic structure detection.

Iterates through all PDF files in a specified directory, extracting
structured text using the dynamic parser, and saves the results as a CSV
file.

## Usage

``` r
process_pdfs_dynamic(folder_path, output_file)
```

## Arguments

- folder_path:

  The directory containing PDF files to process.

- output_file:

  The file path for the output CSV file.

## Value

Saves extracted data to a CSV file and prints a success message.
