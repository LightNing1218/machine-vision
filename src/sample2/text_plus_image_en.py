from google import genai
from google.genai import types  # Required: import types
from pathlib import Path

client = genai.Client(api_key="YOUR_API_KEY")
# -------------------------------------------------------------------------#
# 1. Key step: read the local file content into variables instead of only writing the file names
# ----------------------Image Description--------------------#
# Four items need to be changed when importing images:
# 1. Image file name: "image_storage/reactor.png"
# 2. Input parameters: img1, img2, img3
# 3. Image format: png or jpg
# 4. data in types: types.Part.from_bytes(data=img1, mime_type='image/png'),
img1 = Path("Image_Storage/sample2_1.png").read_bytes()
img2 = Path("Image_Storage/sample2_2.png").read_bytes()
img3 = Path("Image_Storage/sample2_3.png").read_bytes()

# ---------------------PDF Description---------------------#
# Three items need to be changed when importing PDFs:
# 1. PDF file name: "PDF_storage/microcontrolled reactor.pdf"
# 2. Input parameters: pdf1, pdf2, pdf3
# 3. data in types: types.Part.from_bytes(data=pdf1, mime_type='application/pdf'),
#pdf1 = Path("PDF_storage/microcontrolled reactor.pdf").read_bytes()
#pdf2 = Path("PDF_storage/microcontrolled reactor.pdf").read_bytes()
#pdf3 = Path("PDF_storage/microcontrolled reactor.pdf").read_bytes()

# 2. Send the request
response = client.models.generate_content(
    model="gemini-3.1-pro-preview",
    contents=[
        # --------------------------------------------------------------#
        # 1. Text section: modify the following prompt:
        '''
         You are now a senior computer-aided design (CAD) engineer specializing in the automated modeling of laboratory-scale (lab-scale) chemical reactors.

# Reference Materials

Original description:
1."Micromonolithic cells have a three-layer structure"
2."The electrochemical micromonolithic membrane reactor was assembled by packing silicon carbide (46 grit)-diluted MNS catalyst around the active YSZ8-LSM electrode area (2 cm in length in the middle) of the micromonolithic cell."
3."The cell diameter is approximately 2.6 mm, and the channel diameter is less than 1 mm, approximately 0.85 mm."
4."The active area is 1.63 cm^2 for the 2 cm long samples."
5."...a custom-designed six-bore tube-in-orifice spinneret."
6."...3-mm radial depth of the SiC-diluted catalyst bed."
7."Negtrode (cathode): CO2 + e^- = CO + O^{2-}
8."Positrode (anode): CH4 + O^{2-} = e^- + C_{2+} + CO + CO2 + H2O + H2"
9."The central active section of the electrochemical cell consists of three layers, as shown in Fig. 2C, in which the middle layer is a dense YSZ8 electrolyte membrane..."
                  
# Code Structure Requirements (Output Format - Key Section)
To facilitate subsequent automated metrics evaluation, the OpenSCAD code you generate must follow the rules below:

Parameterized Definitions (Global Parameters): Define all physical parameters at the very top of the code, such as wall_thickness, channel_diameter, and inner_volume.

Strict Modularity: Each independent physical component must be encapsulated in a separate module, such as module mixer_unit(), module inlet_port(), or module reactor_core().

Decoupled Assembly: At the end of the code, use union() or difference() to combine these modules. Do not place all code inside one large monolithic block.

Standardized Tagging: At the beginning of each module, add a comment such as: // Compliance: SOP-Section-2.2.
Component Annotation: You must label every different component of the reactor designed in each paper. For example, define the components according to the assembly order as Part1, Part2, Part3, etc. If the paper already provides explicit labels, follow the labels used in the paper. In the generated 3D image, annotate the corresponding name of each component beside the model, such as labeling the first layer as Part1 and the second layer as Part2.
You must also annotate the dimensional values shown in the figures at the corresponding positions of the model according to the actual dimensions of the reactor. For example, if Figure 2 in the paper shows that the reactor thickness is 12 mm, you must mark 12 mm at the corresponding position in the same manner as the Part1 annotation. Do not simply write "the thickness is 12 mm" on the side; the value must be placed at the specific corresponding position.

# Task Instructions (Task)
Based on this paper, provide an OpenSCAD code file. You must carefully read the paper and pay close attention to the information in the figures cited in the paper, including dimensions, component shapes, component sizes, and related details, so as to construct the reactor used in the paper.
You must label the corresponding name of each part beside the generated 3D image according to the assembly order described in the Component Annotation section, such as labeling the first layer as Part1 and the second layer as Part2.
You must also annotate the dimensional values shown in the figures at the corresponding positions of the model according to the actual dimensions of the reactor. Carefully read the figure information in the paper, construct the reactor geometry, and label the corresponding dimensions. I do not need a cutaway view; I need a complete model.
The annotation content must be displayed visually beside the 3D model at the corresponding positions.
If the paper designs multiple reactors, you must generate all of them according to the above requirements. Do not generate only one. However, the generated code must be separated and placed within the same runnable code window to facilitate my metrics evaluation.
Please ensure that the code of each module is as concise as possible and avoid complex nested loops so that my static code analyzer can extract features.
        ''',
        # --------------------------------------------------------------#
        # 2. Image section: use types.Part.from_bytes
        types.Part.from_bytes(data=img1, mime_type='image/png'),
        types.Part.from_bytes(data=img2, mime_type='image/png'),
        types.Part.from_bytes(data=img3, mime_type='image/png'),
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