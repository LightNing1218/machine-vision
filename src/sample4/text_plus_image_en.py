from google import genai
from google.genai import types  # Required import: types
from pathlib import Path

client = genai.Client(api_key="YOUR_API_KEY")
# -------------------------------------------------------------------------#
# 1. Key step: read the local file content into variables instead of only writing the file name
# ----------------------Image Description--------------------#
# Four items need to be changed when importing images:
# 1. Image name: "Image_Storage/reactor.png"
# 2. Import parameters: img1, img2, img3
# 3. Image format: png or jpg
# 4. data in types: types.Part.from_bytes(data=img1, mime_type='image/png'),
img1 = Path("Image_Storage/sample4_1.png").read_bytes()
img2 = Path("Image_Storage/sample4_2.png").read_bytes()

# ---------------------PDF Description---------------------#
# Three items need to be changed when importing PDFs:
# 1. PDF name: "PDF_Storage/microcontrolled reactor.pdf"
# 2. Import parameters: pdf1, pdf2, pdf3
# 3. data in types: types.Part.from_bytes(data=pdf1, mime_type='application/pdf'),
#pdf1 = Path("PDF_Storage/microcontrolled reactor.pdf").read_bytes()
#pdf2 = Path("PDF_Storage/microcontrolled reactor.pdf").read_bytes()
#pdf3 = Path("PDF_Storage/microcontrolled reactor.pdf").read_bytes()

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
1."We specified the nominal pitch (p_n) as 10.4 mm and the nominal coil radius (C_{{r,n}}) as 12.5 mm."
2."Two coil rotations... providing an overall reactor length of 4piC_{{r,n}}."
3."For the cross-sectional interpolation points, we applied lower and upper bounds of 2 and 4 mm, respectively, indicating minimum and maximum radial values."
4."Defined the bounds of height deviations (Delta z) as ±1 mm and radial deviations (Delta rho) as ±3.5 mm."
5."We defined six inducing points in both the axial direction and the radial direction, that is, n_p=6."
6."Specific cross-section along the length of the coil, with n_c=6 and n_l=6."
7."The cross-section undergoes periodic expansions and contractions approximately every half turn."
8."The design includes a pinch constricting the flow where the cross-sectional area is greatest, during the expansion phase."
9."Inlet and outlet... configured with outside diameter tube fittings of 8 and 10 mm."
10."The radius of curvature of the coil of design 3 starts relatively large and then reduces along the length of the reactor... resulting in a tighter design."
11."The pitch of the coil in design 3 starts small before increasing approximately halfway... and then decreasing near the reactor outlet to the extent that the coil path points downward."
                  
# Code Structure Requirements (Output Format - Key Section)
To facilitate subsequent automated Metrics evaluation, the OpenSCAD code you generate must follow these rules:

Parametric Definition (Global Parameters): Define all physical parameters at the very top of the code, such as wall_thickness, channel_diameter, and inner_volume.

Strict Modularity: Each independent physical component must be encapsulated in a separate module, for example module mixer_unit(), module inlet_port(), and module reactor_core().

Decoupled Assembly: At the end of the code, use union() or difference() to combine these modules. It is strictly forbidden to write all code in one large block.

Standardized Tagging: At the beginning of each module, add a comment indicating which SOP or AM rule the module follows, for example: // Compliance: SOP-Section-2.2.
Component Annotation: Each different component of the reactor designed in each paper must be annotated. For example, define them as Part1, Part2, Part3, etc. according to the assembly sequence. If the paper already provides explicit labels, follow the paper's labels. The name corresponding to each component must be annotated next to the generated 3D image, for example: first layer label: Part1; second layer label: Part2; and so on.
The actual dimensional values shown in the figures of the paper must also be annotated at the corresponding positions on the model. For example, if Fig. 2 in the paper shows that the reactor thickness is 12 mm, you must mark "12 mm" at the corresponding position, just like the Part1 annotation. Do not simply write "the thickness is 12 mm" off to the side; the dimension must be displayed at the specific corresponding position.

# Task Instructions (Task)
Based on this paper, provide an OpenSCAD code file. Carefully read the paper and pay close attention to the information in the referenced figures, including dimensional information and the shape and size of components, then construct the reactor used in the paper.
The generated 3D image must include annotations for each component according to the assembly sequence described under Component Annotation, for example: first layer label: Part1; second layer label: Part2; and so on.
The actual dimensional values shown in the figures must also be annotated at the corresponding positions on the model. Carefully read the figure information in the paper, construct the reactor geometry, and mark the corresponding dimensions. I do not need a dissected or sectional view; I need a complete model.
The annotations must be displayed clearly and intuitively next to the corresponding positions in the 3D model.
If the paper designs multiple reactors, you must generate all of them according to the above requirements; do not generate only one. However, the generated code should be separated to facilitate Metrics evaluation.
Please ensure that the code for each module is as concise as possible and avoid complex nested loops so that my static code analyzer can extract features.
        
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