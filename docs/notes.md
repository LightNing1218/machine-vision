# Notes

## Project Summary

This project tests whether multimodal LLMs can reconstruct complex electrochemical reactor architectures from scientific literature. The target output is editable OpenSCAD code rather than a fixed CAD mesh.

The current repository contains ten sample folders under `data/`. Each sample folder stores the source PDF, selected images, ground-truth reference images, and three Python scripts corresponding to the three input modes.

## Current Repository Placement

The Markdown documents should be placed as follows:

```text
data/README.md
docs/methodology.md
docs/experiment_setup.md
docs/notes.md
```

The root folder currently contains the main project directories:

```text
assets/
data/
docs/
notebooks/
results/
src/
```

This placement keeps dataset description under `data/` and keeps longer technical explanations under `docs/`.

## Standard Sample Folder

Each sample folder should follow this structure:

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

The three generation scripts correspond to:

```text
text_description_en.py       → text-only generation
text_plus_image_en.py     → text + image generation
PDF_description_en.py       → full PDF generation
GT.py            → manually guided ground-truth / reference generation
```

All ten samples should keep this naming style so that batch processing scripts can locate files automatically.

## Important Implementation Note

The API key must not be hard-coded in the public repository. Before uploading to GitHub, replace direct API-key assignment with an environment-variable workflow.

Recommended pattern:

```python
import os
from google import genai
from dotenv import load_dotenv

load_dotenv()
client = genai.Client(api_key=os.getenv("GEMINI_API_KEY"))
```

Also add this to `.gitignore`:

```text
.env
__pycache__/
*.pyc
```

If any uploaded experimental script already contains an API key, remove it before committing.

## Sample 5 Tubular Reactor Notes

Sample 5 focuses on tubular electrochemical reactors, especially the Mixer Electrode Reactor and Swiss-roll Reactor.

### Mixer Electrode Reactor

The MER should be treated as a tubular reactor with the following major components:

```text
Part1: PTFE housing
Part2: twisted-tape working electrode
Part3: polymer spacer
Part4: Pt-coated mesh counter electrode
Part5: electrical contact wire
```

Important dimensions:

```text
PTFE tube inner diameter: 30 mm
PTFE tube length: 100 mm
Working electrode width: 20 mm
Working electrode depth: 1.6 mm
Pitch length: 40 mm
Spacer thickness: 2.75 mm
```

The generated CAD does not need to reproduce the true porous mesh in full detail. It is acceptable to use simplified geometry as long as the main architecture is correct.

### Swiss-roll Reactor

The SRR should be treated as a rolled-layer tubular reactor.

Suggested component order:

```text
Part1: nickel foam working electrode
Part2: PTFE spacer layer
Part3: Pt-coated mesh counter electrode
Part4: rolled spiral assembly
Part5: PTFE housing
Part6: electrical contact wire
```

Important dimensions:

```text
PTFE tube inner diameter: 20 mm
PTFE tube length: 100 mm
Nickel foam sheet: 100 × 96 mm
Spacer thickness: 0.8 mm
Number of windings: approximately 2.5
```

The key geometry is the spiral-wound structure. A simplified 2.5-turn spiral is acceptable for the first version.

## Why the Text + Image Version Is Better

For reactor CAD reconstruction, selected images directly show the spatial relationship between housing, electrodes, spacers, flow channels, layers, and membranes. Text gives dimensions and materials, while images give topology. This makes text + image input more reliable than text-only input.

PDF input contains the same useful information, but it also includes unrelated sections such as electrochemical performance, CFD simulation, reaction schemes, references, and general discussion. This may cause the model to mix experimental performance information with CAD reconstruction requirements.

## Suggested Output Naming

Use consistent names for raw OpenSCAD outputs:

```text
results/scad/sample1_text.scad
results/scad/sample1_text_image.scad
results/scad/sample1_pdf.scad
results/scad/sample1_gt.scad
```

Use consistent names for rendered previews:

```text
results/renders/sample1_text.png
results/renders/sample1_text_image.png
results/renders/sample1_pdf.png
results/renders/sample1_gt.png
```

Use consistent names for evaluation results:

```text
results/evaluation/sample_scores.csv
results/evaluation/metric_summary.md
```

## Manual Review Checklist

Before calculating metrics, check:

```text
[ ] Does the OpenSCAD code compile?
[ ] Are multiple reactors separated instead of mixed?
[ ] Are all main components modularized?
[ ] Are global parameters defined at the top?
[ ] Are dimensions visible as annotations?
[ ] Are component names visible as annotations?
[ ] Are key dimensions correctly represented?
[ ] Are selected visual features from the image reflected in the geometry?
[ ] Are generated results saved outside the raw data folder?
```

## Metric Notes

ACC-P should focus on physical parameters, not visual beauty.

ACC-G should focus on whether the generated architecture is structurally correct.

ACC-A should focus on whether the annotations are correct and placed near the corresponding part.

For GitHub, it is better to show both the raw generated outputs and the final evaluation table. This makes the project look more transparent and reproducible.

## Known Limitations

The current code is still experimental. The most important issues are:

- model output is sensitive to prompt wording;
- full PDF input can be noisy;
- generated OpenSCAD may not compile every time;
- manual ground truth is still required;
- porous electrodes and mesh structures are simplified;
- spiral or twisted geometries are approximations;
- API response stability can affect reproducibility;
- local Windows paths may need adjustment when running on another machine.

## Recommended Next Step

The next practical improvement is to add a structured intermediate JSON file before OpenSCAD generation.

```json
{
  "sample_id": "sample5",
  "reactors": [
    {
      "name": "Mixer Electrode Reactor",
      "components": ["PTFE housing", "twisted working electrode", "polymer spacer", "Pt-coated mesh counter electrode"],
      "dimensions": {
        "tube_inner_diameter_mm": 30,
        "tube_length_mm": 100,
        "electrode_width_mm": 20,
        "electrode_depth_mm": 1.6,
        "pitch_length_mm": 40
      }
    }
  ]
}
```

This would make the workflow more stable because the model first extracts structured reactor information and only then generates OpenSCAD code.
