from google import genai
from google.genai import types  # types must be imported
from pathlib import Path

client = genai.Client(api_key="YOUR_API_KEY")
# -------------------------------------------------------------------------#
# 1. Key step: read the local file contents into variables instead of only writing the filenames
# ----------------------Image description--------------------#
# Four items must be changed when importing images:
# 1.Image filename:"Image_Storage/reactor.png"
# 2.Import parameters:img1, img2, img3
# 3.Image format:png, jpg
# 4.typesdata in types:types.Part.from_bytes(data=img1, mime_type='image/png'),
img1 = Path("Image_Storage/Plate E_1.png").read_bytes()
img2 = Path("Image_Storage/Plate E_2.png").read_bytes()
img3 = Path("Image_Storage/Plate E_3.png").read_bytes()
img4 = Path("Image_Storage/Plate F_1.png").read_bytes()
img5 = Path("Image_Storage/Plate F_2.png").read_bytes()
img6 = Path("Image_Storage/Plate F_3.png").read_bytes()
img7 = Path("Image_Storage/sample8.png").read_bytes()

# ---------------------PDF description---------------------#
# Three items must be changed when importing PDFs:
# 1.PDF filename:"PDF_Storage/microcontrolled_reactor.pdf"
# 2.Import parameters:pdf1, pdf2, pdf3
# 3.typesdata in types:types.Part.from_bytes(data=pdf1, mime_type='application/pdf'),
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
         You are now a senior computer-aided design (CAD) engineer specializing in automated modeling of lab-scale chemical reactors.

# Reference Materials

Original description:
1.Plates E and F have holes along the plate perimeter that are designed to be put together via screws

2.we deploy two elements: rubber gaskets of carefully adjusted thickness

3.The thickness of the gasket must be equal to the thickness of the electrocatalytic material being held (to avoid any irregularities in the assembled reactor)

4.the proposed plates are as thin as possible, thus significantly reducing the distance between the cathode and the anode.

5.Recommended printing parameters for each plate (Plate_A–F):Layer Height:0.1 mm;Shell Width:0.8 mm

6.PlateE:This file contains the 3D-printable model of a square plate with a hollow, hexagonal center. The hexagon has holes on opposing sides to enable fluid introduction and flow.And this plate has eight holes along its perimeter for screw-based clamping.

7.PlateF:This file contains the 3D-printable model of a square plate with an open serpentine flow channel. The serpentine channel has a hole on either end to enable fluid flow with a diameter of 3.0 mm. This plate has eight holes along its perimeter for screw-based clamping.

8.All plates detailed above are modeled to be 75 mm x 75 mm x 6 mm, with the inlet tubes of the hexagonal plates (Plate_E) increasing the length to 95 mm.

9.Flow Cell Assembly:1. Plate_F
                   2. Rubber gasket + cathode held in place with copper tape; a "tag" was made from the copper tape and attached to the copper tape inside the flow cell to stick outside the flow cell;the copper tape holding the cathode in place was face down.
                   3. Plate_E
                   4. Membrane
                   5. Rubber gasket with a square cut out of its center
                   6. Rubber gasket + anode held in place with copper tape; a "tag" was made from the copper tape and attached to the copper tape inside the flow cell to stick outside the flow cell; the copper tape holding the anode in place was face down.
                   7. Plate_F
                   9. Layer the printed plates and gaskets from bottom to top in the following order to create the flow cell.
                       a. Plate_F b. Rubber gasket + cathode c. Plate_E d. Membrane e. Rubber gasket with a center square removed f. Rubber gasket + anode g. Plate_F.
                   
# Code Structure Requirements (Output Format - Key Section)
To facilitate subsequent automated metrics evaluation, the OpenSCAD code you generate must follow the rules below:

Parametric Definitions (Global Parameters):Define all physical parameters at the very top of the code, such as wall_thickness, channel_diameter, and inner_volume.

Strict Modularity (Strict Modularity):Each independent physical component must be encapsulated in a separate module, for example module mixer_unit(), module inlet_port(), and module reactor_core().

Decoupled Assembly (Decoupled Assembly):At the end of the code, combine these modules using union() or difference(). It is strictly prohibited to write all code in one large block.

Standardized Tagging (Standardized Tagging):At the beginning of each module, for example: // Compliance: SOP-Section-2.2.
Component Annotation (Annotation):Be sure to annotate every distinct component of each reactor designed in the literature. For example, define them as Part1, Part2, Part3, etc. according to the assembly order. If the literature provides explicit labels, use the labels from the literature. Mark the corresponding name of each part beside the generated 3D model, such as labeling the first layer as Part1 and the second layer as Part2;
You also need to annotate the dimensional values shown in the literature figures at the corresponding positions of the model according to the reactor's actual dimensions. For example, if Figure 2 in the literature shows that the reactor thickness is 12 mm, then you need to mark 12 mm at the corresponding position, in the same way as annotating Part1 above. Do not simply write "thickness = 12 mm" beside the model; the 12 mm label must be placed at the specific corresponding location.

# Task Instructions (Task)
Based on this literature, provide a piece of OpenSCAD code. Carefully read the literature and be sure to pay attention to the information in the referenced images, including dimensional information, component shapes, component sizes, etc., and construct the reactor used in the literature.
一定需要按照Component Annotation(Annotation)描述的组装顺序在所生成的3D图像旁边标注出每一部分对应的名字:for example, label the first layer:Part1,label the second layer:Part2etc..
You also need to annotate the dimensional values shown in the figures at the corresponding positions of the model according to the actual dimensions of the reactor. Carefully read the image information in the literature, construct the reactor shape, and annotate the corresponding dimensions. I do not need a cutaway view; I need a complete model.
The annotated content (Annotation) must be visually displayed beside the 3D model at the corresponding positions.
If the literature contains multiple reactor designs, generate all of them according to the above requirements; do not generate only one. However, the generated code should be separated to facilitate metrics evaluation.
Please ensure that the code for each module is as concise as possible and avoid complex nested loops so that my static code analyzer can extract features.
        ''',
        # --------------------------------------------------------------#
        # 2. Image section: use types.Part.from_bytes
        types.Part.from_bytes(data=img1, mime_type='image/png'),
        types.Part.from_bytes(data=img2, mime_type='image/png'),
        types.Part.from_bytes(data=img3, mime_type='image/png'),
        types.Part.from_bytes(data=img4, mime_type='image/png'),
        types.Part.from_bytes(data=img5, mime_type='image/png'),
        types.Part.from_bytes(data=img6, mime_type='image/png'),
        types.Part.from_bytes(data=img7, mime_type='image/png'),
        # If the input image format is JPG, run it in the following way:
        # types.Part.from_bytes(data=img1, mime_type='image/jpeg'),

        # --------------------------------------------------------------#
        # 3. PDF section: also use types.Part.from_bytes
        #types.Part.from_bytes(data=pdf1, mime_type='application/pdf'),
        #types.Part.from_bytes(data=pdf2, mime_type='application/pdf'),
        #types.Part.from_bytes(data=pdf3, mime_type='application/pdf'),
    ]
)
print(response.text)