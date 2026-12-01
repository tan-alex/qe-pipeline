# Process multiple files and compile extracted text.

Iterates through all PDF, DOCX, and TXT files in a specified directory,
extracting structured text using the specified delimiter and header
size, and saving the results as a CSV file.

## Usage

``` r
process_files(folder_path, output_file, delimiter, header_size)
```

## Arguments

- folder_path:

  The directory containing files to process.

- output_file:

  The file path for the output CSV file.

- delimiter:

  A character string used to separate the speaker name and text. Default
  is " – " (space, en-dash, space).

- header_size:

  An integer specifying the number of header lines to skip before
  parsing dialogue.

## Value

Saves extracted data to a CSV file and prints a success message.
