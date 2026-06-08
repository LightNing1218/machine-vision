from google import genai
from google.genai import types  # The types module must be imported
from pathlib import Path

client = genai.Client(api_key="YOUR_API_KEY")
# -------------------------------------------------------------------------#
# 1. Key point: read the contents of the local file into a variable instead of only writing the file name.
# ----------------------Image description--------------------#
# Four items need to be changed when importing images:
# 1. Image name: "Image Storage/reactor.png"
# 2. Imported parameters: img1, img2, img3
# 3. Image format: png, jpg
# 4. data in types: types.Part.from_bytes(data=img1, mime_type='image/png'),
img1 = Path("Image_Storage/sample1_1.png").read_bytes()
img2 = Path("Image_Storage/sample1_2.png").read_bytes()

# ---------------------PDF description---------------------#
# Three items need to be changed when importing PDFs:
# 1. PDF name: "PDF Storage/micro-controlled reactor.pdf"
# 2. Imported parameters: pdf1, pdf2, pdf3
# 3. data in types: types.Part.from_bytes(data=pdf1, mime_type='application/pdf'),
#pdf1 = Path("PDF_Storage/micro-controlled reactor.pdf").read_bytes()
#pdf2 = Path("PDF_Storage/micro-controlled reactor.pdf").read_bytes()
#pdf3 = Path("PDF_Storage/micro-controlled reactor.pdf").read_bytes()

# 2. Send the request
response = client.models.generate_content(
    model="gemini-3.1-pro-preview",
    contents=[
        # --------------------------------------------------------------#
        # 1. Text section: modify the following prompt:
        '''
         You are now a senior computer-aided design (CAD) engineer specializing in automated modeling of laboratory-scale chemical reactors.

# Reference Materials

Original description:
1. The electrochemical measurements were carried out... in an H-type electrolytic cell with a frit separation.
2. "1 M KOH solution + 0.1 M KNO3 (80 mL) was added to the cathode and anode compartment."
3. "The electrode design was composed of a 10 × 10 mm square connected to a 20 × 2 mm rectangle which acts as an electrical connector."
4. "3D printing of the Cu-based electrodes was done by FFF using Cu/PLA filament... with a brass nozzle with a diameter of 0.6 mm (Tnozzle = 230 Celsius, Tbed = 60 Celsius)."
5. "The electrode design... considering 100% infill and 0.1 mm layer height."
6. "On average, the total area exposed in each experiment using the sintered electrodes was 1.51 ± 0.09 cm^2."
                  
# Code Structure Requirements (Output Format - Key Section)
To facilitate subsequent automated metrics detection, the OpenSCAD code you generate must follow the rules below:

Parameterized Definitions (Global Parameters): Define all physical parameters at the very top of the code, such as wall_thickness, channel_diameter, and inner_volume.

Strict Modularity: Each independent physical component must be encapsulated in a separate module, such as module mixer_unit(), module inlet_port(), and module reactor_core().

Decoupled Assembly: At the end of the code, combine these modules using union() or difference(). It is strictly forbidden to write all the code in one large block.

Standardized Tagging: At the beginning of each module, add a comment, for example: // Compliance: SOP-Section-2.2.
Component Annotation: Each different component of the reactor designed in each literature source must be annotated. For example, define the components as Part 1, Part 2, Part 3, etc. according to the assembly order. If the literature itself has explicit labels, use the labels from the literature. The generated 3D image must include annotations next to the model for the name corresponding to each part, such as labeling the first layer as Part 1 and the second layer as Part 2.
The dimensional values shown in the literature figures must also be annotated at the corresponding positions in the model according to the reactor’s actual dimensions. For example, if Figure 2 in the literature shows that the reactor thickness is 12 mm, you must mark 12 mm at the corresponding position in the same way as the Part 1 annotation. You must not simply write on the side that the thickness is 12 mm; the value needs to be marked at the specific position.

# Task Instructions
Based on this literature, provide an OpenSCAD code file. You must carefully read the literature and pay close attention to the information in the referenced figures, including dimensional information and the shapes and sizes of components, in order to construct the reactor used in the literature.
The generated 3D image must include annotations next to the model for the name corresponding to each part according to the assembly order described in the Component Annotation section, such as labeling the first layer as Part 1 and the second layer as Part 2.
The dimensional values shown in the figures must also be annotated at their corresponding positions in the model according to the reactor’s actual dimensions. Carefully read the figure information in the literature, construct the reactor shape, and annotate the corresponding dimensions. I do not need a sectional/exploded view; I need a complete model.
The annotated content must be visually displayed next to the 3D model at the corresponding positions.
If the literature designs many reactors, you must generate all of them according to the requirements above and must not generate only one. However, the generated code needs to be separated and placed in the same runnable code window so that it is convenient for my metrics detection.
Please ensure that the code for each module is as concise as possible and avoid complex nested loops, so that my static code analyzer can extract features.
        ''',
        # --------------------------------------------------------------#
        # 2. Image section: use types.Part.from_bytes
        types.Part.from_bytes(data=img1, mime_type='image/png'),
        types.Part.from_bytes(data=img2, mime_type='image/png'),
        # If the input image format is jpg, run it as follows:
        # types.Part.from_bytes(data=img1, mime_type='image/jpeg'),

        # --------------------------------------------------------------#
        # 3. PDF section: also use types.Part.from_bytes
        #types.Part.from_bytes(data=pdf1, mime_type='application/pdf'),
        #types.Part.from_bytes(data=pdf2, mime_type='application/pdf'),
        #types.Part.from_bytes(data=pdf3, mime_type='application/pdf'),
    ]
)
print(response.text)
