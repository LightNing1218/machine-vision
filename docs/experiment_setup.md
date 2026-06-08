# Experiment Setup

## 1. Environment

This project uses a Python-based generation workflow and OpenSCAD as the rendering backend.

Recommended environment:

```text
Python >= 3.10
OpenSCAD
Gemini API access
pandas
numpy
matplotlib
python-dotenv
```

Optional packages:

```text
trimesh
open3d
pillow
opencv-python
```

These optional libraries can be used for geometry inspection, image preprocessing, render comparison, or future automatic evaluation.

## 2. Repository Layout

The repository is organized around ten sample folders. The `README.md` file is placed inside `data/`, while the other Markdown documents are placed inside `docs/`.

```text
machine vision/
├── assets/
├── data/
│   ├── README.md
│   ├── sample1/
│   │   ├── GT_Image_Storage/
│   │   ├── PDF_Storage/
│   │   ├── Image_Storage/
│   │   ├── GT.py
│   │   ├── PDF_description_en.py
│   │   ├── text_plus_image_en.py
│   │   └── text_description_en.py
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

Each `sampleX/` folder should follow the same internal structure as `sample1/`. This consistency is important for batch processing and metric evaluation.

## 3. Recommended Path Convention

Because the local folder names contain Chinese characters, the safest approach is to define all file paths with `pathlib.Path`.

```python
from pathlib import Path

sample_dir = Path("data") / "sample5"
image_dir = sample_dir / "Image_Storage"
pdf_dir = sample_dir / "PDF_Storage"
gt_image_dir = sample_dir / "GT_Image_Storage"
```

For GitHub readability, the current Chinese filenames can be kept. If future collaborators are expected to run the project on different systems, an English alias layer can be added later.

## 4. API Configuration

Create a `.env` file in the project root:

```bash
GEMINI_API_KEY=your_api_key_here
```

Add `.env` to `.gitignore`:

```text
.env
__pycache__/
*.pyc
```

Never commit an API key to GitHub. The Python scripts should load the key from the environment:

```python
import os
from google import genai
from dotenv import load_dotenv

load_dotenv()
client = genai.Client(api_key=os.getenv("GEMINI_API_KEY"))
```

## 5. Input File Preparation

### 5.1 Text-only mode

Use `text_description_en.py` for text-only generation. The prompt should include only the target reactor information, such as components, dimensions, materials, and assembly order.

Expected input source:

```text
data/sampleX/text_description_en.py
```

Expected output naming:

```text
results/scad/sampleX_text.scad
```

### 5.2 Text + image mode

Use `text_plus_image_en.py` for text + image generation. The image should be selected from:

```text
data/sampleX/Image_Storage/
```

The image should be the most informative reactor figure, not a general reaction mechanism. For Sample 5, the selected image should show both MER and SRR structures and their major annotations.

Expected output naming:

```text
results/scad/sampleX_text_image.scad
```

### 5.3 PDF mode

Use `PDF_description_en.py` for full-PDF generation. The PDF should be stored in:

```text
data/sampleX/PDF_Storage/
```

The PDF mode is useful for testing end-to-end extraction, but it may be less stable because the model has to identify the correct figure and avoid unrelated information.

Expected output naming:

```text
results/scad/sampleX_pdf.scad
```

### 5.4 Ground-truth mode

Use `GT.py` for manually guided reference generation. It should use the clearest reference images and the most explicit dimensions available.

Expected output naming:

```text
results/scad/sampleX_gt.scad
```

## 6. Recommended Script Design

### 6.1 Shared helper functions

Use shared helper functions to build Gemini input parts.

```python
from pathlib import Path
from google.genai import types

def image_part(path: str, mime_type: str = "image/png"):
    return types.Part.from_bytes(
        data=Path(path).read_bytes(),
        mime_type=mime_type,
    )

def pdf_part(path: str):
    return types.Part.from_bytes(
        data=Path(path).read_bytes(),
        mime_type="application/pdf",
    )
```

### 6.2 Text-only generation

```python
response = client.models.generate_content(
    model="gemini-3.1-pro-preview",
    contents=[prompt_text]
)

Path("results/scad/sample5_text.scad").write_text(response.text, encoding="utf-8")
```

### 6.3 Text + image generation

```python
response = client.models.generate_content(
    model="gemini-3.1-pro-preview",
    contents=[
        prompt_text,
        image_part("data/sample5/Image_Storage/sample5_1.png"),
    ]
)

Path("results/scad/sample5_text_image.scad").write_text(response.text, encoding="utf-8")
```

### 6.4 PDF generation

```python
response = client.models.generate_content(
    model="gemini-3.1-pro-preview",
    contents=[
        prompt_text,
        pdf_part("data/sample5/PDF_Storage/tubular reactors.pdf"),
    ]
)

Path("results/scad/sample5_pdf.scad").write_text(response.text, encoding="utf-8")
```

## 7. Prompt Checklist

Each prompt should include the following constraints:

```text
- Define all dimensions as global parameters.
- Use one module for each physical component.
- Use union() or difference() for final assembly.
- Add standardized comments before each module.
- Add visible component annotations near the model.
- Add visible dimension labels at the corresponding positions.
- If the paper contains multiple reactor designs, generate all designs separately.
- Keep code simple enough for static feature extraction.
```

For Sample 5, the prompt should explicitly require both MER and SRR generation.

## 8. Batch Processing Plan

The ten samples can be processed with a loop once each folder follows the same layout.

```python
from pathlib import Path

for sample_dir in sorted(Path("data").glob("sample*")):
    sample_name = sample_dir.name
    print(f"Processing {sample_name}")
    # run text-only, text+image, PDF, and GT generation here
```

The final evaluation table should contain one row per sample and per input mode.

```text
sample,mode,ACC-P,ACC-G,ACC-A,score
sample1,text,...
sample1,text_image,...
sample1,pdf,...
sample2,text,...
```

## 9. Output Management

Use `results/` for generated artifacts.

```text
results/
├── scad/
├── renders/
└── evaluation/
```

Recommended `.gitignore` choice:

```text
results/scad/
results/renders/
```

If the generated outputs are important for demonstration, keep only selected final examples in `assets/` and keep full experimental outputs out of the public repository.
