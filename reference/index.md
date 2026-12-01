# Package index

## GPT pipeline

- [`set_api_key()`](https://tan-alex.github.io/qe-pipeline/reference/set_api_key.md)
  : Set the GPT API Key
- [`call_gpt()`](https://tan-alex.github.io/qe-pipeline/reference/call_gpt.md)
  : Call the GPT API
- [`contextify()`](https://tan-alex.github.io/qe-pipeline/reference/contextify.md)
  : Extracts and summarizes dataset descriptions for qualitative coding
- [`brainstorm_codes()`](https://tan-alex.github.io/qe-pipeline/reference/brainstorm_codes.md)
  : Brainstorm Qualitative Codes for Epistemic Network Analysis
  (Codebook Output)
- [`draft_regexes()`](https://tan-alex.github.io/qe-pipeline/reference/draft_regexes.md)
  : Draft a Regex Dictionary Using GPT (XLSX Output)
- [`apply_regexes()`](https://tan-alex.github.io/qe-pipeline/reference/apply_regexes.md)
  : Apply a Regex Dictionary to Data
- [`evaluate_regex_hits()`](https://tan-alex.github.io/qe-pipeline/reference/evaluate_regex_hits.md)
  : Evaluate Regex Hits for Each Code

## Classifier

- [`label_sample()`](https://tan-alex.github.io/qe-pipeline/reference/label_sample.md)
  : Pre-label a sample of lines with GPT
- [`train_classifier()`](https://tan-alex.github.io/qe-pipeline/reference/train_classifier.md)
  : Train a BERT classifier on labeled lines
- [`classify()`](https://tan-alex.github.io/qe-pipeline/reference/classify.md)
  : Code data with a trained classifier
- [`compare_codes()`](https://tan-alex.github.io/qe-pipeline/reference/compare_codes.md)
  : Compare two sets of codes

## Parsing transcripts

- [`process_files()`](https://tan-alex.github.io/qe-pipeline/reference/process_files.md)
  : Process multiple files and compile extracted text.
- [`process_pdfs_dynamic()`](https://tan-alex.github.io/qe-pipeline/reference/process_pdfs_dynamic.md)
  : Process multiple PDF files with dynamic structure detection.
- [`extract_text_from_pdf_dynamic()`](https://tan-alex.github.io/qe-pipeline/reference/extract_text_from_pdf_dynamic.md)
  : Extract and structure text from a PDF file with dynamic structure
  detection.
- [`detect_document_structure()`](https://tan-alex.github.io/qe-pipeline/reference/detect_document_structure.md)
  : Detect document structure using GPT.
- [`extract_text_from_file()`](https://tan-alex.github.io/qe-pipeline/reference/extract_text_from_file.md)
  : Extract and structure text from a file.
- [`parse_title()`](https://tan-alex.github.io/qe-pipeline/reference/parse_title.md)
  : Parse title from header.

## Sampling and metrics

- [`derive()`](https://tan-alex.github.io/qe-pipeline/reference/derive.md)
  : Derive Classification Metrics from Known Quantities using formulas
- [`derive_nle()`](https://tan-alex.github.io/qe-pipeline/reference/derive_nle.md)
  : Derive Classification Metrics from Known Quantities using nle
- [`metric_range()`](https://tan-alex.github.io/qe-pipeline/reference/metric_range.md)
  : Derive the Range of a Classification Metric from Known Quantities
- [`metrics_range()`](https://tan-alex.github.io/qe-pipeline/reference/metrics_range.md)
  : Estimate the range of classification metrics
- [`range_est()`](https://tan-alex.github.io/qe-pipeline/reference/range_est.md)
  : Estimate the Range of a Statistic from a Sample Contingency Matrix
- [`hyper_range()`](https://tan-alex.github.io/qe-pipeline/reference/hyper_range.md)
  : Estimate Confidence Interval for Proportion of Positives in
  Population
- [`calculate_metrics()`](https://tan-alex.github.io/qe-pipeline/reference/calculate_metrics.md)
  : Calculate Classification Metrics
- [`bootstrap_metrics()`](https://tan-alex.github.io/qe-pipeline/reference/bootstrap_metrics.md)
  : Estimate confidence interval and standard error of classification
  metrics from one sample.
- [`baserate_est()`](https://tan-alex.github.io/qe-pipeline/reference/baserate_est.md)
  : Baserate estimate
- [`ps_est_kappa()`](https://tan-alex.github.io/qe-pipeline/reference/ps_est_kappa.md)
  : Perfect sample for kappa estimate
- [`ps_est_proportion()`](https://tan-alex.github.io/qe-pipeline/reference/ps_est_proportion.md)
  : Perfect sample proportion estimate
- [`ps_kappa()`](https://tan-alex.github.io/qe-pipeline/reference/ps_kappa.md)
  : Perfect sample size for kappa test
- [`ps_proportion()`](https://tan-alex.github.io/qe-pipeline/reference/ps_proportion.md)
  : Perfect sample size for proportion test
- [`p_diff()`](https://tan-alex.github.io/qe-pipeline/reference/p_diff.md)
  : Estimate p-value of a metric for from two group samples
- [`n_diff()`](https://tan-alex.github.io/qe-pipeline/reference/N_Diff.md)
  : Estimate p-value of a metric for from two group samples
- [`n_diff_range()`](https://tan-alex.github.io/qe-pipeline/reference/n_diff_range.md)
  : Sample Size Estimation for Group Metric Differences

## Topics and clusters

- [`lda_topics()`](https://tan-alex.github.io/qe-pipeline/reference/lda_topics.md)
  : Find topics with LDA
- [`describe_topics()`](https://tan-alex.github.io/qe-pipeline/reference/describe_topics.md)
  : Describe LDA topics as text
- [`cluster_units()`](https://tan-alex.github.io/qe-pipeline/reference/cluster_units.md)
  : Cluster ENA units with k-means
- [`plot_clusters()`](https://tan-alex.github.io/qe-pipeline/reference/plot_clusters.md)
  : Plot clustered ENA units in 3D

## ENA and app

- [`move_nodes_to_unit_circle_vertically()`](https://tan-alex.github.io/qe-pipeline/reference/move_nodes_to_unit_circle_vertically.md)
  : Move ENA nodes onto a circle
- [`run_app()`](https://tan-alex.github.io/qe-pipeline/reference/run_app.md)
  : Run the QEPipeline app
- [`df`](https://tan-alex.github.io/qe-pipeline/reference/df.md) :
  Formula data: df
