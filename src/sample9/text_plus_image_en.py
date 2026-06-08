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
img1 = Path("Image_Storage/sample9_1.png").read_bytes()
img2 = Path("Image_Storage/sample9_2.png").read_bytes()

# ---------------------PDF Description---------------------#
# Three items need to be changed when importing PDFs:
# 1. PDF file name: "PDF_Storage/micro-controlled reactor.pdf"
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
# Code Structure Requirements (Output Format - Key Section)
To facilitate subsequent automated Metrics evaluation, the OpenSCAD code you generate must follow these rules:

Parametric Definitions (Global Parameters): Define all physical parameters at the very top of the code, such as wall_thickness, channel_diameter, and inner_volume.

Strict Modularity: Each independent physical component must be encapsulated in its own independent module, for example module mixer_unit(), module inlet_port(), or module reactor_core().

Decoupled Assembly: At the end of the code, use union() or difference() to combine these modules. It is strictly forbidden to write all code inside one large block.

Standardized Tagging: At the beginning of each module, add a comment indicating which SOP or AM rule the module follows, for example: // Compliance: SOP-Section-2.2.

Annotation: Each different component of every reactor designed in the literature must be labeled. For example, define the parts according to the assembly order as Part1, Part2, Part3, etc. If the literature provides explicit labels, follow the labels used in the literature. Display the corresponding name of each part next to the generated 3D model, such as labeling the first layer as Part1 and the second layer as Part2.
The actual dimensions of the reactor shown in the literature figures must also be marked at the corresponding positions in the model. For example, if Figure 2 in the literature shows that the reactor thickness is 12 mm, the model must label 12 mm at the specific corresponding position, just like the Part1 label. Do not merely write "thickness is 12 mm" beside the model; the value must be shown at the concrete location.

# Task Instructions
Based on this paper, provide a complete OpenSCAD code. Carefully read the paper and pay close attention to the information in the referenced figures, including dimensions, component shapes, and part sizes, to construct the reactor used in the paper.
The generated 3D model must label each part according to the assembly order described under Annotation, such as labeling the first layer as Part1 and the second layer as Part2.
The actual dimensions shown in the figures must also be labeled at the corresponding positions in the model. Carefully read the figure information and construct the reactor geometry accordingly. I do not need a dissected/cutaway view; I need a complete model.
The annotation content must be displayed visually and directly next to the corresponding locations in the 3D model.
If the paper contains many reactor designs, all of them must be generated according to the requirements above; do not generate only one. However, the generated code should be separated for convenient Metrics evaluation.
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