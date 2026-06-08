from google import genai
from google.genai import types  # types must be imported
from pathlib import Path

client = genai.Client(api_key="YOUR_API_KEY")
#-------------------------------------------------------------------------#
# 1. Key step: read the local file content into variables instead of only writing the file name
#---------------------- Image description --------------------#
# Three items need to be changed when importing images:
# 1. Image file name:"Image_Storage/reactor.png"
# 2. Input parameters: img1, img2, img3
# 3. Image format: png, jpg
#img1 = Path("Image_Storage/reactor.png").read_bytes()
#img2 = Path("Image_Storage/reactor2.png").read_bytes()
#img3 = Path("Image_Storage/reactor3.png").read_bytes()

#--------------------- PDF description ---------------------#
# Three items need to be changed when importing PDFs:
# 1. PDF file name:"PDF_Storage/microcontrolled_reactor.pdf"
# 2. Input parameters: pdf1, pdf2, pdf3
# 3. data in types: types.Part.from_bytes(data=pdf1, mime_type='application/pdf'),
pdf1 = Path("PDF_Storage/tubular reactors.pdf").read_bytes()
#pdf2 = Path("PDF_Storage/microcontrolled_reactor.pdf").read_bytes()
#pdf3 = Path("PDF_Storage/microcontrolled_reactor.pdf").read_bytes()

# 2. Send the request
response = client.models.generate_content(
    model="gemini-3.1-pro-preview",
    contents=[
        #--------------------------------------------------------------#
        # 1. Text section: modify the following prompt:
        '''
You are now a senior computer-aided design (CAD) engineer specializing in automated modeling of laboratory-scale chemical reactors.

# Reference Materials

# Code Structure Requirements (Output Format - Key Section)
To facilitate subsequent automated Metrics evaluation, the OpenSCAD code you generate must follow these rules:

Parameterized Definitions (Global Parameters): Define all physical parameters at the very top of the code, such as wall_thickness, channel_diameter, and inner_volume.

Strict Modularity: Each independent physical component must be encapsulated in its own module, for example module mixer_unit(), module inlet_port(), and module reactor_core().

Decoupled Assembly: At the end of the code, use union() or difference() to combine these modules. It is strictly forbidden to write all code in one large block.

Standardized Tagging: Add standardized comments at the beginning of each module, for example: // Compliance: SOP-Section-2.2.

Component Annotation: Each different component of the reactor described in each paper must be annotated. For example, define the components as Part1, Part2, Part3, etc. according to the assembly order. If the paper uses explicit labels, follow the labels in the paper. In the generated 3D image, label each corresponding component beside the model, for example: first layer: Part1, second layer: Part2, and so on.
The actual dimensional values shown in the literature figures must also be annotated at their corresponding positions in the model. For example, if Figure 2 in the paper shows that the reactor thickness is 12 mm, you must mark "12 mm" at the corresponding location, just as you annotate Part1; do not simply write "the thickness is 12 mm" beside the model.

# Task Instructions
Based on this literature, provide an OpenSCAD code. Carefully read the literature and pay close attention to the information in the referenced figures, including dimensions and the shape and size of components, then construct the reactor used in the literature.
The generated 3D model must include annotations next to the model for each component according to the assembly order described in the Annotation requirement, for example: label the first layer as Part1, the second layer as Part2, and so on.
The model must also annotate the dimensional values shown in the figures at their corresponding positions according to the actual reactor dimensions. Carefully read the figure information from the literature, construct the reactor geometry, and mark the corresponding dimensions. I do not need a cutaway view; I need a complete model.
The annotation content must be displayed clearly and intuitively next to the corresponding positions of the 3D model.
If the literature describes multiple reactor designs, generate all of them according to the above requirements, not just one. However, the generated code should be separated and placed in the same executable code window to facilitate Metrics evaluation.
Please ensure that the code for each module is as concise as possible and avoids complex nested loops, so that my static code analyzer can extract features more easily.
        ''',
        #--------------------------------------------------------------#
        # 2. Image section: use types.Part.from_bytes
        #types.Part.from_bytes(data=img1, mime_type='image/png'),
        #types.Part.from_bytes(data=img2, mime_type='image/png'),
        #types.Part.from_bytes(data=img3, mime_type='image/png'),
        # If the input image format is JPG, run it as follows:
        # types.Part.from_bytes(data=img1, mime_type='image/jpeg'),

        #--------------------------------------------------------------#
        # 3. PDF section: also use types.Part.from_bytes
        types.Part.from_bytes(data=pdf1, mime_type='application/pdf'),
        #types.Part.from_bytes(data=pdf2, mime_type='application/pdf'),
        #types.Part.from_bytes(data=pdf3, mime_type='application/pdf'),
    ]
)
print(response.text)