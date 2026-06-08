from google import genai
from google.genai import types  # Must import types
from pathlib import Path

client = genai.Client(api_key="YOUR_API_KEY")
# -------------------------------------------------------------------------#
# 1. Key step: read the local file content into variables instead of only writing the file name
# ----------------------Image Description--------------------#
# Four items need to be changed when importing images:
# 1. Image file name: "Image_Storage/reactor.png"
# 2. Import parameters: img1, img2, img3
# 3. Image format: png or jpg
# 4. data in types: types.Part.from_bytes(data=img1, mime_type='image/png'),
img1 = Path("GT_Image_Storage/sample9_1.png").read_bytes()
img2 = Path("GT_Image_Storage/sample9_2.png").read_bytes()
# ---------------------PDF Description---------------------#
# Three items need to be changed when importing PDFs:
# 1. PDF file name: "PDF_Storage/new reactor.pdf"
# 2. Import parameters: pdf1, pdf2, pdf3
# 3. data in types: types.Part.from_bytes(data=pdf1, mime_type='application/pdf'),
#pdf1 = Path("PDF_Storage/micro_controlled_reactor.pdf").read_bytes()
#pdf2 = Path("PDF_Storage/micro_controlled_reactor.pdf").read_bytes()
#pdf3 = Path("PDF_Storage/micro_controlled_reactor.pdf").read_bytes()

# 2. Send the request
response = client.models.generate_content(
    model="gemini-3.1-pro-preview",
    contents=[
        # --------------------------------------------------------------#
        # 1. Text section: modify the following prompt:
        '''
         You are now a senior computer-aided design (CAD) engineer specializing in automated modeling of lab-scale chemical reactors.

# Reference Material

Original description:

1. Prototype 1 (Figure 1A) is a conventional flow cell built in a mechanical workshop with a primary electrolyte flow pattern parallel to the electrodes.

2. This design is adapted in this work to host a GDE as a cathode while keeping the same electrolyte flow pattern. For a fair comparison, both cells are divided by the same type of PEM, and both prototypes are equipped with the same GDE (size: 20 cm2, circular shape, and thickness: 1.0 mm) and plate anodes (size: 20 cm2, circular shape, and thickness: 1.0 mm).

3. In the case of (A), four rectangular pieces are assembled with the membrane, and a circular cover for the electrodes, cathode, and anode appears in the middle of the reactor. This circular cover is where the current collector is located. The flow is linear from the bottom area to the upper zone, where the liquid exit occurs by overflow. For this electrochemical reactor, the distance between the electrodes is 24 mm, with a total volume of 300 mL in a rhomboid form, whose major diagonal is in the Z direction.

4. Flow Cell Assembly:
   1. Part1: It has eight screw holes on both sides, a circular opening in the center (50 mm in diameter) for connecting the cathode, and two small circular openings on either side of the center (10-15 mm in diameter) for liquid inlet and outlet; the thickness is 18-20 mm.
   2. Part2: It consists of eight screw holes on either side and a large octagonal section in the middle; the thickness is 10-12 mm.
   3. Membrane: A membrane with the same octagonal dimensions as Part 2.
   4. Part3: It has the same structure as Part 2.
   5. Part4: It has the same structure as Part 1.
   6. Layer the printed parts and membrane from bottom to top in the following order to create the flow cell:
      a. Part1 b. Part2 c. Membrane d. Part3 e. Part4

5. The total thickness of the model is 56 mm; the combined thickness of the three layers—Part 2, the Membrane, and Part 3—is 24 mm.

6. The overall length of the model is approximately 257.6-260 mm; the length of the octagons in Parts 2 and 4, from top to bottom, is 217.6 mm.

7. The eight screw holes in Parts 1, 2, 3, and 4 are arranged only on the two sides, not on all four sides, and the holes must not be drilled inside the octagon.

# Code Structure Requirements (Output Format - Key Section)
To facilitate subsequent automated Metrics evaluation, the OpenSCAD code you generate must follow these rules:

Parametric Definitions (Global Parameters): Define all physical parameters at the very top of the code, such as wall_thickness, channel_diameter, and inner_volume.

Strict Modularity: Each independent physical component must be encapsulated in its own independent module, for example module mixer_unit(), module inlet_port(), or module reactor_core().

Decoupled Assembly: At the end of the code, use union() or difference() to combine these modules. It is strictly forbidden to write all code inside one large block.

Standardized Tagging: At the beginning of each module, add a comment indicating which SOP or AM rule the module follows, for example: // Compliance: SOP-Section-2.2.
According to the assembly order described in Point 6 of the Flow Cell Assembly, label each corresponding part: for example, label the first layer as Part1, the second layer as Part2, etc. Also label the values 50, 56, 24, and 217.6 shown in the figures at their corresponding positions according to the actual reactor dimensions.

# Task Instructions
Please model the reactor based on the input above.
In combination with the figure information related to this reactor in the literature, generate OpenSCAD code based on the text description and image description above.
The generated 3D model must label each part according to the assembly order described in Point 6 of the Flow Cell Assembly, such as labeling the first layer as Part1 and the second layer as Part2. It must also label the values 50, 56, 24, and 217.6 shown in the figures at the corresponding positions according to the actual reactor dimensions. I do not need a dissected/cutaway view; I need a complete model.
The annotation content must be visually and directly displayed next to the corresponding positions in the 3D model.
Please keep the code for each module as concise as possible and avoid complex nested loops so that my static code analyzer can extract features easily.
        
        ''',
        # --------------------------------------------------------------#
        # 2. Image section: use types.Part.from_bytes
         types.Part.from_bytes(data=img1, mime_type='image/png'),
         types.Part.from_bytes(data=img2, mime_type='image/png'),
        # If the input image format is jpg, use the following method:
        # types.Part.from_bytes(data=img1, mime_type='image/jpeg'),

        # --------------------------------------------------------------#
        # 3. PDF section: also use types.Part.from_bytes
        #types.Part.from_bytes(data=pdf1, mime_type='application/pdf'),
        #types.Part.from_bytes(data=pdf2, mime_type='application/pdf'),
        #types.Part.from_bytes(data=pdf3, mime_type='application/pdf'),
    ]
)
print(response.text)