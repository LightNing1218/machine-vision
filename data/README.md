# Dataset README

This folder contains the experimental dataset used in the project **Enhancing Machine Visual Reasoning for Reactor Architecture Understanding**. The dataset is designed to evaluate whether multimodal large language models can convert reactor information from scientific literature into editable, parameterized OpenSCAD models.

The dataset contains **10 reactor samples**. Each sample corresponds to one reactor-related literature case and contains the source materials, prompt scripts, and reference files needed for three input-mode experiments: text-only input, text + image input, and full-PDF input.

## Dataset Purpose

The dataset is not a conventional machine-learning dataset with thousands of labeled images. Instead, it is a small, manually curated benchmark for **literature-to-CAD reconstruction**.

Each sample is used to test whether a model can:

1. extract reactor geometry from scientific text, figures, and PDF files;
2. identify reactor components and assembly order;
3. preserve key dimensions and spatial relationships;
4. generate modular OpenSCAD code;
5. add visible part labels and dimension annotations;
6. support comparison with ground-truth or manually guided reference outputs.

## Dataset Location

The dataset should be stored under the `data/` folder.

```text
data/
├── README.md
├── sample1/
├── sample2/
├── sample3/
├── sample4/
├── sample5/
├── sample6/
├── sample7/
├── sample8/
├── sample9/
└── sample10/
```

Each `sampleX/` folder represents one experimental reactor case.

## Standard Sample Structure

Each sample folder follows the same general structure.

```text
data/sampleX/
├── GT_Image_Storage/
├── PDF_Storage/
├── Image_Storage/
├── GT.py
├── PDF_description_en.py
├── text_plus_image_en.py
└── text_description_en.py
```
Both naming systems describe the same dataset logic. The Chinese names are kept here because they match the current local project structure.

## File and Folder Description

| Item | Description |
|---|---|
| `GT_Image_Storage/` | Stores ground-truth or reference figures used for manually guided reconstruction. |
| `PDF_Storage/` | Stores the original literature PDF for the sample. |
| `Image_Storage/` | Stores selected reactor figures used in the text + image experiment. |
| `GT.py` | Ground-truth or manually guided reference generation script. It is used as the reference for later comparison. |
| `PDF_description_en.py` | Gemini API script using the complete PDF file as input. |
| `text_plus_image_en.py` | Gemini API script using manually extracted text plus selected reactor image(s). |
| `text_description_en.py` | Gemini API script using manually extracted text-only reactor descriptions. |

## Input Modes

For each sample, three experimental input modes are tested.

| Input Mode | Script | Input Material | Purpose |
|---|---|---|---|
| Text only | `text_description_en.py` | Manually extracted reactor descriptions | Tests whether text alone can guide CAD reconstruction. |
| Text + image | `text_plus_image_en.py` | Reactor descriptions and selected figures | Tests whether multimodal input improves geometry and annotation reconstruction. |
| Full PDF | `PDF_description_en.py` | Complete scientific paper | Tests whether the model can extract useful reactor information directly from the full paper. |

The final report shows that **text + image input generally performs best**, because it combines semantic description with visual topology and reduces ambiguity compared with text-only or full-PDF input.

## Ground Truth and Reference Files

The `GT.py` file provides the ground-truth or manually guided reference generation for each sample. It is used to evaluate whether the generated OpenSCAD output correctly captures:

- physical parameters;
- reactor geometry;
- component completeness;
- assembly order;
- part labels;
- dimension annotations.

The ground-truth files are not necessarily perfect industrial CAD models. They are reference reconstructions designed for consistent metric comparison.

## Example: Sample 5

One representative sample is based on **tubular electrochemical reactors for the biphasic oxidation of HMF to FDCA**. This sample contains two reactor concepts in one paper:

| Reactor | Description | Key Geometry |
|---|---|---|
| Mixer Electrode Reactor (MER) | Tubular reactor with a twisted-tape working electrode, cylindrical counter electrode, polymer spacer, and PTFE housing. | 30 mm inner tube diameter, 100 mm tube length, 20 mm electrode width, 1.6 mm depth, 40 mm pitch length, 2.75 mm spacer thickness. |
| Swiss-roll Reactor (SRR) | Spiral-wound tubular reactor with nickel foam, PTFE spacer, Pt-coated mesh counter electrode, and PTFE housing. | 20 mm inner tube diameter, 100 mm tube length, 100 × 96 mm nickel foam sheet, 0.8 mm spacer thickness, approximately 2.5 windings. |

This sample is useful because it checks whether the model can separate multiple reactor designs from the same paper and avoid mixing MER and SRR features.

## Expected Generated Outputs

Generated files should not be stored inside the raw sample folders. They should be placed under `results/` to keep the dataset clean.

Recommended output structure:

```text
results/
├── scad/
│   ├── sample1_text.scad
│   ├── sample1_text_image.scad
│   ├── sample1_pdf.scad
│   └── sample1_gt.scad
├── renders/
│   ├── sample1_text.png
│   ├── sample1_text_image.png
│   ├── sample1_pdf.png
│   └── sample1_gt.png
└── evaluation/
    └── sample_scores.csv
```

For all ten samples, the same naming rule should be applied:

```text
sampleX_text.scad
sampleX_text_image.scad
sampleX_pdf.scad
sampleX_gt.scad
```

## Evaluation Metrics

The dataset supports three main evaluation metrics.

| Metric | Meaning |
|---|---|
| ACC-P | Parameter accuracy. Measures whether generated dimensions and variables match the reference description. |
| ACC-G | Graphic accuracy. Measures whether the rendered model has the correct reactor geometry and component arrangement. |
| ACC-A | Annotation accuracy. Measures whether part labels and dimension annotations are correctly placed and named. |

The evaluation compares the three generated outputs of each sample against the corresponding ground-truth/reference file.

## Dataset Usage Workflow

A typical workflow is:

1. Open one sample folder, for example `data/sample5/`.
2. Check the source materials in `PDF_Storage/`, `Image_Storage/`, and `GT_Image_Storage/`.
3. Run `text_description_en.py` to generate the text-only OpenSCAD output.
4. Run `text_plus_image_en.py` to generate the text + image OpenSCAD output.
5. Run `PDF_description_en.py` to generate the full-PDF OpenSCAD output.
6. Run or inspect `GT.py` as the reference output.
7. Save all generated `.scad` files under `results/scad/`.
8. Render the `.scad` files and save images under `results/renders/`.
9. Compare each generated output with the reference using ACC-P, ACC-G, and ACC-A.

## Data Cleaning and GitHub Upload Notes

Before uploading the dataset to GitHub, check the following:

- Remove all hard-coded API keys from Python files.
- Do not upload `.env` files.
- Keep raw PDFs only if copyright and sharing permissions allow it.
- If PDFs cannot be shared, keep metadata or placeholder instructions instead.
- Keep generated outputs in `results/`, not inside `data/sampleX/`.
- Use consistent file names across all ten samples.
- Add a short citation or source note for each literature sample when possible.

Recommended `.gitignore` entries:

```text
.env
__pycache__/
*.pyc
.ipynb_checkpoints/
results/scad/
results/renders/
results/evaluation/
```

If generated results are part of the submitted project, remove the `results/` entries from `.gitignore` or selectively commit only final cleaned outputs.

## Dataset Limitations

This dataset is a feasibility benchmark rather than a large-scale training corpus. Its main limitations are:

- small sample size;
- manual text extraction;
- manually guided ground-truth construction;
- possible inconsistency across reactor papers;
- difficulty representing porous, mesh, or membrane-like structures in simplified OpenSCAD;
- possible ambiguity when one paper contains multiple reactor designs;
- dependence on the quality of selected figures and dimension annotations.

## Recommended Citation Note

If this repository is used in a report or presentation, describe the dataset as:

> A curated ten-sample benchmark of electrochemical reactor literature cases for evaluating multimodal LLM-based reconstruction of editable OpenSCAD reactor models from text, figures, and PDF inputs.

## Summary

The `data/` folder provides the raw and semi-structured experimental materials for the reactor CAD reconstruction workflow. Each sample contains text, image, PDF, and ground-truth/reference resources. Together, the ten samples support a controlled comparison of text-only, text + image, and full-PDF input strategies for multimodal literature-to-CAD generation.
