from google import genai
from google.genai import types  # must import types
from pathlib import Path

client = genai.Client(api_key="YOUR_API_KEY")
# -------------------------------------------------------------------------#
# 1. Key step: read the local file content into a variable instead of only writing the file name
# ----------------------Image description--------------------#
# Four items must be changed when importing images:
# 1. Image name: "image_storage/reactor.png"
# 2. Input parameters: img1, img2, img3
# 3. Image format: png, jpg
# 4. data in types: types.Part.from_bytes(data=img1, mime_type='image/png'),
img1 = Path("Image_Storage/sample3_1.png").read_bytes()
img2 = Path("Image_Storage/sample3_2.png").read_bytes()
img3 = Path("Image_Storage/sample3_3.png").read_bytes()
img4 = Path("Image_Storage/sample3_4.png").read_bytes()
img5 = Path("Image_Storage/sample3_5.png").read_bytes()
img6 = Path("Image_Storage/sample3_6.png").read_bytes()
img7 = Path("Image_Storage/sample3_7.png").read_bytes()

# ---------------------PDF description---------------------#
# Three items must be changed when importing PDFs:
# 1. PDF name: "PDF_storage/microcontrolled_reactor.pdf"
# 2. Input parameters: pdf1, pdf2, pdf3
# 3. data in types: types.Part.from_bytes(data=pdf1, mime_type='application/pdf'),
#pdf1 = Path("PDF_storage/microcontrolled_reactor.pdf").read_bytes()
#pdf2 = Path("PDF_storage/microcontrolled_reactor.pdf").read_bytes()
#pdf3 = Path("PDF_storage/microcontrolled_reactor.pdf").read_bytes()

# 2. Send the request
response = client.models.generate_content(
    model="gemini-3.1-pro-preview",
    contents=[
        # --------------------------------------------------------------#
        # 1. Text part: modify the following prompt:
        '''
         You are now a senior computer-aided design (CAD) engineer specializing in automated modeling of lab-scale chemical reactors.

# Reference Materials

Original description:
1."The diaphragm pulsator consisted of three chambers, as illustrated in Fig. 1 (b): 1) electrolyte chamber, 2) working fluid chamber, and 3) working fluid containment chamber."
2."as the crank pulls the rod_6mm upward, electrolyte diaphragm generates a backward pulse flow... conversely, when the crank pushes the rod_6mm downward, electrolyte_diaphragm creates a forward pulse flow."
3."The maximum volume displacement achieved was 11.9 ml., which was reduced to 2.0 ml. when the electrochemical cell was connected."
4."The radius of the crank can be adjusted between 0 mm and 20 mm, allowing for precise control over the output amplitude."
5."...straight tube connectors (em-technik 1C100MG4018PP), which are designed for tubing sizes DN04/06."
6."Motor Coupler, Adjustable Crank, rod guide, yoke, working_fluid_chamber, and top_chamber were 3D-printed using PLA-CF filament with a BambuLab Carbon X1E FDM printer..."
7."...a 1 mm thick FKM diaphragm is placed between the electrolyte_chamber and the working fluid_chamber, while a 3 mm thick EPDM diaphragm is placed between the working_fluid_chamber and the top chamber." "...eight 6 mm diameter holes were punched using a hole puncher."
8."...O-rings were fabricated by cutting an EPDM sheet into rings with an outer diameter of 8 mm and an inner diameter of 4 mm."
9."The electrochemical cell consists of a graphite rectangular channel with each cell compartment measuring 4.00 cm in width, 5.00 cm in length, and 3.58 mm in depth..."
10."...resulting in a projected electrode surface area of 20 cm^2."
11."Two 4 cm x 5 cm polypropylene mesh pieces, each with a porosity of 0.72, were used as turbulence promoters..."
                  
# Code Structure Requirements (Output Format - Key Section)
To facilitate subsequent automated metrics checking, the OpenSCAD code you generate must follow these rules:

Parameterized definitions (Global Parameters): define all physical parameters at the very top of the code, such as wall_thickness, channel_diameter, and inner_volume.

Strict modularity: every independent physical component must be encapsulated in an independent module, such as module mixer_unit(), module inlet_port(), or module reactor_core().

Decoupled assembly: combine these modules at the end of the code using union() or difference(). It is strictly forbidden to write all code inside one large block.

Standardized tagging: at the beginning of each module, add a standardized comment, for example: // Compliance: SOP-Section-2.2.
Component annotation: each distinct component of every reactor designed in the literature must be annotated. For example, define them as Part1, Part2, Part3, etc. according to the assembly sequence. If the literature provides explicit labels, follow the labels in the literature. Display the corresponding name of each component beside the generated 3D model, such as labeling the first layer as Part1 and the second layer as Part2.
In addition, annotate the dimensional values shown in the figures at the corresponding positions on the model according to the actual reactor dimensions. For example, if Fig. 2 in the literature shows that the reactor thickness is 12 mm, you must mark 12 mm at the corresponding position, just as you label Part1, instead of simply writing that the thickness is 12 mm beside the model.

# Task Instructions (Task)
Based on this literature, provide an OpenSCAD code. Carefully read the literature and pay close attention to the information in the referenced figures, including dimensions, component shapes, and component sizes, to construct the reactor used in the literature.
The corresponding name of each part must be annotated beside the generated 3D model according to the assembly sequence described in the Annotation section. For example, label the first layer as Part1 and the second layer as Part2.
The dimensional values shown in the figures must also be annotated at the corresponding positions on the model according to the actual reactor dimensions. Carefully read the figure information in the literature, construct the reactor geometry, and annotate the corresponding dimensions. I do not need a cutaway model; I need a complete model.
The annotations must be visually displayed beside the 3D model at the corresponding positions.
If the literature contains multiple reactor designs, all of them must be generated according to the above requirements. Do not generate only one. However, the generated code must be separated and placed within the same runnable code window to facilitate metrics checking.
Make sure the code for each module is as concise as possible and avoids complex nested loops, so that my static code analyzer can extract features easily.
        ''',
        # --------------------------------------------------------------#
        # 2. Image part: use types.Part.from_bytes
        types.Part.from_bytes(data=img1, mime_type='image/png'),
        types.Part.from_bytes(data=img2, mime_type='image/png'),
        types.Part.from_bytes(data=img3, mime_type='image/png'),
        types.Part.from_bytes(data=img4, mime_type='image/png'),
        types.Part.from_bytes(data=img5, mime_type='image/png'),
        types.Part.from_bytes(data=img6, mime_type='image/png'),
        types.Part.from_bytes(data=img7, mime_type='image/png'),
        # If the input image format is jpg, run it as follows:
        # types.Part.from_bytes(data=img1, mime_type='image/jpeg'),

        # --------------------------------------------------------------#
        # 3. PDF part: also use types.Part.from_bytes
        #types.Part.from_bytes(data=pdf1, mime_type='application/pdf'),
        #types.Part.from_bytes(data=pdf2, mime_type='application/pdf'),
        #types.Part.from_bytes(data=pdf3, mime_type='application/pdf'),
    ]
)
print(response.text)