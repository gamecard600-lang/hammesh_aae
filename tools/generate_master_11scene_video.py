import os
import sys
import json
import time
import asyncio
import subprocess
from PIL import Image, ImageDraw, ImageFont
import edge_tts
from moviepy import VideoFileClip, AudioFileClip, ImageClip, concatenate_videoclips

# =========================================================
# 1. 11-SCENE MASTER SCRIPT DEFINITIONS (PROMPT COMPLIANT)
# =========================================================
MASTER_11_SCENES = [
    {
        "scene_id": 1,
        "title": "Topic 1: Thermodynamic Systems & Control Volume",
        "subtopic": "Scene 1: Opening Hook & Core Engineering Question",
        "narration": "આપણે રોજિંદા જીવનમાં અનેક મશીનો જોઈએ છીએ. Steam turbine વીજળી ઉત્પન્ન કરે છે, compressor હવાને દબાવે છે, pump પાણી પહોંચાડે છે અને boiler પાણીમાંથી વરાળ બનાવે છે. પરંતુ આ બધા મશીનોનું Thermodynamic Analysis કેવી રીતે કરવામાં આવે છે? કોઈપણ મશીનનો અભ્યાસ શરૂ કરતાં પહેલાં આપણે નક્કી કરવું પડે છે કે આપણે કયા પદાર્થનો અથવા કયા વિસ્તારનો અભ્યાસ કરવા માંગીએ છીએ. આ પસંદ કરેલા પદાર્થ અથવા વિસ્તારને Thermodynamic System કહેવામાં આવે છે. આજે આપણે System, Surroundings, Boundary, Closed System, Open System, Isolated System અને Control Volume ને વાસ્તવિક ઉદાહરણો દ્વારા સમજીશું.",
        "bullet_points": [
            "• Mechanical Machinery: Turbines, Compressors, Pumps, Boilers",
            "• Core Question: How is Thermodynamic Analysis performed?",
            "• Fundamental Step: Selecting quantity of matter or region in space",
            "• Definition: Selected region = Thermodynamic System"
        ],
        "formula": "Core Question: આપણે Thermodynamic System કોને કહીએ છીએ?",
        "graphic_type": "power_plant"
    },
    {
        "scene_id": 2,
        "title": "Thermodynamic Fundamentals",
        "subtopic": "Scene 2: System, Surroundings, Boundary & Universe",
        "narration": "સૌપ્રથમ Thermodynamic System ની વ્યાખ્યા સમજીએ. અવકાશમાં પસંદ કરેલ ચોક્કસ દળ અથવા ચોક્કસ વિસ્તાર, જેના પર આપણું Thermodynamic Analysis કેન્દ્રિત હોય, તેને System કહેવામાં આવે છે. ધારો કે એક વાસણમાં પાણી ગરમ કરવામાં આવી રહ્યું છે. જો આપણને પાણીનું તાપમાન, દબાણ અથવા ઊર્જામાં થતો ફેરફાર સમજવો હોય, તો આપણે આ પાણીને System તરીકે પસંદ કરી શકીએ છીએ. હવે System સિવાયનો બાકીનો સમગ્ર વિસ્તાર Surroundings કહેવાય છે. System અને Surroundings ને અલગ પાડતી વાસ્તવિક અથવા કલ્પિત સપાટીને Boundary કહેવામાં આવે છે. હવે System અને Surroundings બંનેને ભેગાં કરીએ, તો આપણને Universe મળે છે. એટલે કે, Universe બરાબર System વત્તા Surroundings. આ ત્રણેય શબ્દો Thermodynamics ના પાયાના શબ્દો છે.",
        "bullet_points": [
            "1. System: Quantity of matter under analysis",
            "2. Surroundings: Everything external to the system",
            "3. Boundary: Real or imaginary surface separating system & surroundings",
            "4. Universe = System + Surroundings"
        ],
        "formula": "Universe = System + Surroundings",
        "graphic_type": "system_diagram"
    },
    {
        "scene_id": 3,
        "title": "Thermodynamic Boundaries",
        "subtopic": "Scene 3: Types of Boundary (Fixed, Movable, Real, Adiabatic)",
        "narration": "હવે Boundary ના પ્રકારો સમજીએ. પ્રથમ છે Fixed Boundary. જે Boundary પોતાની સ્થિતિ બદલતી નથી તેને Fixed Boundary કહેવામાં આવે છે, જેમ કે rigid sealed tank ની દિવાલ! બીજો પ્રકાર છે Movable Boundary. જે Boundary પોતાની સ્થિતિ બદલી શકે છે તેને Movable Boundary કહેવામાં આવે છે, જેમ કે Piston-cylinder માં piston ઉપર-નીચે ખસે છે. ત્રીજો તફાવત છે Real અને Imaginary Boundary. Real Boundary ભૌતિક રીતે અસ્તિત્વ ધરાવે છે, જ્યારે Imaginary Boundary એ વિશ્લેષણ માટે ધારેલી કલ્પિત સપાટી છે. Diathermic Boundary માંથી Heat Transfer થઈ શકે છે. જ્યારે Adiabatic Boundary માંથી Heat Transfer થતું નથી, એટલે કે Q બરાબર શૂન્ય!",
        "bullet_points": [
            "• Fixed Boundary: Position does not change (Rigid Sealed Tank)",
            "• Movable Boundary: Position changes (Moving Piston inside Cylinder)",
            "• Real Boundary (Physical Wall) vs Imaginary Boundary (Plane in Pipe)",
            "• Diathermic (Heat Transfer OK) vs Adiabatic Boundary (Q = 0)"
        ],
        "formula": "Diathermic: Heat Flow Allowed | Adiabatic: Q = 0",
        "graphic_type": "boundary_types"
    },
    {
        "scene_id": 4,
        "title": "Classification of Systems",
        "subtopic": "Scene 4: Closed System (Control Mass)",
        "narration": "હવે Thermodynamic Systems ના સૌથી મહત્વપૂર્ણ પ્રકારો સમજીએ. પ્રથમ છે Closed System, જેને Control Mass પણ કહેવામાં આવે છે. Closed System માં System ની અંદર રહેલું Mass સ્થિર રહે છે. એટલે કે Boundary માંથી Mass અંદર કે બહાર જઈ શકતું નથી. પરંતુ Energy નું Transfer થઈ શકે છે! ચાલો, Piston-cylinder નું ઉદાહરણ લઈએ. Cylinder ની અંદર gas બંધ છે. હવે આપણે gas ને ગરમ કરીએ તો Heat Transfer થઈ શકે છે. Gas expand થાય તો piston ઉપર ખસે છે અને System Work કરે છે. અહીં ધ્યાન આપો કે gas ના molecules ની સંખ્યા બદલાતી નથી, એટલે Mass Transfer શૂન્ય છે!",
        "bullet_points": [
            "• Control Mass: Mass is Constant (dm = 0)",
            "• Mass Transfer: NO (Mass cannot cross boundary)",
            "• Energy Transfer: YES (Heat Q & Work W cross boundary)",
            "• Real Example: Sealed Piston-Cylinder, Bomb Calorimeter"
        ],
        "formula": "Closed System: dm = 0 (Mass Constant) | Energy Allowed",
        "graphic_type": "closed_system"
    },
    {
        "scene_id": 5,
        "title": "Classification of Systems",
        "subtopic": "Scene 5: Open System (Control Volume)",
        "narration": "બીજો પ્રકાર છે Open System, જેને Control Volume પણ કહેવામાં આવે છે. Open System માં Mass અને Energy બંને System ની Boundary પાર કરી શકે છે. આ સમજવા માટે Steam Turbine નું ઉદાહરણ લઈએ. Turbine ના inlet માંથી ઊંચા દબાણ અને ઊંચા તાપમાનની steam પ્રવેશે છે, blades ને ફેરવે છે અને outlet માંથી બહાર નીકળે છે. અહીં Mass સતત અંદર પણ આવે છે અને બહાર પણ જાય છે. Turbine માંથી shaft દ્વારા Work Output મળે છે. આપણી પસંદ કરેલી સપાટીને Control Surface અને અંદરની જગ્યાને Control Volume કહેવાય છે. Turbine, Compressor, Pump, Boiler, Nozzle અને Diffuser Open System ના ઉત્તમ ઉદાહરણો છે!",
        "bullet_points": [
            "• Control Volume: Space chosen for fluid flow analysis",
            "• Mass Transfer: YES (Fluid enters & exits boundary)",
            "• Energy Transfer: YES (Shaft Work & Heat flow)",
            "• Equipment: Steam Turbines, Compressors, Pumps, Boilers, Nozzles"
        ],
        "formula": "Control Volume (Open System): Mass & Energy Transfer YES",
        "graphic_type": "open_system"
    },
    {
        "scene_id": 6,
        "title": "Governing Control Volume Equations",
        "subtopic": "Scene 6: Mass Flow Rate & Continuity Equation",
        "narration": "Open System માં એક મહત્વપૂર્ણ રાશિ છે Mass Flow Rate. કોઈ pipe ના cross-section માંથી પ્રતિ સેકન્ડ જેટલું Mass પસાર થાય તેને Mass Flow Rate કહેવામાં આવે છે. તેને m dot દ્વારા દર્શાવાય છે. જો fluid ની density rho, pipe નું cross-sectional area A અને average velocity V હોય, તો સમીકરણ છે: m dot બરાબર rho ગુણ્યા A ગુણ્યા V. SI Unit kilogram per second છે. ધારો કે પાણીની Density 1000 kg/m³, Area 0.01 m² અને Velocity 2 m/s હોય, તો Mass Flow Rate 1000 ગુણ્યા 0.01 ગુણ્યા 2 બરાબર 20 kg/s થાય છે! અસંકોચનીય ફ્લુઈડ માટે કન્ટીન્યુઈટી ઈક્વેશન rho1 A1 V1 બરાબર rho2 A2 V2 થાય છે!",
        "bullet_points": [
            "• Mass Flow Rate: m_dot = rho * A * V (Unit: kg/s)",
            "• Volumetric Flow Rate: V_dot = A * V (Unit: m^3/s)",
            "• Worked Calculation: m_dot = 1000 * 0.01 * 2 = 20 kg/s",
            "• Continuity Equation: rho1 * A1 * V1 = rho2 * A2 * V2"
        ],
        "formula": "m_dot = rho * A * V (kg/s) | rho1 A1 V1 = rho2 A2 V2",
        "graphic_type": "flow_equations"
    },
    {
        "scene_id": 7,
        "title": "Classification of Systems",
        "subtopic": "Scene 7: Isolated System & Comparison",
        "narration": "ત્રીજો પ્રકાર છે Isolated System. જે System માંથી ન તો Mass Transfer થાય છે અને ન તો Energy Transfer થાય છે, તેને Isolated System કહેવામાં આવે છે. આદર્શ રીતે Thermos Flask ને Isolated System નું ઉદાહરણ માનવામાં આવે છે. Thermos Flask ની રચના એવી હોય છે કે Heat Transfer ખૂબ ઓછું થાય. હવે ત્રણેય પ્રકારનો તફાવત ફરીથી સમજીએ. Closed System માં Mass Transfer થતું નથી પણ Energy Transfer થઈ શકે છે. Open System માં Mass અને Energy બંનેનું Transfer શક્ય છે. Isolated System માં ન તો Mass Transfer થાય છે અને ન તો Energy Transfer થાય છે!",
        "bullet_points": [
            "• Isolated System: Neither Mass nor Energy crosses boundary (Q=0, W=0, dm=0)",
            "• Ideal Example 1: Entire Universe",
            "• Practical Example: Insulated Thermos Flask",
            "• Closed (dm=0), Open (Mass & Energy Flow), Isolated (Q=0, W=0, dm=0)"
        ],
        "formula": "Isolated: Q = 0 | W = 0 | dm = 0 | System Comparison Table",
        "graphic_type": "isolated_system"
    },
    {
        "scene_id": 8,
        "title": "Analysis Approaches",
        "subtopic": "Scene 8: Macroscopic vs Microscopic Approach",
        "narration": "Thermodynamic System નો અભ્યાસ કરવાની બે પદ્ધતિઓ છે. પ્રથમ છે Macroscopic Approach. આ પદ્ધતિમાં આપણે System ને સમગ્ર રૂપે જોઈએ છીએ અને Pressure, Volume, Temperature જેવી measurable properties દ્વારા તેનું વિશ્લેષણ કરીએ છીએ. ઉદાહરણ તરીકે, એક gas cylinder નું Pressure 5 bar છે અને Temperature 300 Kelvin છે. બીજી છે Microscopic Approach. આ પદ્ધતિમાં આપણે પદાર્થના અણુઓ અને પરમાણુઓના સ્તરે અભ્યાસ કરીએ છીએ, જેમ કે Molecules ની ગતિ, તેમની Collision અને Energy Distribution!",
        "bullet_points": [
            "• Macroscopic Approach: Overall system behavior (P, V, T properties)",
            "• Microscopic Approach: Molecular level behavior & statistical mechanics",
            "• Classical Thermodynamics = Macroscopic Approach",
            "• Statistical Thermodynamics = Microscopic Approach"
        ],
        "formula": "Macroscopic: P, V, T Properties | Microscopic: Molecular Motion",
        "graphic_type": "approaches"
    },
    {
        "scene_id": 9,
        "title": "Phase Classification of Systems",
        "subtopic": "Scene 9: Homogeneous vs Heterogeneous System",
        "narration": "હવે System ને તેના Phase ના આધારે સમજીએ. જે System માં એક જ Phase હોય તેને Homogeneous System કહેવામાં આવે છે, જેમ કે એક જ તાપમાને રહેલું શુદ્ધ પ્રવાહી પાણી! બીજી તરફ, જે System માં એકથી વધુ Phase હોય તેને Heterogeneous System કહેવામાં આવે છે, જેમ કે પાણી અને બરફનું મિશ્રણ! અહીં Liquid Phase અને Solid Phase બંને હાજર છે. પાણી અને તેલનું મિશ્રણ પણ બે અલગ Liquid Phases ધરાવે છે. Homogeneous અને Heterogeneous નો નિર્ણય Phases ના આધારે થાય છે!",
        "bullet_points": [
            "• Homogeneous System: Single Phase throughout (Pure Liquid Water)",
            "• Heterogeneous System: Multiple Phases present (Ice + Water Mixture)",
            "• Phase Boundary: Physical interface separating distinct phases",
            "• Water + Oil Mixture = Heterogeneous System (2 Liquid Phases)"
        ],
        "formula": "Homogeneous: Single Phase | Heterogeneous: Multi-Phase (Ice + Water)",
        "graphic_type": "phase_systems"
    },
    {
        "scene_id": 10,
        "title": "Exam-Focused Concept Revision",
        "subtopic": "Scene 10: GSSSB AAE High-Yield Exam Points & Traps",
        "narration": "ચાલો, હવે આ Topic ના સૌથી મહત્વપૂર્ણ મુદ્દાઓનું Revision કરીએ! પ્રથમ પ્રશ્ન: Closed System માં Mass Transfer થઈ શકે? ના. Closed System માં Mass Transfer થતું નથી. બીજો પ્રશ્ન: Open System ને બીજા કયા નામથી ઓળખવામાં આવે છે? તેને Control Volume કહેવામાં આવે છે. ત્રીજો પ્રશ્ન: Adiabatic Boundary માં Heat Transfer કેટલું હોય છે? આદર્શ Adiabatic Boundary માટે Heat Transfer શૂન્ય હોય છે. ચોથો પ્રશ્ન: Thermos Flask કયા પ્રકારના System નું ઉદાહરણ છે? તે Isolated System નું વ્યવહારુ ઉદાહરણ છે!",
        "bullet_points": [
            "• Q1: Closed System Mass Transfer? NO (dm = 0)",
            "• Q2: Open System Alternative Name? Control Volume (C.V.)",
            "• Q3: Adiabatic Boundary Heat Transfer? Q = 0",
            "• Q4: Thermos Flask Example? Practical Isolated System",
            "• GSSSB Golden Point: Filling gas cylinder = Variable Flow Process"
        ],
        "formula": "GSSSB AAE Exam Revision Checklist & Golden Points",
        "graphic_type": "exam_checklist"
    },
    {
        "scene_id": 11,
        "title": "Lesson Summary & Closing",
        "subtopic": "Scene 11: Final Summary & Next Topic Preview",
        "narration": "Thermodynamic Analysis માં કોઈપણ મશીન અથવા પ્રક્રિયાનો અભ્યાસ શરૂ કરતાં પહેલાં System ની યોગ્ય પસંદગી કરવી અત્યંત જરૂરી છે. Closed System, Open System અને Isolated System વચ્ચેનો તફાવત સમજવાથી આગળના Thermodynamics ના વિષયો જેવા કે First Law of Thermodynamics અને Control Volume Energy Analysis સમજવામાં સરળતા રહેશે. આ સાથે Thermodynamic Systems & Control Volume નો અભ્યાસ પૂર્ણ થાય છે.",
        "bullet_points": [
            "✔ System, Boundary, Surroundings & Universe Fundamentals",
            "✔ Closed (dm=0), Open (Mass & Energy Flow), Isolated (Q=0, W=0, dm=0)",
            "✔ Mass Flow Rate Equation: m_dot = rho * A * V (kg/s)",
            "✔ Complete Syllabus Topic Verified for GSSSB AAE Prep"
        ],
        "formula": "Topic 1 Complete! Next Lesson: Zeroth Law & Temperature",
        "graphic_type": "closing_summary"
    }
]

# =========================================================
# 2. RENDER UNCLUTTERED 1080P SCENE FRAME (NO TEXT OVERLAP)
# =========================================================
def render_scene_frame(scene_info: dict, output_image_path: str):
    width, height = 1920, 1080
    image = Image.new("RGB", (width, height), color=(15, 23, 42)) # Dark Slate #0F172A
    draw = ImageDraw.Draw(image)

    try:
        font_main_title = ImageFont.truetype("arial.ttf", 44)
        font_sub_title = ImageFont.truetype("arial.ttf", 30)
        font_body = ImageFont.truetype("arial.ttf", 26)
        font_formula = ImageFont.truetype("arial.ttf", 36)
    except:
        font_main_title = ImageFont.load_default()
        font_sub_title = ImageFont.load_default()
        font_body = ImageFont.load_default()
        font_formula = ImageFont.load_default()

    # 1. FIXED HEADER BANNER (Top Reserved Zone: y=40 to y=150)
    draw.rectangle([60, 40, 1860, 46], fill=(37, 99, 235)) # Top Accent Line
    draw.text((60, 60), scene_info["title"], fill=(248, 250, 252), font=font_main_title)
    draw.text((60, 120), scene_info['subtopic'], fill=(148, 163, 184), font=font_sub_title)
    draw.rectangle([60, 165, 1860, 167], fill=(51, 65, 85)) # Separator Line

    # 2. CONTENT AREA: LEFT CONTAINER (Text Bullet Points: x=60 to x=1100, y=190 to y=840)
    draw.rectangle([60, 190, 1120, 840], fill=(30, 41, 59), outline=(51, 65, 85), width=2)
    draw.rectangle([60, 190, 1120, 230], fill=(51, 65, 85))
    draw.text((80, 195), "KEY TEACHING POINTS & EXPLANATION", fill=(203, 213, 225), font=font_sub_title)

    y_text = 260
    for bp in scene_info["bullet_points"]:
        draw.text((90, y_text), bp, fill=(241, 245, 249), font=font_body)
        y_text += 70

    # 3. CONTENT AREA: RIGHT CONTAINER (Diagram / 3D Graphics: x=1150 to x=1860, y=190 to y=840)
    draw.rectangle([1150, 190, 1860, 840], fill=(30, 41, 59), outline=(37, 99, 235), width=3)
    draw.rectangle([1150, 190, 1860, 230], fill=(37, 99, 235))
    draw.text((1170, 195), "3D MECHANICAL VISUALIZATION", fill=(255, 255, 255), font=font_sub_title)

    # Render Visual Graphic inside Right Container based on graphic_type
    cx, cy = 1505, 515
    gtype = scene_info.get("graphic_type", "system_diagram")

    if gtype == "power_plant":
        draw.rectangle([cx - 250, cy - 200, cx + 250, cy + 200], fill=(15, 23, 42), outline=(37, 99, 235), width=3)
        draw.text((cx - 180, cy - 140), "STEAM TURBINE / PLANT", fill=(250, 204, 21), font=font_sub_title)
        draw.text((cx - 200, cy - 40), "• High P & T Steam Inflow", fill=(34, 197, 94), font=font_body)
        draw.text((cx - 200, cy + 40), "• Shaft Work Output (W)", fill=(234, 179, 8), font=font_body)
        draw.text((cx - 200, cy + 120), "• Exhaust Steam Outflow", fill=(239, 68, 68), font=font_body)

    elif gtype == "closed_system":
        draw.rectangle([cx - 180, cy - 200, cx + 180, cy + 200], outline=(100, 116, 139), width=4)
        draw.rectangle([cx - 170, cy - 60, cx + 170, cy + 80], fill=(34, 197, 94), outline=(22, 163, 74), width=3)
        draw.text((cx - 140, cy - 140), "SEALED SYSTEM (dm = 0)", fill=(239, 68, 68), font=font_sub_title)
        draw.text((cx - 120, cy + 120), "Heat Q & Work W OK", fill=(250, 204, 21), font=font_body)

    elif gtype == "open_system":
        draw.rectangle([cx - 220, cy - 200, cx + 220, cy + 200], outline=(34, 197, 94), width=4)
        draw.text((cx - 180, cy - 160), "CONTROL VOLUME (C.V.)", fill=(34, 197, 94), font=font_sub_title)
        draw.text((cx - 190, cy - 40), "===> Mass Flow In (m1)", fill=(59, 130, 246), font=font_body)
        draw.text((cx - 190, cy + 40), "===> Mass Flow Out (m2)", fill=(234, 179, 8), font=font_body)
        draw.text((cx - 190, cy + 120), "Mass & Energy Cross CS", fill=(241, 245, 249), font=font_body)

    elif gtype == "isolated_system":
        draw.rectangle([cx - 200, cy - 200, cx + 200, cy + 200], fill=(15, 23, 42), outline=(234, 179, 8), width=6)
        draw.text((cx - 170, cy - 120), "INSULATED SYSTEM", fill=(234, 179, 8), font=font_sub_title)
        draw.text((cx - 160, cy - 20), "No Mass Flow (dm = 0)", fill=(239, 68, 68), font=font_body)
        draw.text((cx - 160, cy + 60), "No Heat Flow (Q = 0)", fill=(239, 68, 68), font=font_body)

    elif gtype == "boundary_types":
        draw.rectangle([cx - 200, cy - 200, cx + 200, cy + 200], outline=(234, 179, 8), width=3)
        draw.text((cx - 160, cy - 140), "TYPES OF BOUNDARY", fill=(250, 204, 21), font=font_sub_title)
        draw.text((cx - 170, cy - 40), "• Fixed vs Movable Piston", fill=(241, 245, 249), font=font_body)
        draw.text((cx - 170, cy + 30), "• Real Wall vs Imaginary Plane", fill=(241, 245, 249), font=font_body)
        draw.text((cx - 170, cy + 100), "• Diathermic vs Adiabatic Q=0", fill=(34, 197, 94), font=font_body)

    elif gtype == "flow_equations":
        draw.rectangle([cx - 220, cy - 180, cx + 220, cy + 180], fill=(15, 23, 42), outline=(59, 130, 246), width=4)
        draw.text((cx - 180, cy - 120), "FLOW GOVERNING EQ", fill=(59, 130, 246), font=font_sub_title)
        draw.text((cx - 190, cy - 20), "m_dot = rho * A * V", fill=(250, 204, 21), font=font_sub_title)
        draw.text((cx - 190, cy + 60), "rho1 A1 V1 = rho2 A2 V2", fill=(34, 197, 94), font=font_sub_title)

    elif gtype == "phase_systems":
        draw.rectangle([cx - 200, cy - 200, cx + 200, cy + 200], outline=(148, 163, 184), width=3)
        draw.text((cx - 160, cy - 140), "PHASE CLASSIFICATION", fill=(248, 250, 252), font=font_sub_title)
        draw.text((cx - 170, cy - 40), "• Homogeneous: Single Phase", fill=(34, 197, 94), font=font_body)
        draw.text((cx - 170, cy + 40), "• Heterogeneous: Ice + Water", fill=(234, 179, 8), font=font_body)

    elif gtype == "approaches":
        draw.rectangle([cx - 220, cy - 180, cx + 220, cy + 180], outline=(168, 85, 247), width=4)
        draw.text((cx - 190, cy - 120), "THERMO APPROACHES", fill=(168, 85, 247), font=font_sub_title)
        draw.text((cx - 190, cy - 20), "Macroscopic: P, V, T Overall", fill=(241, 245, 249), font=font_body)
        draw.text((cx - 190, cy + 60), "Microscopic: Molecular Motion", fill=(250, 204, 21), font=font_body)

    else:
        draw.rectangle([cx - 180, cy - 180, cx + 180, cy + 180], fill=(30, 41, 59), outline=(34, 197, 94), width=4)
        draw.text((cx - 80, cy - 30), "SYSTEM", fill=(255, 255, 255), font=font_main_title)
        draw.text((cx - 140, cy + 120), "Surroundings", fill=(148, 163, 184), font=font_sub_title)

    # 4. BOTTOM FORMULA BANNER (Bottom Reserved Zone: y=860 to y=1020)
    draw.rectangle([60, 860, 1860, 1020], fill=(15, 23, 42), outline=(34, 197, 94), width=3)
    draw.text((90, 910), f"Formula / Key Expression:  {scene_info['formula']}", fill=(250, 204, 21), font=font_formula)

    image.save(output_image_path)
    print(f"🖼️ Scene {scene_info['scene_id']} Frame Rendered: {output_image_path}")

# =========================================================
# 3. AI GUJARATI VOICE SYNTHESIS FOR SCENE SEGMENT
# =========================================================
async def generate_scene_audio(text: str, output_mp3_path: str):
    os.makedirs(os.path.dirname(os.path.abspath(output_mp3_path)), exist_ok=True)
    communicate = edge_tts.Communicate(text, "gu-IN-NiranjanNeural")
    await communicate.save(output_mp3_path)

# =========================================================
# 4. MASTER SYNCHRONIZED SCENE-BASED PIPELINE
# =========================================================
def build_master_synchronized_video():
    print("=" * 85)
    print("🎬 MASTER 11-SCENE SYNCHRONIZED VIDEO PIPELINE")
    print("   (Preserves 100% Narration Depth + Zero Text Overlap + Perfect Sync)")
    print("=" * 85)

    os.makedirs("assets/audio/master_scenes", exist_ok=True)
    os.makedirs("assets/videos", exist_ok=True)

    t0_master = time.time()
    scene_video_clips = []

    for idx, scene in enumerate(MASTER_11_SCENES, 1):
        scene_id = scene["scene_id"]
        frame_img_path = f"assets/audio/master_scenes/scene_{scene_id}_frame.png"
        scene_audio_path = f"assets/audio/master_scenes/scene_{scene_id}_speech.mp3"
        scene_video_path = f"assets/audio/master_scenes/scene_{scene_id}_video.mp4"

        print(f"\n--- Processing Scene {scene_id} / {len(MASTER_11_SCENES)}: {scene['title']} ---")

        # 1. Render Scene Frame Image
        render_scene_frame(scene, frame_img_path)

        # 2. Synthesize Gujarati AI Audio Segment
        print(f"🎙️ Synthesizing Gujarati Audio Segment for Scene {scene_id}...")
        asyncio.run(generate_scene_audio(scene["narration"], scene_audio_path))

        # 3. Calculate Exact Audio Duration
        audio_clip = AudioFileClip(scene_audio_path)
        segment_duration = audio_clip.duration
        print(f"⏱️ Audio Duration for Scene {scene_id}: {segment_duration:.2f} seconds")

        # 4. Create Synchronized Visual Video Clip matching exact Audio Segment Duration
        image_clip = ImageClip(frame_img_path).with_duration(segment_duration)
        scene_video = image_clip.with_audio(audio_clip)

        # 5. Write Scene Video Clip
        scene_video.write_videofile(
            scene_video_path,
            fps=24,
            codec="libx264",
            audio_codec="aac",
            ffmpeg_params=["-pix_fmt", "yuv420p"],
            threads=4,
            logger=None
        )

        audio_clip.close()
        image_clip.close()
        scene_video.close()

        scene_video_clips.append(scene_video_path)

    # =========================================================
    # FAST FFMPEG CONCATENATION OF ALL 11 SYNCHRONIZED SCENES
    # =========================================================
    print("\n" + "=" * 85)
    print("⚡ Fast FFmpeg Concat of All 11 Synchronized Master Scenes...")
    print("=" * 85)

    concat_txt = "assets/audio/master_scenes/concat_list.txt"
    with open(concat_txt, "w", encoding="utf-8") as f:
        for p in scene_video_clips:
            abs_p = os.path.abspath(p).replace("\\", "/")
            f.write(f"file '{abs_p}'\n")

    master_video_path = "assets/videos/thermo_01_final.mp4"
    master_lesson_path = "assets/videos/thermo_01_master_lesson.mp4"

    cmd = [
        "ffmpeg", "-y",
        "-f", "concat",
        "-safe", "0",
        "-i", concat_txt,
        "-c", "copy",
        master_lesson_path
    ]

    res = subprocess.run(cmd, capture_output=True, text=True)

    if res.returncode == 0 and os.path.exists(master_lesson_path):
        size_mb = os.path.getsize(master_lesson_path) / (1024 * 1024)
        try:
            import shutil
            shutil.copy(master_lesson_path, master_video_path)
        except Exception as err:
            print(f"⚠️ Copy notice: {err}")

        # Get total duration using ffprobe
        probe_res = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "default=noprint_wrappers=1:nokey=1", master_lesson_path], capture_output=True, text=True)
        total_duration = float(probe_res.stdout.strip()) if probe_res.stdout.strip() else 0.0

        t_elapsed = time.time() - t0_master

        print("=" * 85)
        print("🎉 MASTER 11-SCENE SYNCHRONIZED VIDEO LESSON CREATED & VERIFIED!")
        print("=" * 85)
        print(f"• Total Master Lesson Duration: {total_duration:.2f} seconds ({total_duration/60:.2f} minutes)")
        print(f"• Total Pipeline Execution Time: {t_elapsed:.2f} seconds ({t_elapsed/60:.2f} minutes)")
        print(f"• Output File Size:              {size_mb:.2f} MB")
        print(f"• Video Format:                 1080p @ 24 FPS (H.264 / yuv420p / AAC)")
        print(f"• Total Scenes Rendered:         {len(MASTER_11_SCENES)} Scenes")
        print(f"• Master Video Path:            {master_video_path}")
        print("=" * 85)
    else:
        print(f"❌ Master Concat failed: {res.stderr}")

if __name__ == "__main__":
    build_master_synchronized_video()
