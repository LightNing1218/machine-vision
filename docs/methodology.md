# Methodology

## 1. Research Objective

The objective of this project is to convert reactor information from scientific literature into editable parametric 3D CAD models. The input information includes manually extracted text descriptions, selected reactor figures, ground-truth reference images, and complete PDF documents. The output is OpenSCAD code that reconstructs the reactor architecture in a modular, parameterized, and interpretable form.

The project focuses on laboratory-scale electrochemical reactors because they often contain complex multi-component structures, including stacked plates, flow channels, spiral elements, internal holes, membranes, spacers, electrodes, and housing components.

## 2. Overall Workflow

The workflow contains six stages.

```text
Scientific Literature
        ↓
Sample-Level Input Preparation
(text / text + image / PDF / GT reference)
        ↓
Multimodal LLM Prompting
        ↓
OpenSCAD Code Generation
        ↓
Rendering and Manual Inspection
        ↓
Metric Evaluation
(ACC-P / ACC-G / ACC-A)
```

The repository contains ten sample folders under `data/`. Each sample is processed with the same experimental logic so that the results are comparable across different reactor structures.

## 3. Sample-Level Data Preparation

Each sample folder contains three experimental input modes and one reference mode.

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

### 3.1 Text-only input

The script `text_description_en.py` uses manually extracted reactor descriptions. The text should include component names, materials, assembly order, dimensions, spatial relationships, and any explicitly mentioned holes, channels, electrodes, membranes, spacers, or housing components.

Text-only input is useful for testing whether a language model can reconstruct CAD logic from semantic information alone. Its main limitation is that many reactor geometries are described visually rather than verbally.

### 3.2 Text + image input

The script `text_plus_image_en.py` combines manually extracted text with one or more selected reactor figures from `Image_Storage/`. This is the preferred input mode because reactor geometry is often represented mainly in diagrams, exploded views, or dimensioned drawings.

The selected images should focus on reactor architecture rather than reaction mechanisms or performance plots. For example, the tubular reactor sample uses a figure showing the Mixer Electrode Reactor and Swiss-roll Reactor, including the twisted electrode, PTFE housing, spacer, nickel foam, and rolled assembly.

### 3.3 PDF input

The script `PDF_description_en.py` sends the complete paper from `PDF_Storage/` to the model. This mode tests whether the model can automatically locate the relevant reactor figure and description inside a complete document.

PDF input is useful for end-to-end extraction, but it is also noisy. A full paper may contain several reactor concepts, CFD figures, experimental plots, reaction mechanisms, references, and unrelated discussion. These extra signals can lead to feature mixing during CAD generation.

### 3.4 Ground-truth reference mode

The script `GT.py` is used as a manually guided reference generation path. It should contain the cleanest available reactor description, selected reference images from `GT_Image_Storage/`, and the most explicit dimensional and assembly constraints.

The GT output is not necessarily a perfect engineering CAD model. Its role is to provide a stable reference for evaluating generated OpenSCAD outputs from the three input modes.

## 4. Prompt Design

The prompt is designed to force the model to generate code that can be inspected and evaluated automatically.

### 4.1 Global parameter definition

All physical dimensions should be defined at the top of the OpenSCAD script.

```scad
tube_inner_diameter = 30;
tube_length = 100;
electrode_width = 20;
electrode_depth = 1.6;
pitch_length = 40;
spacer_thickness = 2.75;
```

This makes the generated model editable and allows later comparison with ground-truth parameters.

### 4.2 Strict modularity

Each independent physical component should be implemented as a separate OpenSCAD module.

```scad
// Compliance: SOP-Component-Modularity
module ptfe_housing() {
    // component geometry
}

// Compliance: SOP-Component-Modularity
module working_electrode() {
    // component geometry
}

// Compliance: SOP-Component-Modularity
module polymer_spacer() {
    // component geometry
}
```

This avoids one large unstructured code block and makes static feature extraction easier.

### 4.3 Decoupled assembly

The final reactor should be assembled at the end of the script using `union()`, `difference()`, or explicit module calls.

```scad
module reactor_assembly() {
    union() {
        ptfe_housing();
        working_electrode();
        polymer_spacer();
        counter_electrode();
    }
}

reactor_assembly();
```

If a paper contains multiple reactors, each reactor should be generated separately in the same OpenSCAD file, using separated modules and separated assembly calls.

### 4.4 Standardized annotations

Each model should include visible labels such as `Part1`, `Part2`, reactor names, and key dimensions. The labels should appear near the corresponding geometry in the rendered model.

This requirement is important because annotation accuracy is one of the evaluation dimensions.

## 5. Case Study Method: Sample 5 Tubular Reactor

Sample 5 is used to test whether the workflow can handle multiple reactor concepts in one paper.

### 5.1 Mixer Electrode Reactor

The Mixer Electrode Reactor is reconstructed as a tubular PTFE housing with a twisted-tape working electrode, polymer spacer, and cylindrical counter electrode.

Key parameters include:

```text
PTFE tube inner diameter: 30 mm
PTFE tube length: 100 mm
Working electrode width: 20 mm
Working electrode depth: 1.6 mm
Pitch length: 40 mm
Spacer thickness: 2.75 mm
```

The MER model should keep the PTFE housing, twisted working electrode, polymer spacer, and Pt-coated counter electrode as separate modules. The working electrode can be approximated as a twisted strip rather than a full high-fidelity porous structure.

### 5.2 Swiss-roll Reactor

The Swiss-roll Reactor is reconstructed as a spiral-wound assembly placed inside a PTFE tube.

Key parameters include:

```text
PTFE tube inner diameter: 20 mm
PTFE tube length: 100 mm
Nickel foam sheet size: 100 × 96 mm
Polymeric spacer thickness: 0.8 mm
Number of windings: approximately 2.5
```

The SRR model should include nickel foam, spacer layers, Pt-coated mesh, and PTFE housing as distinct modules. The spiral geometry can be simplified as a parametric rolled assembly.

## 6. Model Output

The expected output is OpenSCAD code, not a binary CAD file. This choice has three advantages:

1. the output is editable;
2. the geometry is transparent and inspectable;
3. code-level metrics can be computed against a ground-truth script or parameter list.

Generated files should be saved under `results/`, not mixed with the raw data folder.

```text
results/
├── scad/
├── renders/
└── evaluation/
```

## 7. Evaluation Method

Three evaluation indicators are used.

### 7.1 ACC-P: Parameter Accuracy

ACC-P measures whether generated parameters match the ground-truth reactor parameters. Examples include tube diameter, reactor length, electrode width, pitch length, spacer thickness, hole diameter, layer count, and number of windings.

### 7.2 ACC-G: Graphic Accuracy

ACC-G evaluates whether the generated geometry matches the expected reactor architecture. For the tubular reactor sample, this includes whether the MER is tubular, whether the SRR is spiral-wound, and whether separate electrodes, spacers, and housing parts are visible.

### 7.3 ACC-A: Annotation Accuracy

ACC-A evaluates whether part names and dimensions are correctly annotated in the generated model. This includes both component labels and dimension labels.

## 8. Why Text + Image Works Best

Text-only input is clean but loses geometric information. PDF input is complete but noisy. Text + image input is more stable because it provides a constrained textual description while preserving the visual structure of the target reactor.

For reactor CAD reconstruction, selected figures are often more useful than complete papers because they directly contain assembly logic, part layout, dimensional labels, and spatial relationships.
