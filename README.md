# Enhancing Machine Visual Reasoning for Reactor Architecture Understanding

This project investigates whether multimodal large language models can reconstruct complex electrochemical reactor architectures from scientific literature and convert them into editable parametric CAD scripts.

The workflow uses scientific text, reactor figures, and full PDF papers as input. A multimodal LLM is then prompted to generate modular OpenSCAD code. The target output is not a photorealistic mesh; the goal is an engineering-oriented CAD reconstruction that preserves component layout, assembly order, key dimensions, and visible annotations.

## Project Motivation

Many chemical reactor designs are stored in papers as paragraphs, schematic figures, exploded views, dimensioned drawings, and complete PDFs. These formats are readable for researchers but difficult for automated reuse. This project explores a reproducible workflow for converting literature-based reactor descriptions into machine-readable, editable CAD code.

Compared with fixed “dumb” B-Rep CAD geometry, OpenSCAD scripts are parameterized and easier to inspect automatically. This makes them suitable for downstream evaluation, revision, and future CAD automation pipelines.

## Research Task

Given one reactor sample from literature, the system should:

1. extract reactor structure from text, figures, or PDF input;
2. identify major physical components;
3. infer assembly logic and spatial arrangement;
4. generate parameterized OpenSCAD code;
5. display part labels and size annotations near the 3D model;
6. keep each physical component in an independent module;
7. support later metric-based evaluation.

## Dataset Organization

The dataset contains ten experimental samples. Each sample corresponds to one reactor-related literature case and follows the same folder layout.

```text
machine vision/
├── assets/
├── data/
│   ├── README.md
│   ├── sample1/
│   ├── sample2/
│   ├── sample3/
│   ├── sample4/
│   ├── sample5/
│   ├── sample6/
│   ├── sample7/
│   ├── sample8/
│   ├── sample9/
│   └── sample10/
├── docs/
│   ├── methodology.md
│   ├── experiment_setup.md
│   └── notes.md
├── notebooks/
├── results/
└── src/
```

This `README.md` is intentionally placed inside the `data/` folder because it mainly explains the sample dataset and input organization. If the repository needs a GitHub homepage preview, copy this file to the repository root as `README.md` as well.

## Standard Sample Folder Structure

Each sample folder is expected to contain the same group of raw inputs, scripts, and backup files.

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

The meaning of each item is:

| File or Folder | Purpose |
|---|---|
| `GT_Image_Storage/` | Ground-truth or reference images used for manually guided reconstruction |
| `PDF_Storage/` | Original literature PDF used for PDF-based input |
| `Image_Storage/` | Selected reactor figures used for text + image input |
| `GT.py` | Ground-truth or manually guided reference generation script |
| `PDF_description_en.py` | Gemini generation script using the full PDF as input |
| `text_plus_image_en.py` | Gemini generation script using manually extracted text plus selected images |
| `text_description_en.py` | Gemini generation script using text-only reactor descriptions |

## Input Modes

Three input modes are tested for each sample.

| Mode | Script | Description | Expected Strength | Main Weakness |
|---|---|---|---|---|
| Text only | `text_description_en.py` | Uses manually extracted reactor descriptions | Clean semantic guidance | Missing visual geometry |
| Text + image | `text_plus_image_en.py` | Uses reactor description plus selected figure(s) | Best balance of structure and visual grounding | Depends on figure quality |
| Full PDF | `PDF_description_en.py` | Uses the complete scientific paper | Broadest source coverage | High noise and possible feature mixing |

The project results show that text + image input performs best overall because it provides both semantic constraints and visual reactor topology.

## Example Case: Sample 5 Tubular Electrochemical Reactors

One representative sample is based on tubular electrochemical reactors for the biphasic oxidation of HMF to FDCA. This sample contains two reactor concepts in the same paper:

- **Mixer Electrode Reactor (MER)**: a PTFE tube reactor using a twisted-tape working electrode, cylindrical counter electrode, and polymer spacer.
- **Swiss-roll Reactor (SRR)**: a spiral-wound tubular reactor using nickel foam, PTFE spacer, platinized titanium mesh, and PTFE housing.

Important geometric information extracted from this sample includes:

| Reactor | Key Components | Key Dimensions |
|---|---|---|
| MER | PTFE housing, twisted working electrode, polymer spacer, Pt-coated mesh counter electrode | 30 mm inner tube diameter, 100 mm tube length, 20 mm electrode width, 1.6 mm depth, 40 mm pitch length, 2.75 mm spacer thickness |
| SRR | PTFE housing, nickel foam working electrode, PTFE spacer, Pt-coated mesh counter electrode | 20 mm inner tube diameter, 100 mm tube length, 100 × 96 mm nickel foam sheet, 0.8 mm spacer thickness, approximately 2.5 windings |

This sample is useful because it tests whether the model can distinguish multiple reactor designs in one paper and avoid mixing MER and SRR features.

## Expected Outputs

Generated outputs should be stored outside the raw sample folders, preferably under `results/`.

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

This separation keeps `data/` for source materials and keeps generated results reproducible.

## Code Safety Note

Before uploading to GitHub, remove all hard-coded API keys from Python files. The local scripts should read the Gemini API key from an environment variable.

Recommended usage:

```python
import os
from google import genai
from dotenv import load_dotenv

load_dotenv()
client = genai.Client(api_key=os.getenv("GEMINI_API_KEY"))
```

Recommended `.gitignore` entries:

```text
.env
__pycache__/
*.pyc
results/scad/
results/renders/
results/evaluation/
```

Do not commit `.env` files, private API keys, or large raw outputs unless they are intentionally part of the released dataset.

## Evaluation Metrics

The generated OpenSCAD models are evaluated using three metrics.

| Metric | Meaning |
|---|---|
| ACC-P | Parameter accuracy: whether generated dimensions and variables match the ground-truth reactor description |
| ACC-G | Graphic accuracy: whether the rendered model has the correct reactor geometry and component arrangement |
| ACC-A | Annotation accuracy: whether part labels and dimension annotations are correctly placed and named |

These metrics compare the three input modes across all ten samples.

## Main Finding

Across the tested reactor samples, text + image input is the most reliable mode for OpenSCAD reconstruction. Text-only input often misses geometry that appears only in figures. Full PDF input contains more information, but it also introduces noise from unrelated figures, reaction mechanisms, tables, references, and experimental results.

## Limitations

The current workflow is a feasibility study. Main limitations include small sample size, API instability, occasional reasoning errors in topology reconstruction, difficulty distinguishing multiple reactors in one paper, simplified porous or mesh structures, and manual ground-truth construction for evaluation.

## Future Work

Future development should focus on expanding the reactor dataset, improving automatic OpenSCAD validation, separating reactor extraction and CAD generation into independent stages, using structured JSON intermediate representations before OpenSCAD generation, and exploring CAD-specific multimodal Transformer models for parametric CAD reconstruction.
