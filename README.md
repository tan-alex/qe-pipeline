# QEPipeline

**QEPipeline** is an R package designed to automate the process of qualitative coding in the context of Quantitative Ethnography for business applications. It is especially useful for users with little to no experience in qualitative coding or research, enabling rapid analysis of focus group interviews, customer feedback, and similar textual data.

## Overview

QEPipeline provides a streamlined workflow—from raw data to analysis-ready outputs—by leveraging modern language models (e.g., GPT4) to:
- **Parse and Structure Data:** Convert raw interview text in document form into a structured csv format as used in Quantitative Ethnography.
- **Contextualize Data:** Summarize data content and background given any form of documentation.
- **Direct Qualitative Analysis:** Generate a list of qualitative codes based on the data, context, and research questions.
- **Automate Coding:** Brainstorm and apply regular expressions (regexes) to automatically tag text data.
- **Epistemic Network Analysis (ENA):** Generate network representations of coded data to support ENA (the ENA step is currently under development).

## Installation

To install from CRAN, use

TODO

_Note: Ensure that your system meets the R package dependencies listed in the DESCRIPTION file._

## Example data

The demo uses the Latino National Survey Focus Group Data, 2006 ([ICPSR 29601](https://doi.org/10.3886/ICPSR29601.v1)). ICPSR terms don't allow redistribution, so the transcripts aren't in this repo. Download the public-use PDFs from ICPSR and put them in `inst/extdata/FocusGroup/` to run `vignettes/Demo.Rmd`.

The RescuShell data in `inst/extdata/RescuShell/` is the example dataset from [rENA](https://cran.r-project.org/package=rENA).

## Pipeline Workflow

The package’s workflow consists of four main steps:

### 1. Data Parsing
- **Objective:** Convert interview data in a raw document format (e.g., `[Speaker] – [Text]\n`) into a structured table.
- **Script:** `InterviewParser.R`
- **Output:** A CSV file (or Excel format) with columns such as `INTERVIEW`, `SPEAKER`, and `TEXT`.

### 2. Context Summarization & Code Generation
- **Objective:** Feed a sample (or the full dataset) into a large language model to generate a set of qualitative binary codes based on provided context and research questions.
- **Scripts:**  
  - `Contextify.R` – Summarizes dataset descriptions using GPT.  
  - `CodeDrafter.R` – Prompts GPT to return potential qualitative codes.
- **Output:** A list of proposed codes to guide the coding process.

### 3. Regex Generation & Application
- **Objective:** Once the user approves the proposed codes, the package uses GPT (with few-shot learning examples) to generate regex patterns that automatically identify code occurrences in the text.
- **Scripts:**  
  - `Regexify.R` – Contains functions to generate regex dictionaries (using default examples from `inst/extdata/few_shot_examples.csv` unless another file is provided) and to apply these regexes to the data.
- **Output:** A coded CSV file where each qualitative code is represented as a binary indicator (1 for presence, 0 for absence).

### 4. Epistemic Network Analysis (ENA)
- **Objective:** Create an ENA model from the coded data. In the current implementation, the process includes means-rotating the ENA so that nodes are scaled vertically to fit onto a circle (retaining the MR-1 coordinates).
- **Script:** `VerticalCircle.R`
- **Note:** This component is still under development.

## File Structure

```
QE-Pipeline/
├── DESCRIPTION           # Package metadata and dependency information
├── LICENSE               # GPL-3 license text (or GPL-3 | file LICENSE)
├── NAMESPACE             # Auto-generated via roxygen2 documentation
├── R/
│   ├── InterviewParser.R # Functions for parsing interview data
│   ├── Contextify.R      # Functions for summarizing document context via GPT
│   ├── CodeDrafter.R     # Functions for generating qualitative codes
│   ├── Regexify.R        # Functions for generating and applying regex-based coding
│   ├── VerticalCircle.R  # Functions for ENA output (currently non-functional)
│   └── CallGPT.R         # Functions for interfacing with the GPT API
├── inst/
│   └── extdata/          # (Optional) Place non-R data files here (e.g., PDFs, HTML files)
|       └── few_shot_examples.csv  # Default few-shot examples for regex generation
├── vignettes/
│   └── Demo.Rmd         # Step-by-step walkthrough from raw data to ENA model
├── data/                # Contains internal R data objects (if any; non-R files should be moved)
└── README.md            # This file
```

## Usage Example

Below is an example workflow using QE-Pipeline functions:

```r
library(QEPipeline)

# Step 1: Parse interview data (ensure your raw file is properly formatted)
parsed_data <- parse_interview("path/to/interview_file.txt")

# Step 2: Generate a context summary and propose qualitative codes
summary <- contextify("path/to/description_file.html")
codes <- brainstorm_codes("parsed_data.csv", "Text", "Focus group data for ENA analysis.")

# Step 3: Generate regex patterns and apply them to code the data
regex_dict <- draft_regexes("parsed_data.csv", "Text", "approved_codes.txt")
apply_regexes("parsed_data.csv", "Text", dictionary_file = "regex_dict.json", output_file = "coded_data.csv")

# Step 4: Create an ENA model (under development)
ena_set <- ena(data = readr::read_csv("coded_data.csv"), 
               codes = names(jsonlite::read_json("regex_dict.json")), 
               units = c("Location", "Group", "Speaker"), 
               conversation = c("Location", "Group"), 
               window.size.back = 4)
```

## Developer Notes

- **Non-functional Components:** The specialized ENA function (`VerticalCircle.R`) is currently under development.
- **Customization:** Users can manually edit the regex dictionary (saved as a JSON file) if needed.
- **License:** This package is distributed under the GPL-3 license.

## Authors

Alexander Tan, with contributions from [ashiqwisc](https://github.com/ashiqwisc).

## License

QE-Pipeline is licensed under GPL-3. See the [LICENSE](LICENSE) file for details.
