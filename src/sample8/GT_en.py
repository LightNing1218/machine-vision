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
img1 = Path("GT_Image_Storage/Plate E_1.png").read_bytes()
img2 = Path("GT_Image_Storage/Plate E_2.png").read_bytes()
img3 = Path("GT_Image_Storage/Plate E_3.png").read_bytes()
img4 = Path("GT_Image_Storage/Plate F_1.png").read_bytes()
img5 = Path("GT_Image_Storage/Plate F_2.png").read_bytes()
img6 = Path("GT_Image_Storage/Plate F_3.png").read_bytes()
img7 = Path("GT_Image_Storage/sample8.png").read_bytes()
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
                   
10.PlateF:The bottom of Plate_F features a serpentine groove measuring 18–20 mm in length, 5–6 mm in width, with a bending radius of 6–6.5 mm and a thickness of 1–1.5 mm; the outer perimeter of the serpentine groove is composed of four chamfered squares, each with a side length of 25–30 mm.There are two raised vent holes at the top (see the images for details, such as sample8.png and Plate F_1.png). The raised vent holes and the serpentine groove are located on opposite sides; the vent holes must not be generated above the serpentine channel.

11.PlateE:The lengths of the sides of the hexagon are symmetrically distributed as 23–25 mm and 13–15 mm

12.The rubber gasket is 2.3–2.5 mm thick

13.Screw:M3 x 40mm screw with nut

# Code Structure Requirements (Output Format - Key Section)
To facilitate subsequent automated metrics evaluation, the OpenSCAD code you generate must follow the rules below:

Parametric Definitions (Global Parameters):Define all physical parameters at the very top of the code, such as wall_thickness, channel_diameter, and inner_volume.

Strict Modularity (Strict Modularity):Each independent physical component must be encapsulated in a separate module, for example module mixer_unit(), module inlet_port(), and module reactor_core().

Decoupled Assembly (Decoupled Assembly):At the end of the code, combine these modules using union() or difference(). It is strictly prohibited to write all code in one large block.

Standardized Tagging (Standardized Tagging):At the beginning of each module, use comments to indicate which SOP or AM rule the module follows, for example: // Compliance: SOP-Section-2.2.
Annotate the corresponding name of each component according to the assembly order described in item 9 of the Flow Cell Assembly section. For example, label the first layer as PlateF, the second layer as Rubber gasket + cathode, etc. Also annotate the reactor dimensions in order: length 75 mm, width 75 mm, and height 22.5-25 mm. In addition, annotate the dimensional parameters of the bottom serpentine channel.

# Task Instructions (Task)
Please model this reactor based on the input above.
再结合文献中这些对该反应器相关的图片信息(Plate E的三个图片是Plate E的三视图,Plate F的三个图片是Plate F的三视图),你能否再基于以上的文本描述以及Image description,给我OpenSCAD的code.
You must annotate the corresponding name of each component beside the generated 3D model according to the assembly order described in item 9 of the Flow Cell Assembly section. For example, label the first layer as PlateF, the second layer as Rubber gasket + cathode, etc. Also annotate the reactor dimensions in order: length 75 mm, width 75 mm, and height 22.5-25 mm. In addition, annotate the dimensional parameters of the bottom serpentine channel. I do not need a cutaway view; I need a complete model.
The annotated content (Annotation) must be visually displayed beside the 3D model at the corresponding positions.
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