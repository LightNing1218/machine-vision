from google import genai
from google.genai import types  # Required: import types
from pathlib import Path

client = genai.Client(api_key="YOUR_API_KEY")
#-------------------------------------------------------------------------#
# 1. Key step: read the local file content into variables instead of only writing the file name
#----------------------Image Description--------------------#
# Three points need to be changed when importing images:
# 1. Image file name:"Image_Storage/reactor.png"
# 2. Input parameters:img1,img2,img3
# 3. Image format:png,jpg
#img1 = Path("Image_Storage/reactor.png").read_bytes()
#img2 = Path("Image_Storage/reactor2.png").read_bytes()
#img3 = Path("Image_Storage/reactor3.png").read_bytes()

#---------------------PDF Description---------------------#
# Three points need to be changed when importing PDFs:
# 1. PDF file name:"PDF_Storage/microcontrolled_reactor.pdf"
# 2. Input parameters:pdf1,pdf2,pdf3
# 3. The data field in types:types.Part.from_bytes(data=pdf1, mime_type='application/pdf'),
pdf1 = Path("PDF_Storage/microfluidic reactors.pdf").read_bytes()
#pdf2 = Path("PDF_Storage/microcontrolled_reactor.pdf").read_bytes()
#pdf3 = Path("PDF_Storage/microcontrolled_reactor.pdf").read_bytes()

# 2. Send the request
response = client.models.generate_content(
    model="gemini-3.1-pro-preview",
    contents=[
        #--------------------------------------------------------------#
        # 1. Text section: modify the following prompt:
        '''
         You are now a senior computer-aided design (CAD) engineer specializing in automated modeling of laboratory-scale (lab-scale) chemical reactors.
         # Reference Materials
# Code Structure Requirements (Output Format - Key Section)
To facilitate subsequent automated metrics evaluation, the OpenSCAD code you generate must follow these rules:

Parametric definitions (Global Parameters): define all physical parameters at the very top of the code, such as wall_thickness, channel_diameter, and inner_volume.

Strict modularity (Strict Modularity): every independent physical component must be encapsulated in its own module, for example module mixer_unit(), module inlet_port(), or module reactor_core().

Decoupled assembly (Decoupled Assembly): use union() or difference() at the end of the code to combine these modules. It is strictly forbidden to put all code into one large block.

Standardized tagging (Standardized Tagging): at the beginning of each module, include a standardized comment, for example: // Compliance: SOP-Section-2.2.

Component annotation (Annotation): every different component of the reactor designed in each paper must be annotated. For example, define the components according to the assembly order as Part1, Part2, Part3, etc. If the paper already provides explicit labels, follow the labels used in the paper. Next to the generated 3D image, annotate the corresponding name of each component, for example: label the first layer as Part1 and the second layer as Part2, etc.;
You also need to annotate the dimensional values shown in the figures from the literature at the corresponding positions of the model according to the reactor’s actual dimensions. For example, if Figure 2 in the paper shows that the reactor thickness is 12 mm, you need to mark 12 mm at the corresponding position, just as you annotate Part1; do not simply write “thickness = 12 mm” beside the model. The value 12 mm must be displayed at the specific location.

# Task Instructions (Task)
Based on this paper, provide an OpenSCAD code file. You must carefully read the paper and pay close attention to the information in the figures cited by the paper, including dimensions, component shapes, and sizes, in order to construct the reactor used in the paper.
You must annotate the corresponding name of each part next to the generated 3D image according to the assembly order described in the Component Annotation section. For example, label the first layer as Part1, the second layer as Part2, etc.
You also need to annotate the dimensional values shown in the figures at the corresponding positions of the model according to the reactor’s actual dimensions. Carefully read the figure information in the paper, construct the reactor geometry, and annotate the corresponding dimensions. I do not need a sectional/cutaway view; I need a complete model.
The annotated content must be displayed visually next to the 3D model at the corresponding positions.
If the paper designs multiple reactors, all of them must be generated according to the above requirements. Do not generate only one. However, the generated code needs to be separated to make metrics evaluation easier.
Please ensure that the code for each module is as concise as possible and avoids complex nested loops, so that my static code analyzer can extract features easily.
        ''',
        #--------------------------------------------------------------#
        # 2. Image section: use types.Part.from_bytes
        #types.Part.from_bytes(data=img1, mime_type='image/png'),
        #types.Part.from_bytes(data=img2, mime_type='image/png'),
        #types.Part.from_bytes(data=img3, mime_type='image/png'),
        # If the input image format is JPG, use the following format:
        # types.Part.from_bytes(data=img1, mime_type='image/jpeg'),

        #--------------------------------------------------------------#
        # 3. PDF section: also use types.Part.from_bytes
        types.Part.from_bytes(data=pdf1, mime_type='application/pdf'),
        #types.Part.from_bytes(data=pdf2, mime_type='application/pdf'),
        #types.Part.from_bytes(data=pdf3, mime_type='application/pdf'),
    ]
)
print(response.text)