from google import genai
from google.genai import types  # types must be imported
from pathlib import Path

client = genai.Client(api_key="YOUR_API_KEY")
# -------------------------------------------------------------------------#
# 1. Key point: read the local file content into variables instead of only writing the file name
# ----------------------Image description--------------------#
# Four items need to be changed when importing images:
# 1.Image file name："Image_Storage/reactor.png"
# 2.Input parameters：img1、img2、img3
# 3.Image format：png、jpg
# 4.typesdata in types：types.Part.from_bytes(data=img1, mime_type='image/png'),
img1 = Path("Image_Storage/sample10_1.png").read_bytes()
img2 = Path("Image_Storage/sample10_2.png").read_bytes()

# ---------------------PDF description---------------------#
# Three items need to be changed when importing PDFs:
# 1.PDF file name："PDF_Storage/microcontrolled_reactor.pdf"
# 2.Input parameters：pdf1、pdf2、pdf3
# 3.typesdata in types：types.Part.from_bytes(data=pdf1, mime_type='application/pdf'),
#pdf1 = Path("PDF_Storage/microcontrolled_reactor.pdf").read_bytes()
#pdf2 = Path("PDF_Storage/microcontrolled_reactor.pdf").read_bytes()
#pdf3 = Path("PDF_Storage/microcontrolled_reactor.pdf").read_bytes()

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
1.Prototype 2 (Figure 1B) is designed to produce a highly turbulent centrifugal flow pattern inside the cell, and that was successfully tested with a proton exchange membrane (PEM) configuration to produce ozone.

2.This design is adapted in this work to host a GDE as a cathode keeping the same electrolyte flow pattern. For a fair comparison, both cells are divided by the same type of PEM,  and both prototypes are equipped with the same GDE (size: 20 cm2,  circular shape, and thickness: 1.0 mm) and plate anodes (size: 20 cm2, circular shape, and thickness: 1.0 mm).

3.To go further in the knowledge about the influence of the electrolyte flow patterns, Prototype 2 was designed and manufactured in two different sizes  capable of hosting electrodes of 20 and 1.6 cm2 (scale-up factor 12.5). In both cases, the interelectrode gap was kept at the same value (24 mm).

4.While prototype B is composed of four-square pieces, and in the middle is located the membrane. In this prototype, the volume for the electrolyte is circular, with 42 mL of internal total volume. This circular shape inside the reactor favors turbulence at the inlet and outlet in the liquid and gas phases.
                  
# Code Structure Requirements (Output Format - Key Section)
To facilitate subsequent automated metrics evaluation, the OpenSCAD code you generate must follow the rules below:

Parameterized definitions (Global Parameters): define all physical parameters at the very top of the code, such as wall_thickness, channel_diameter, and inner_volume.

Strict modularity: each independent physical component must be encapsulated in an independent module, for example module mixer_unit(), module inlet_port(), or module reactor_core().

Decoupled assembly: combine these modules at the end of the code using union() or difference(). It is strictly forbidden to write all code in one large block.

Standardized tagging: at the beginning of each module, use comments such as // Compliance: SOP-Section-2.2.
Component annotation: every distinct component of each reactor designed in the literature must be annotated. For example, define the components as Part1, Part2, Part3, etc. according to the assembly order. If the literature provides explicit labels, use the labels from the literature. The corresponding name of each part must be labeled beside the generated 3D model; for example, label the first layer as Part1 and the second layer as Part2.
The dimensional values shown in the literature figures must also be annotated at the corresponding positions of the model according to the actual reactor dimensions. For example, if Figure 2 shows a reactor thickness of 12 mm, you must mark "12 mm" at the corresponding position, just like the Part1 annotation above; do not merely write "thickness is 12 mm" beside the model.

# Task Instructions (Task)
Based on this literature, provide an OpenSCAD code. Carefully read the literature and make sure to pay attention to the information in the referenced images, including dimensions, component shapes, component sizes, and other details, so as to construct the reactor used in the literature.
You must annotate the corresponding name of each part beside the generated 3D model according to the assembly order described in the component annotation requirements; for example, label the first layer as Part1 and the second layer as Part2.
You must also annotate the dimensional values shown in the images at the corresponding positions of the model according to the actual reactor dimensions. Carefully read the image information in the literature, construct the reactor shape, and label the corresponding dimensions. I do not need a sectional or exploded view; I need a complete model.
The annotated content must be displayed clearly and visually beside the 3D model at the corresponding positions.
If the literature describes multiple reactors, all of them must be generated according to the above requirements; do not generate only one. However, the generated code should remain separated to facilitate metrics evaluation.
Please ensure that the code for each module is as concise as possible and avoid complex nested loops so that my static code analyzer can extract features.
        ''',
        # --------------------------------------------------------------#
        # 2. Image section: use types.Part.from_bytes
        types.Part.from_bytes(data=img1, mime_type='image/png'),
        types.Part.from_bytes(data=img2, mime_type='image/png'),
        # If the input image format is JPG, run it as follows:
        # types.Part.from_bytes(data=img1, mime_type='image/jpeg'),

        # --------------------------------------------------------------#
        # 3. PDF section: also use types.Part.from_bytes
        #types.Part.from_bytes(data=pdf1, mime_type='application/pdf'),
        #types.Part.from_bytes(data=pdf2, mime_type='application/pdf'),
        #types.Part.from_bytes(data=pdf3, mime_type='application/pdf'),
    ]
)
print(response.text)