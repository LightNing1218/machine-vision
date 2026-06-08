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
img1 = Path("GT_Image_Storage/Plate A_1.png").read_bytes()
img2 = Path("GT_Image_Storage/Plate A_2.png").read_bytes()
img3 = Path("GT_Image_Storage/Plate A_3.png").read_bytes()
img4 = Path("GT_Image_Storage/Plate B_1.png").read_bytes()
img5 = Path("GT_Image_Storage/Plate B_2.png").read_bytes()
img6 = Path("GT_Image_Storage/Plate B_3.png").read_bytes()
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

6. PlateA: the serpentine channel has a hole at either end to enable fluid flow, with a diameter of 3.0 mm.

7. PlateB: this file contains the 3D-printable model of a square plate with a hollow hexagonal center. The hexagon has holes on opposing sides to enable fluid introduction and flow. This plate contains a small opening near the fluid inlet for a wire-based reference electrode, with a diameter of 0.5 mm.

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

10. PlateA: the serpentine channel is 18–20 mm long and 5–6 mm wide, with a bend radius of 6–6.5 mm. The outer perimeter of the serpentine channel consists of four chamfered squares with side lengths of 25–30 mm.

11. PlateB: the side lengths of the hexagon are symmetrically distributed as 23–25 mm and 13–15 mm.

12. The rubber gasket is 2.3–2.5 mm thick.

# Code Structure Requirements (Output Format - Key Section)
To facilitate subsequent automated metrics evaluation, the OpenSCAD code you generate must follow these rules:

Parametric definitions (Global Parameters): define all physical parameters at the very top of the code, such as wall_thickness, channel_diameter, and inner_volume.

Strict modularity (Strict Modularity): every independent physical component must be encapsulated in its own module, for example module mixer_unit(), module inlet_port(), or module reactor_core().

Decoupled assembly (Decoupled Assembly): use union() or difference() at the end of the code to combine these modules. It is strictly forbidden to put all code into one large block.

Standardized tagging (Standardized Tagging): at the beginning of each module, use comments to indicate which SOP or AM rule the module follows, for example: // Compliance: SOP-Section-2.2.
The corresponding name of each part must be annotated according to the assembly order described in item 9 of Flow Cell Assembly: for example, label the first layer as PlateA, the second layer as Gasket, etc. The reactor dimensions must also be annotated in order: length 75 mm, width 75 mm, and height 22.5–25 mm. The dimensional parameters of the bottom serpentine channel must also be annotated.

# Task Instructions (Task)
Based on the input above, model this reactor. Ideally, the model should include relevant annotations such as names, materials, and dimensions. Provide a complete model. I do not need a sectional/cutaway view; generate complete OpenSCAD code.
If the figure information related to this reactor in the paper is also considered, please generate OpenSCAD code based on both the text description and the image description above. The model must annotate the corresponding name of each part according to the assembly order described in item 9 of Flow Cell Assembly: for example, label the first layer as PlateA, the second layer as Gasket, etc. The reactor dimensions must also be annotated in order: length 75 mm, width 75 mm, and height 22.5–25 mm. The dimensional parameters of the bottom serpentine channel must also be annotated. I do not need a sectional/cutaway view; I need a complete model.
Please ensure that the code for each module is as concise as possible and avoids complex nested loops, so that my static code analyzer can extract features easily.
        ''',
        # --------------------------------------------------------------#
        # 2. Image section: use types.Part.from_bytes
         types.Part.from_bytes(data=img1, mime_type='image/png'),
         types.Part.from_bytes(data=img2, mime_type='image/png'),
         types.Part.from_bytes(data=img3, mime_type='image/png'),
         types.Part.from_bytes(data=img4, mime_type='image/png'),
         types.Part.from_bytes(data=img5, mime_type='image/png'),
         types.Part.from_bytes(data=img6, mime_type='image/png'),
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