from google import genai
from google.genai import types  # Required: import types
from pathlib import Path

client = genai.Client(api_key="YOUR_API_KEY")
# -------------------------------------------------------------------------#
# 1. Key step: read the local file content into variables instead of only writing the file name
# ----------------------Image Description--------------------#
# Four points need to be changed when importing images:
# 1. Image file name:"Image_Storage/reactor.png"
# 2. Input parameters:img1、img2、img3
# 3. Image format:png、jpg
# 4. The data field in types:types.Part.from_bytes(data=img1, mime_type='image/png'),
img1 = Path("Image_Storage/sample7_1.png").read_bytes()
img2 = Path("Image_Storage/sample7_2.png").read_bytes()

# ---------------------PDF Description---------------------#
# Three points need to be changed when importing PDFs:
# 1. PDF file name:"PDF_Storage/microcontrolled_reactor.pdf"
# 2. Input parameters:pdf1、pdf2、pdf3
# 3. The data field in types:types.Part.from_bytes(data=pdf1, mime_type='application/pdf'),
#pdf1 = Path("PDF_Storage/microcontrolled_reactor.pdf").read_bytes()
#pdf2 = Path("PDF_Storage/microcontrolled_reactor.pdf").read_bytes()
#pdf3 = Path("PDF_Storage/microcontrolled_reactor.pdf").read_bytes()

# 2. Send the request
response = client.models.generate_content(
    model="gemini-3-pro-preview",
    contents=[
        # --------------------------------------------------------------#
        # 1. Text section: modify the following prompt:
        '''
         You are now a senior computer-aided design (CAD) engineer specializing in automated modeling of laboratory-scale (lab-scale) chemical reactors.

# Reference Materials

Original description:
1. A plate with a serpentine-type flow field and inlet/outlet holes (Plate_A), and a plate with a hexagonal hole in the center and inlet/outlet connections shifted to the sides (Plate_B).

2. Two elements are deployed: rubber gaskets with carefully adjusted thickness and external clamps.

3. The gasket thickness must be equal to the thickness of the electrocatalytic material being held, in order to avoid any irregularities in the assembled reactor.

4. The proposed plates are made as thin as possible, thereby significantly reducing the distance between the cathode and the anode.

5. Recommended printing parameters for each plate (Plate_A–F): layer height: 0.1 mm; shell width: 0.8 mm.

6. The serpentine channel has a hole at either end to enable fluid flow, with a diameter of 3.0 mm.

7. This file contains the 3D-printable model of a square plate with a hollow hexagonal center. The hexagon has holes on opposing sides to enable fluid introduction and flow. This plate contains a small opening near the fluid inlet for a wire-based reference electrode, with a diameter of 0.5 mm.

8. All plates detailed above are modeled as 75 mm × 75 mm × 6 mm. For the hexagonal plates (Plate_B, Plate_D, and Plate_E), the inlet tubes increase the total length to 95 mm.

9. Flow Cell Assembly: 1. Print two copies of Plate_A and one copy of Plate_B.
                   2. Trace the outline of Plate_A on the rubber sheet for gaskets. Cut along the marked outline to create a gasket. Repeat this step two more times for a total of three gaskets.
                   3. Align one gasket with Plate_B and use a precision knife to cut the hexagonal center out of the gasket. Note: it is better to leave a small border inside the hexagonal center than to over-cut around the edges.
                   4. Measure the dimensions of the inner square of Plate_A and cut an identical square in the same location on two gaskets (Gasket 1 and Gasket 3).
                   5. Attach the anode to Gasket 1 using copper tape. Using another piece of copper tape, attach this tape to the inner square of copper tape on Gasket 1, preferably near the middle of the square edge, and create a long copper-tape tail extending outside the gasket. Fold the copper-tape tail onto itself so the adhesive sides stick together. This serves as a contact point for alligator clips in electrochemical reactions.
                   6. Repeat Step 5 using Gasket 3.
                   7. Attach a porous membrane over the hexagonal hole in Gasket 2 with copper tape.
                   8. Attach an O-ring to the hollow square outline on both copies of Plate_A (two O-rings in total).
                   9. Layer the printed plates and gaskets from bottom to top in the following order to create the flow cell:
                       a. Plate_A b. Gasket 1 c. Gasket 2 d. Plate_B e. Gasket 3 f. Plate_A

# Code Structure Requirements (Output Format - Key Section)
To facilitate subsequent automated metrics evaluation, the OpenSCAD code you generate must follow these rules:

Parametric definitions (Global Parameters): define all physical parameters at the very top of the code, such as wall_thickness, channel_diameter, and inner_volume.

Strict modularity (Strict Modularity): every independent physical component must be encapsulated in its own module, for example module mixer_unit(), module inlet_port(), or module reactor_core().

Decoupled assembly (Decoupled Assembly): use union() or difference() at the end of the code to combine these modules. It is strictly forbidden to put all code into one large block.

Standardized tagging (Standardized Tagging): at the beginning of each module, use comments to indicate which SOP or AM rule the module follows, for example: // Compliance: SOP-Section-2.2.

Component annotation (Annotation): every distinct component of each reactor designed in the paper must be annotated. For example, define the parts as Part1, Part2, Part3, etc. according to the assembly order. If the paper has explicit labels, follow the labels used in the paper. The corresponding name of each part must be annotated next to the generated 3D image, for example, label the first layer as Part1, the second layer as Part2, etc.
The dimensional values shown in the figures must also be annotated at the corresponding positions of the model according to the actual reactor dimensions. For example, if Figure 2 of the paper shows the reactor thickness as 12 mm, you must mark 12 mm at the specific corresponding position, just like the part labels. Do not simply write "thickness = 12 mm" beside the model; the value must be placed at the specific location.

# Task Instructions (Task)
Based on this paper, provide an OpenSCAD code file. You must carefully read the paper and pay close attention to the information in the figures cited by the paper, including dimensions, component shapes, and sizes, in order to construct the reactor used in the paper.
You must annotate the corresponding name of each part next to the generated 3D image according to the assembly order described in the Component Annotation section. For example, label the first layer as Part1, the second layer as Part2, etc.
You also need to annotate the dimensional values shown in the figures at the corresponding positions of the model according to the reactor’s actual dimensions. Carefully read the figure information in the paper, construct the reactor geometry, and annotate the corresponding dimensions. I do not need a sectional/cutaway view; I need a complete model.
The annotated content must be displayed visually next to the 3D model at the corresponding positions.
If the paper designs multiple reactors, all of them must be generated according to the above requirements. Do not generate only one. However, the generated code needs to be separated to make metrics evaluation easier.
Please ensure that the code for each module is as concise as possible and avoids complex nested loops, so that my static code analyzer can extract features easily.
        ''',
        # --------------------------------------------------------------#
        # 2. Image section: use types.Part.from_bytes
         types.Part.from_bytes(data=img1, mime_type='image/png'),
         types.Part.from_bytes(data=img2, mime_type='image/png'),
        # If the input image format is JPG, use the following format:
        # types.Part.from_bytes(data=img1, mime_type='image/jpeg'),

        # --------------------------------------------------------------#
        # 3. PDF section: also use types.Part.from_bytes
        #types.Part.from_bytes(data=pdf1, mime_type='application/pdf'),
        #types.Part.from_bytes(data=pdf2, mime_type='application/pdf'),
        #types.Part.from_bytes(data=pdf3, mime_type='application/pdf'),
    ]
)
print(response.text)