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
img1 = Path("GT_Image_Storage/sample10_1.png").read_bytes()
img2 = Path("GT_Image_Storage/sample10_2.png").read_bytes()
# ---------------------PDF Description---------------------#
# Three items need to be changed when importing PDFs:
# 1. PDF file name: "PDF_storage/new reactor.pdf"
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

1.Prototype 2 (Figure 1B) is designed to produce a highly turbulent centrifugal flow pattern inside the cell, and that was successfully tested with a proton exchange membrane (PEM) configuration to produce ozone.

2.This design is adapted in this work to host a GDE as a cathode keeping the same electrolyte flow pattern. For a fair comparison, both cells are divided by the same type of PEM,  and both prototypes are equipped with the same GDE (size: 20 cm2,  circular shape, and thickness: 1.0 mm) and plate anodes (size: 20 cm2, circular shape, and thickness: 1.0 mm).

3.To go further in the knowledge about the influence of the electrolyte flow patterns, Prototype 2 was designed and manufactured in two different sizes  capable of hosting electrodes of 20 and 1.6 cm2 (scale-up factor 12.5). In both cases, the interelectrode gap was kept at the same value (24 mm).

4.While prototype B is composed of four-square pieces, and in the middle is located the membrane. In this prototype, the volume for the electrolyte is circular, with 42 mL of internal total volume. This circular shape inside the reactor favors turbulence at the inlet and outlet in the liquid and gas phases.

5.Flow Cell Assembly:1. Part1:Inside the square frame is a cylindrical hole (51.5 mm in diameter), and at its center are two raised holes (approximately 10–12 mm in diameter) for connecting electrodes.The thickness of Part 1 is approximately 17.1 mm.
                   2. Part2:Inside the square frame is a circle (with the same diameter as the inscribed circle in Part 1), and there is a screw hole at each of the four corners of the square. Part 2 is approximately 1 mm thick.
                   3. Part3:Inside the square frame is a circle (with the same diameter as the inscribed circle in Part 1), and there is a screw hole at each of the frame’s four corners. There are two holes at the top of the square frame to allow liquid to flow in and out (the holes have a diameter of 10–11 mm), and the distance between the two holes is 50–51.5 mm. Part 3 is 12 mm thick.
                   4. Part4:Its structure is the same as Part 2.
                   5. Membrane:A square membrane with a screw hole in each corner, all of which are the same size as the screw holes in the rest of the membrane
                   6. Part5: Its structure is the same as Part 4.
                   7. Part6: Its structure is the same as Part 3.
                   8. Part7: Its structure is the same as Part 2.
                   9. Part8: Its structure is the same as Part 1.
                   10. Layer the printed parts and membrane from bottom to top in the following order to create the flow cell.
                       a.Part1 b.Part2 c.Part3 d.Part4 e.Membrane f.Part5 g.Part6 h.Part7 i.Part8 
                   
6.The total thickness of the Prototype 2 model is 58.2 mm (excluding the holes with protruding centers in Parts 1 and 8). The thickness of the section comprising Parts 3, Parts 4, the membrane, Part 5, and Part 6 is 24 mm.

7.The 22.2 mm shown in the figure refers to the distance between the holes at the top of the Part 3 and Part 6 frames, not the distance between the two holes at the top of Part 3. The distance between the two holes at the top of Part 3 is 50–51.5 mm.

# Code Structure Requirements (Output Format - Key Section)
To facilitate subsequent automated metrics evaluation, the OpenSCAD code you generate must follow the rules below:

Parameterized Definitions (Global Parameters): Define all physical parameters at the very top of the code, such as wall_thickness, channel_diameter, and inner_volume.

Strict Modularity: Each independent physical component must be encapsulated in a separate module, such as module mixer_unit(), module inlet_port(), or module reactor_core().

Decoupled Assembly: At the end of the code, use union() or difference() to combine these modules. Do not place all code inside one large monolithic block.

Standardized Tagging: At the beginning of each module, use a comment to specify which SOP or AM rule the module follows, for example: // Compliance: SOP-Section-2.2.
Label each part according to the assembly order described in Item 10 of the Flow Cell Assembly section, such as labeling the first layer as Part1 and the second layer as Part2. Also annotate the dimensional values shown in the figure, including 51.5, 58.2, 24, and 22.2, at the corresponding positions of the model according to the actual reactor dimensions.

# Task Instructions (Task)
Based on this paper, provide an OpenSCAD code file. You must carefully read the paper and pay close attention to the information in the figures cited in the paper, including dimensions, component shapes, component sizes, and related details, so as to construct the reactor used in the paper.
You must label the corresponding name of each part beside the generated 3D image according to the assembly order described in the Component Annotation section, such as labeling the first layer as Part1 and the second layer as Part2.
You must also annotate the dimensional values shown in the figures at the corresponding positions of the model according to the actual dimensions of the reactor. Carefully read the figure information in the paper, construct the reactor geometry, and label the corresponding dimensions. I do not need a cutaway view; I need a complete model.
The annotation content must be displayed visually beside the 3D model at the corresponding positions.
If the paper designs multiple reactors, you must generate all of them according to the above requirements. Do not generate only one. However, the generated code must be separated to facilitate my metrics evaluation.
Please ensure that the code of each module is as concise as possible and avoid complex nested loops so that my static code analyzer can extract features.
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