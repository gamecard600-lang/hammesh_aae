import os
import sys
import json
import time
import asyncio
import subprocess
from manim import *
import edge_tts

# =========================================================
# SUBJECT 1: THERMODYNAMICS - TOPICS 1 TO 10 MASTER SCRIPT
# =========================================================
SUBJECT1_MASTER_DATA = [
    {
        "topic_id": "thermo_01",
        "topic_num": 1,
        "title": "Thermodynamic Systems & Control Volume",
        "output_file": "assets/videos/video_t_thermo_01_concept.mp4",
        "scenes": [] # Handled by build_pure_manim_master_video
    },
    {
        "topic_id": "subj_1_topic_2",
        "topic_num": 2,
        "title": "Zeroth Law & Temperature",
        "output_file": "assets/videos/video_t_subj_1_topic_2_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: Why do we measure temperature?",
                "narration": "મિત્રો, આપણે ઘણી વાર કોઈ વસ્તુ ગરમ છે કે ઠંડી તે હાથથી અનુભવી શકીએ છીએ. પરંતુ માત્ર સ્પર્શથી ચોક્કસ Temperature જાણી શકાતું નથી. Mechanical Engineering માં Boiler, Engine, Furnace, Refrigeration અને Power Plant જેવી પ્રક્રિયાઓ માટે ચોક્કસ Temperature માપવું ખૂબ જરૂરી છે. Temperature એ પદાર્થની Thermal State દર્શાવતું Intensive Property છે. બે પદાર્થો વચ્ચે Heat Transfer કઈ દિશામાં થશે તે સમજવામાં Temperature મહત્વનો ભાગ ભજવે છે.",
                "scene_class": "Scene2_SystemDiagram"
            },
            {
                "scene_num": 2,
                "title": "Scene 2: Thermal Equilibrium & Zeroth Law",
                "narration": "જ્યારે બે પદાર્થો અલગ Temperature પર સંપર્કમાં આવે છે, ત્યારે સામાન્ય રીતે ઊંચા Temperature વાળા પદાર્થમાંથી નીચા Temperature વાળા પદાર્થ તરફ Heat Transfer થાય છે. સમય જતા બંનેનું Temperature સમાન થઈ શકે છે. જો બે અલગ System A અને B, ત્રીજા System C સાથે અલગ-અલગ Thermal Equilibrium માં હોય, તો A અને B પણ એકબીજા સાથે Thermal Equilibrium માં હશે. આ જ Zeroth Law of Thermodynamics છે.",
                "scene_class": "Scene7_IsolatedSystem"
            },
            {
                "scene_num": 3,
                "title": "Scene 3: Thermometers & Temperature Scales",
                "narration": "Temperature માપવા માટે વિવિધ પ્રકારના Thermometers વપરાય છે. Liquid-in-glass Thermometer માં પ્રવાહીનું Thermal Expansion થાય છે. Bimetallic Thermometer માં જુદા Thermal Expansion Coefficient ધરાવતી બે ધાતુની પટ્ટીઓ જોડેલી હોય છે. Thermocouple માં બે જુદી ધાતુઓના Junction પર Temperature Difference ના કારણે Electrical Voltage ઉત્પન્ન થાય છે. Celsius, Kelvin અને Fahrenheit જેવા Scale નો ઉપયોગ થાય છે. Kelvin એ Absolute Temperature Scale છે.",
                "scene_class": "Scene10_ExamRevision"
            },
            {
                "scene_num": 4,
                "title": "Scene 4: Conversion Formulas & Exam Traps",
                "narration": "Celsius ને Kelvin માં ફેરવવા માટે Celsius માં 273.15 ઉમેરો. Kelvin બરાબર Celsius વત્તા 273.15. 25 Degree Celsius ને Kelvin માં ફેરવીએ તો 298.15 Kelvin થાય. Fahrenheit માં ફેરવીએ તો 77 Degree Fahrenheit થાય. પરીક્ષા માટે યાદ રાખો: -40 Degree Celsius એ -40 Degree Fahrenheit ના બરાબર થાય છે! Zeroth Law Thermal Equilibrium અને Temperature Measurement નો આધાર છે.",
                "scene_class": "Scene6_MassFlowRate"
            }
        ]
    },
    {
        "topic_id": "subj_1_topic_3",
        "topic_num": 3,
        "title": "First Law - Energy & Enthalpy",
        "output_file": "assets/videos/video_t_subj_1_topic_3_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: Energy Conservation & First Law",
                "narration": "First Law of Thermodynamics ઊર્જાના સંરક્ષણનો નિયમ છે. આ નિયમ કહે છે કે Energy ને ન તો બનાવી શકાય અને ન તો નષ્ટ કરી શકાય. Energy એક સ્વરૂપમાંથી બીજા સ્વરૂપમાં રૂપાંતરિત થઈ શકે છે. પિસ્ટન-સિલિન્ડરમાં ગેસને Heat આપીએ ત્યારે આ Energy નો એક ભાગ ગેસની Internal Energy વધારવામાં અને બીજો ભાગ Piston ને ખસેડીને Work કરવામાં ઉપયોગી થાય છે. અટલે આપેલી Heat અને System દ્વારા થયેલા Work વચ્ચે Energy Balance હોવું જોઈએ.",
                "scene_class": "Scene4_ClosedSystem"
            },
            {
                "scene_num": 2,
                "title": "Scene 2: Heat, Work & Internal Energy",
                "narration": "Heat અને Work બંને Energy Transfer ના સ્વરૂપો છે. Heat Transfer Temperature Difference ના કારણે થાય છે. Closed System માટે First Law નું સરળ સ્વરૂપ છે: Q માઇનસ W બરાબર Delta U. અહીં Q એટલે System ને આપવામાં આવેલી Net Heat, W એટલે System દ્વારા કરવામાં આવેલ Net Work અને Delta U એટલે Internal Energy માં ફેરફાર. Ideal Gas માટે Internal Energy માત્ર Temperature પર આધાર રાખે છે.",
                "scene_class": "Scene4_ClosedSystem"
            },
            {
                "scene_num": 3,
                "title": "Scene 3: Enthalpy & SFEE Equation",
                "narration": "હવે Enthalpy સમજીએ. Flowing Fluid ના વિશ્લેષણમાં Enthalpy ખૂબ ઉપયોગી Property છે. Enthalpy ને H વડે દર્શાવીએ છીએ અને તેનું સૂત્ર છે: H બરાબર U વત્તા PV. Specific Enthalpy માટે h બરાબર u વત્તા p ગુણ્યા v. Open System માટે Steady Flow Energy Equation એટલે SFEE વપરાય છે. Inlet પર રહેલી કુલ Energy, Outlet પર રહેલી Energy અને Heat તથા Work Transfer વચ્ચે સંતુલન જળવાય છે.",
                "scene_class": "Scene6_MassFlowRate"
            },
            {
                "scene_num": 4,
                "title": "Scene 4: Applications of SFEE & Numerical",
                "narration": "Nozzle માં Enthalpy નો ઘટાડો Velocity વધારવામાં રૂપાંતરિત થાય છે. Turbine માં Fluid ની Enthalpy ઘટે છે અને તેમાંથી Shaft Work મળે છે. Compressor માં Fluid ની Enthalpy વધે છે અને બહારથી Work આપવું પડે છે. એક સરળ Numerical જોઈએ: એક Closed System ને 500 Kilojoule Heat આપવામાં આવે છે. System 200 Kilojoule Work કરે છે. Internal Energy માં ફેરફાર Delta U બરાબર 500 માઇનસ 200, અટલે Delta U બરાબર 300 Kilojoule થાય છે!",
                "scene_class": "Scene10_ExamRevision"
            }
        ]
    },
    {
        "topic_id": "subj_1_topic_4",
        "topic_num": 4,
        "title": "Kelvin-Planck & Clausius Statements",
        "output_file": "assets/videos/video_t_subj_1_topic_4_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: Second Law & Kelvin-Planck Statement",
                "narration": "First Law આપણને કહે છે કે Energy નું કુલ પ્રમાણ જળવાય છે. પરંતુ દરેક Energy Conversion શક્ય છે કે નહીં તે First Law એકલું નક્કી કરી શકતું નથી. Kelvin-Planck Statement મુજબ, એક જ Thermal Reservoir માંથી Heat લઈને તેને સંપૂર્ણપણે Work માં ફેરવતું cyclic Heat Engine બનાવવું અશક્ય છે. Heat Engine ને Hot Source માંથી Heat મળે છે, તેનો એક ભાગ Work માં રૂપાંતરિત થાય છે અને બાકીનો ભાગ Cold Sink માં છોડવો પડે છે. આથી કોઈપણ વાસ્તવિક cyclic Heat Engine ની Thermal Efficiency 100 ટકા કરતાં ઓછી હોય છે.",
                "scene_class": "Scene1_OpeningHook"
            },
            {
                "scene_num": 2,
                "title": "Scene 2: Clausius Statement, Equivalence & PMM-2",
                "narration": "Clausius Statement મુજબ, કોઈ બાહ્ય Work Input વગર Heat ને નીચા Temperature વાળા Reservoir માંથી ઊંચા Temperature વાળા Reservoir તરફ મોકલવું અશક્ય છે. Refrigerator માં આપણે ઠંડા ભાગમાંથી Heat બહારના ગરમ વાતાવરણમાં મોકલીએ છીએ, આ માટે Compressor ને Electrical Work આપવું પડે છે. Kelvin-Planck અને Clausius Statements Second Law ના પરસ્પર સમકક્ષ Statements છે. PMM-2 એટલે Perpetual Motion Machine of Second Kind, જે Second Law નું ઉલ્લંઘન કરે છે અને આવી Machine શક્ય નથી.",
                "scene_class": "Scene7_IsolatedSystem"
            }
        ]
    },
    {
        "topic_id": "subj_1_topic_5",
        "topic_num": 5,
        "title": "Entropy & Clausius Inequality",
        "output_file": "assets/videos/video_t_subj_1_topic_5_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: Physical Meaning of Entropy & Reversibility",
                "narration": "Entropy Thermodynamics ની ખૂબ મહત્વપૂર્ણ Property છે. તે Energy ની માત્રા નહીં, પરંતુ Energy ના વિતરણ અને પ્રક્રિયાની દિશા સમજવામાં મદદ કરે છે. ગરમ ગેસ અને ઠંડા ગેસને ભેગા કરીએ તો તેઓ આપમેળે મૂળ સ્થિતિમાં જતા નથી. આવા સ્વયંભૂ Irreversible Process માં Isolated System ની કુલ Entropy વધે છે. Reversible Process એ આદર્શ પ્રક્રિયા છે જેને System અને Surroundings બંનેમાં કોઈ Net Change કર્યા વગર પાછી ફેરવી શકાય.",
                "scene_class": "Scene8_Approaches"
            },
            {
                "scene_num": 2,
                "title": "Scene 2: Clausius Inequality & Ideal Gas Entropy",
                "narration": "Reversible Process માટે dS બરાબર Delta Q reversible ભાગ્યા T. Clausius Inequality મુજબ કોઈપણ cyclic process માટે સમગ્ર Cycle દરમિયાન Integral Delta Q by T શૂન્ય કરતાં ઓછું અથવા બરાબર શૂન્ય હોય છે. Reversible Cycle માટે આ મૂલ્ય શૂન્ય થાય છે. Isolated System માટે Delta S greater than or equal to zero. Ideal Gas માટે Delta s બરાબર Cv ln(T2/T1) + R ln(v2/v1) અથવા Cp ln(T2/T1) - R ln(P2/P1) થાય છે.",
                "scene_class": "Scene10_ExamRevision"
            }
        ]
    },
    {
        "topic_id": "subj_1_topic_6",
        "topic_num": 6,
        "title": "Properties, Process & State",
        "output_file": "assets/videos/video_t_subj_1_topic_6_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: State, Process, Cycle & Equilibrium",
                "narration": "Thermodynamic State એટલે કોઈ ચોક્કસ સમયે System ની સ્થિતિ, જે તેની Properties દ્વારા દર્શાવી શકાય છે. એક State માંથી બીજી State માં જવાની પ્રક્રિયાને Process અને તેના માર્ગને Path કહે છે. જ્યારે System અનેક Processes પછી પોતાની Initial State પર પાછું આવે છે ત્યારે તેને Cycle કહેવાય છે. Thermodynamic Equilibrium માટે Thermal, Mechanical અને Chemical Equilibrium જરૂરી છે. Quasi-static Process ખૂબ ધીમે ધીમે થાય છે જેથી System દરેક ક્ષણે Equilibrium માં રહે.",
                "scene_class": "Scene2_SystemDiagram"
            },
            {
                "scene_num": 2,
                "title": "Scene 2: Isobaric, Isochoric, Isothermal & Polytropic Processes",
                "narration": "Isobaric Process માં Pressure સ્થિર રહે છે. Isochoric Process માં Volume સ્થિર રહે છે અને Boundary Work શૂન્ય થાય છે. Isothermal Process માં Temperature સ્થિર રહે છે અને Ideal Gas માટે Internal Energy Change શૂન્ય હોય છે. Adiabatic Process માં Heat Transfer શૂન્ય હોય છે (Q = 0). Polytropic Process માટે PV ની n ઘાત બરાબર Constant. P-V Diagram પર આ દરેક Process નો આકાર અલગ હોય છે.",
                "scene_class": "Scene3_BoundaryTypes"
            }
        ]
    },
    {
        "topic_id": "subj_1_topic_7",
        "topic_num": 7,
        "title": "Pure Substances & Ideal/Real Gases",
        "output_file": "assets/videos/video_t_subj_1_topic_7_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: Pure Substance, Phase Change & Dryness Fraction",
                "narration": "Pure Substance એટલે એવો પદાર્થ જેની Chemical Composition સમગ્ર System માં સમાન હોય. Boiling Point પર આવ્યા પછી Phase Change થાય છે. Saturated Liquid અને Saturated Vapor ના મિશ્રણને Wet Steam કહેવાય છે. Dryness Fraction x બરાબર Dry Saturated Vapor નો Mass ભાગ્યા કુલ Wet Steam નો Mass. Saturated Vapor ને વધુ ગરમ કરીએ તો Superheated Vapor મળે છે.",
                "scene_class": "Scene9_PhaseSystems"
            },
            {
                "scene_num": 2,
                "title": "Scene 2: Ideal Gas Equation & Real Gas Compressibility",
                "narration": "Ideal Gas Equation છે: PV બરાબર mRT અથવા Pv બરાબર RT. Boyle's Law (T=C), Charles' Law (P=C) અને Gay-Lussac's Law (V=C) ગેસના નિયમો દર્શાવે છે. Real Gas ના વર્તન માટે Compressibility Factor Z વપરાય છે, જ્યાં Z બરાબર PV ભાગ્યા mRT. Ideal Gas માટે Z બરાબર એક હોય છે, જ્યારે Real Gas માટે Z એકથી અલગ હોઈ શકે છે.",
                "scene_class": "Scene6_MassFlowRate"
            }
        ]
    },
    {
        "topic_id": "subj_1_topic_8",
        "topic_num": 8,
        "title": "Second Law: Heat Engines & COP",
        "output_file": "assets/videos/video_t_subj_1_topic_8_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: Heat Engine, Refrigerator & Heat Pump",
                "narration": "Heat Engine Thermal Energy ને Mechanical Work માં ફેરવે છે. Thermal Efficiency બરાબર Net Work ભાગ્યા Heat Input, એટલે એક માઇનસ QL ભાગ્યા QH. Refrigerator ઠંડા વિસ્તારમાંથી Heat બહાર ફેંકે છે અને તેના માટે Work Input આપવું પડે છે. Heat Pump પણ એ જ નિયમ પર કામ કરે છે પરંતુ તેનો હેતુ ગરમ રૂમમાં Heat પહોંચાડવાનો છે.",
                "scene_class": "Scene5_OpenSystem"
            },
            {
                "scene_num": 2,
                "title": "Scene 2: COP Relations & Numerical",
                "narration": "COP Refrigerator બરાબર QL ભાગ્યા Wnet. COP Heat Pump બરાબર QH ભાગ્યા Wnet. અગત્યનો સંબંધ: COP Heat Pump બરાબર COP Refrigerator વત્તા એક! એક Numerical જોઈએ: Heat Engine ને 1000 Kilojoule Heat મળે છે અને 600 Kilojoule Heat નકામી ફેંકે છે. Net Work બરાબર 1000 માઇનસ 600 એટલે 400 Kilojoule, અને Efficiency 400 ભાગ્યા 1000 એટલે 40 ટકા થાય છે!",
                "scene_class": "Scene10_ExamRevision"
            }
        ]
    },
    {
        "topic_id": "subj_1_topic_9",
        "topic_num": 9,
        "title": "Carnot Cycle & Reversibility",
        "output_file": "assets/videos/video_t_subj_1_topic_9_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: Carnot Four Processes & T-S Diagram",
                "narration": "Carnot Cycle એ આદર્શ Reversible Cycle છે જે બે Thermal Reservoir વચ્ચે કાર્ય કરે છે. તેમાં ચાર Processes હોય છે: બે Isothermal અને બે Reversible Adiabatic Processes. T-S Diagram માં Isothermal Processes આડી રેખાઓ અને Reversible Adiabatic Processes ઊભી રેખાઓ તરીકે દેખાય છે.",
                "scene_class": "Scene3_BoundaryTypes"
            },
            {
                "scene_num": 2,
                "title": "Scene 2: Carnot Efficiency & Theorem",
                "narration": "Carnot Engine ની Efficiency નો નિયમ: Eta Carnot બરાબર એક માઇનસ TL ભાગ્યા TH. Temperature હંમેશા Kelvin માં હોવું જોઈએ. Carnot Theorem મુજબ સમાન બે Reservoir વચ્ચે કોઈપણ Engine ની Efficiency Reversible Engine કરતાં વધુ હોઈ શકતી નથી. સમાન Reservoirs વચ્ચે બધા Reversible Engines ની Efficiency સમાન રહે છે.",
                "scene_class": "Scene10_ExamRevision"
            }
        ]
    },
    {
        "topic_id": "subj_1_topic_10",
        "topic_num": 10,
        "title": "Rankine, Brayton & Vapor Compression Cycles",
        "output_file": "assets/videos/video_t_subj_1_topic_10_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: Rankine Cycle (Steam Power Plant)",
                "narration": "Rankine Cycle Steam Power Plant નો આદર્શ Cycle છે. તેના ચાર મુખ્ય Components છે: Pump, Boiler, Turbine અને Condenser. Pump દબાણ વધારે છે, Boiler વરાળ બનાવે છે, Turbine માં વરાળ expand થઈ Work આપે છે અને Condenser વરાળને ઠંડી કરી પાણી બનાવે છે. Rankine Efficiency બરાબર Turbine Work માઇનસ Pump Work, ભાગ્યા Boiler Heat Input.",
                "scene_class": "Scene1_OpeningHook"
            },
            {
                "scene_num": 2,
                "title": "Scene 2: Brayton & Vapor Compression Cycles",
                "narration": "Brayton Cycle Gas Turbine Power Plant નો Cycle છે. તેના ત્રણ Components છે: Compressor, Combustion Chamber અને Turbine. Ideal Brayton Efficiency બરાબર એક માઇનસ એક ભાગ્યા rp ની gamma માઇનસ એક બાય gamma ઘાત. Vapor Compression Cycle Refrigerator અને AC માં વપરાય છે. તેના 4 Components: Compressor, Condenser, Expansion Valve (Throttling) અને Evaporator. COP Refrigerator બરાબર (h1 - h4) / (h2 - h1) થાય છે!",
                "scene_class": "Scene5_OpenSystem"
            }
        ]
    }
]

# =========================================================
# BUILD ENGINE FOR SUBJECT 1 TOPICS
# =========================================================
async def generate_audio_file(text: str, mp3_path: str):
    os.makedirs(os.path.dirname(os.path.abspath(mp3_path)), exist_ok=True)
    c = edge_tts.Communicate(text, "gu-IN-NiranjanNeural")
    await c.save(mp3_path)

def build_subject1_topics():
    print("=" * 80)
    print("🚀 GENERATING SUBJECT 01 (THERMODYNAMICS) - TOPICS 1 TO 10 MASTER VIDEOS")
    print("=" * 80)

    os.makedirs("assets/audio/subj1_scenes", exist_ok=True)
    os.makedirs("assets/videos", exist_ok=True)

    script_file = "tools/render_pure_manim_animations.py"

    for tdata in SUBJECT1_MASTER_DATA:
        t_id = tdata["topic_id"]
        t_title = tdata["title"]
        out_mp4 = tdata["output_file"]

        print(f"\n========================================================================")
        print(f"🎬 RENDERING SUBJECT 1 TOPIC {tdata['topic_num']}: {t_title} ({t_id})")
        print(f"========================================================================")

        # For Topic 1 (thermo_01), run full 11-scene master pipeline
        if t_id == "thermo_01":
            cmd = ["python", "-c", "import tools.render_pure_manim_animations as r; r.build_pure_manim_master_video()"]
            subprocess.run(cmd, check=True)
            continue

        scene_mp4_files = []

        for s in tdata["scenes"]:
            s_num = s["scene_num"]
            s_title = s["title"]
            s_narration = s["narration"]
            s_class = s["scene_class"]

            audio_file = f"assets/audio/subj1_scenes/{t_id}_s{s_num}_audio.mp3"
            scene_mp4 = f"assets/audio/subj1_scenes/{t_id}_s{s_num}_video.mp4"

            # 1. Synthesize Edge-TTS Gujarati Voiceover
            asyncio.run(generate_audio_file(s_narration, audio_file))

            # Get exact audio duration
            probe_res = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "default=noprint_wrappers=1:nokey=1", audio_file], capture_output=True, text=True)
            audio_dur = float(probe_res.stdout.strip()) if probe_res.stdout.strip() else 20.0

            # 2. Render Manim Animation Scene
            manim_cmd = ["manim", "-qh", "--fps", "30", script_file, s_class]
            subprocess.run(manim_cmd, check=True, capture_output=True)

            rendered_file = os.path.join("media", "videos", "render_pure_manim_animations", "1080p30", f"{s_class}.mp4")

            # 3. Fast FFmpeg Direct Audio-Visual Muxing
            ffmpeg_cmd = [
                "ffmpeg", "-y",
                "-stream_loop", "-1",
                "-i", rendered_file,
                "-i", audio_file,
                "-c:v", "libx264",
                "-pix_fmt", "yuv420p",
                "-c:a", "aac",
                "-b:a", "192k",
                "-t", str(audio_dur),
                scene_mp4
            ]
            subprocess.run(ffmpeg_cmd, check=True, capture_output=True)
            scene_mp4_files.append(scene_mp4)

        # 4. Fast FFmpeg Concat All Scenes into Master Topic MP4
        concat_txt = f"assets/audio/subj1_scenes/{t_id}_concat.txt"
        with open(concat_txt, "w", encoding="utf-8") as f:
            for p in scene_mp4_files:
                abs_p = os.path.abspath(p).replace("\\", "/")
                f.write(f"file '{abs_p}'\n")

        concat_cmd = [
            "ffmpeg", "-y",
            "-f", "concat",
            "-safe", "0",
            "-i", concat_txt,
            "-c", "copy",
            out_mp4
        ]
        subprocess.run(concat_cmd, check=True, capture_output=True)

        # Get final duration and file size
        probe_res = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "default=noprint_wrappers=1:nokey=1", out_mp4], capture_output=True, text=True)
        total_dur = float(probe_res.stdout.strip()) if probe_res.stdout.strip() else 0.0
        size_mb = os.path.getsize(out_mp4) / (1024 * 1024)

        print(f"✅ Topic {t_id} Master Video Verified ({total_dur:.1f}s / {total_dur/60:.2f} mins, {size_mb:.2f} MB) -> {out_mp4}")

    print("\n" + "=" * 80)
    print("🎉 ALL 10 TOPICS OF SUBJECT 01 (THERMODYNAMICS) FULLY RENDERED & VERIFIED!")
    print("=" * 80)

if __name__ == "__main__":
    build_subject1_topics()
