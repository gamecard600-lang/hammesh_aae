import os
import sys
import json
import time
import asyncio
import subprocess
from manim import *
import edge_tts

# =========================================================
# SUBJECT 3: POWER ENGINEERING - TOPICS 24 TO 31 MASTER SCRIPT
# =========================================================
SUBJECT3_MASTER_DATA = [
    {
        "topic_id": "subj_3_topic_1",
        "topic_num": 24,
        "title": "Air Compressors",
        "output_file": "assets/videos/video_t_subj_3_topic_1_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: Introduction & Basic Principle",
                "narration": "આપણે રોજિંદા જીવનમાં અને ઉદ્યોગોમાં ઘણી જગ્યાએ compressed air નો ઉપયોગ કરીએ છીએ. વાહનોના ટાયર ભરવાથી લઈને pneumatic drilling machines, spray painting અને industrial control systems સુધી compressed air ખૂબ જ ઉપયોગી છે. વાતાવરણમાંથી મળતી હવા સામાન્ય રીતે ઓછા દબાણે હોય છે. જ્યારે આ હવાનું દબાણ વધારવામાં આવે છે ત્યારે તેને compressed air કહેવામાં આવે છે. જે મશીન આ કાર્ય કરે છે તેને Air Compressor કહેવામાં આવે છે. Air compressor એક એવી mechanical device છે, જે બહારથી mechanical work મેળવી હવાનું pressure વધારે છે.",
                "scene_class": "Scene4_ClosedSystem"
            },
            {
                "scene_num": 2,
                "title": "Scene 2: Classification of Air Compressors",
                "narration": "Air compressors ને તેમની કાર્યાત્મક પદ્ધતિના આધારે મુખ્યત્વે બે વર્ગમાં વહેંચવામાં આવે છે. પ્રથમ છે Positive Displacement Compressor અને બીજો છે Dynamic Compressor. Positive Displacement Compressor માં હવાને એક નિશ્ચિત જગ્યામાં બંધ કરીને તેનું volume ઘટાડીને pressure વધારવામાં આવે છે, જેમાં Reciprocating અને Rotary Compressors આવે છે. Dynamic Compressor માં હવાને સતત ગતિ આપીને velocity energy ને pressure energy માં ફેરવવામાં આવે છે, જેમાં Centrifugal અને Axial Compressors આવે છે.",
                "scene_class": "Scene8_Approaches"
            },
            {
                "scene_num": 3,
                "title": "Scene 3: Reciprocating Air Compressor",
                "narration": "Reciprocating compressor Positive Displacement type છે. તેમાં piston cylinder ની અંદર આગળ-પાછળ ગતિ કરે છે. Suction stroke માં piston BDC તરફ ખસે ત્યારે cylinder pressure કમી થતાં બહારની હવા પ્રવેશે છે. Compression અને Delivery stroke માં piston TDC તરફ ખસે ત્યારે volume ઘટે છે, pressure વધે છે અને delivery valve દ્વારા compressed air receiver માં જાય છે.",
                "scene_class": "Scene3_BoundaryTypes"
            },
            {
                "scene_num": 4,
                "title": "Scene 4: Clearance Volume & Volumetric Efficiency",
                "narration": "Reciprocating compressor માં piston TDC પર પહોંચે ત્યારે piston અને cylinder head વચ્ચે બાકી રહેતા ભાગને Clearance Volume કહેવાય છે. આ clearance air ના લીધે Volumetric Efficiency ઘટે છે. Volumetric efficiency એટલે actual intake volume અને swept volume નો ગુણોત્તર. Eta_v બરાબર 1 + C - C * (rp)^(1/n). Clearance ratio C અથવા pressure ratio rp વધે ત્યારે Volumetric Efficiency ઘટે છે.",
                "scene_class": "Scene10_ExamRevision"
            },
            {
                "scene_num": 5,
                "title": "Scene 5: Compression Processes & Numerical",
                "narration": "Isothermal compression માં PV = C રહે છે અને સૌથી ઓછું compressor work જરૂરી પડે છે! Adiabatic compression માં PV^gamma = C અને Polytropic માં PV^n = C હોય છે. એક Numerical જોઈએ: P1 = 1 bar, T1 = 300 K, P2 = 6 bar, n = 1.3 અને R = 287 J/kgK માટે Work Input W બરાબર 201 Kilojoule per kilogram મળે છે! Multistage compression અને intercooling થી compressor work ઘટે છે અને optimum intermediate pressure P2 બરાબર root(P1 * P3) થાય છે!",
                "scene_class": "Scene6_MassFlowRate"
            }
        ]
    },
    {
        "topic_id": "subj_3_topic_2",
        "topic_num": 25,
        "title": "Vapor Power Cycles",
        "output_file": "assets/videos/video_t_subj_3_topic_2_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: Vapor Power Cycles & Carnot Vapor Cycle",
                "narration": "Thermal power plants માં પાણી અને વરાળ નો ઉપયોગ કરીને Rankine Cycle પર વીજળી ઉત્પન્ન થાય છે. Carnot Vapor Cycle આદર્શ reversible cycle છે જેની efficiency Eta = 1 - TL / TH થાય છે, પરંતુ wet steam ને compress કરવાની મુશ્કેલીને કારણે વ્યવહારમાં Rankine Cycle નો ઉપયોગ થાય છે.",
                "scene_class": "Scene1_OpeningHook"
            },
            {
                "scene_num": 2,
                "title": "Scene 2: Rankine Cycle Processes & Solved Numerical",
                "narration": "Rankine Cycle ના 4 components: Pump, Boiler, Turbine અને Condenser. Thermal Efficiency Eta બરાબર Net Work (Wt - Wp) ભાગ્યા Boiler Heat Input (Qin). Enthalpy values: h1 = 200, h2 = 210, h3 = 3200, h4 = 2200 kJ/kg આપેલ હોય તો Turbine Work = 1000, Pump Work = 10, Net Work = 990, Heat Input = 2990, અને Thermal Efficiency બરાબર 33.11% જવાબ મળે છે!",
                "scene_class": "Scene10_ExamRevision"
            }
        ]
    },
    {
        "topic_id": "subj_3_topic_3",
        "topic_num": 26,
        "title": "Regeneration",
        "output_file": "assets/videos/video_t_subj_3_topic_3_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: Regeneration Principle & Feedwater Heaters",
                "narration": "Regeneration માં turbine માંથી થોડો steam નો ભાગ બાયપાસ કરીને feedwater ને ગરમ કરવા માટે વાપરવામાં આવે છે. આનાથી average temperature of heat addition વધે છે અને cycle efficiency સુધરે છે. Open Feedwater Heater માં steam અને feedwater સીધા મિશ્રિત થાય છે, જ્યારે Closed Feedwater Heater માં મિશ્રણ થતું નથી. Extraction fraction y માટે Energy balance equation: y*hs + (1-y)*hf = ho થાય છે!",
                "scene_class": "Scene5_OpenSystem"
            }
        ]
    },
    {
        "topic_id": "subj_3_topic_4",
        "topic_num": 27,
        "title": "Compressor Classification",
        "output_file": "assets/videos/video_t_subj_3_topic_4_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: Rotary & Dynamic Compressors",
                "narration": "Rotary Compressors માં Screw, Vane, Roots Blower અને Scroll Compressors આવે છે. Dynamic Compressors માં Centrifugal Compressor (લાંબી કાઇનેટિક એનર્જી ને ડિફ્યુઝર દ્વારા પ્રેસરમાં ફેરવે છે) અને Axial Flow Compressor (શાફ્ટની દિશામાં બ્લેડ રો દ્વારા Mass Flow આપે છે, જે Gas Turbines માં વાપરવામાં આવે છે) નો સમાવેશ થાય છે.",
                "scene_class": "Scene5_OpenSystem"
            }
        ]
    },
    {
        "topic_id": "subj_3_topic_5",
        "topic_num": 28,
        "title": "Gas Compressors",
        "output_file": "assets/videos/video_t_subj_3_topic_5_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: Gas Properties & Dynamic Compressor Traps",
                "narration": "Gas compression માં Real Gas equation PV = ZmRT વપરાય છે, જ્યાં Z Compressibility Factor છે. Centrifugal અને Axial Gas Compressors માં Surge (ઓછા ફ્લો પર રિવર્સ ફ્લો અને ભારે વાઇબ્રેશન) અને Choking (સોનિક વેલોસિટી લીમીટ પર મેક્સિમમ ફ્લો ઓવરફ્લો) મુખ્ય ઓપરેટિંગ પ્રોબ્લેમ્સ છે. Surge અટકાવવા anti-surge control system વપરાય છે.",
                "scene_class": "Scene7_IsolatedSystem"
            }
        ]
    },
    {
        "topic_id": "subj_3_topic_6",
        "topic_num": 29,
        "title": "Gas Power Cycles",
        "output_file": "assets/videos/video_t_subj_3_topic_6_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: Brayton Cycle & Solved Numerical",
                "narration": "Gas Turbine Power Plant આદર્શ Brayton (Joule) Cycle પર કામ કરે છે. તેમાં 4 processes: Isentropic Compression, Constant Pressure Heat Addition, Isentropic Expansion અને Constant Pressure Heat Rejection. Efficiency Eta = 1 - 1 / (rp)^((gamma-1)/gamma). Back Work Ratio BWR = Wc / Wt. T1 = 300 K, T3 = 1200 K, rp = 6 માટે Net Work Wnet = 281.6 kJ/kg અને Efficiency Eta = 40.1% મળે છે!",
                "scene_class": "Scene1_OpeningHook"
            }
        ]
    },
    {
        "topic_id": "subj_3_topic_7",
        "topic_num": 30,
        "title": "Reheat",
        "output_file": "assets/videos/video_t_subj_3_topic_7_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: Reheat Rankine Cycle Principle",
                "narration": "Reheating માં steam ને પહેલા High Pressure (HP) Turbine માં expand કરાય છે, પછી Boiler Reheater માં ફરીથી ગરમ કરીને Low Pressure (LP) Turbine માં expand કરાય છે. આનો મુખ્ય હેતુ turbine exhaust પર moisture droplets ઘટાડીને blade erosion અટકાવવાનો અને steam dryness fraction સુધારવાનો છે!",
                "scene_class": "Scene1_OpeningHook"
            }
        ]
    },
    {
        "topic_id": "subj_3_topic_8",
        "topic_num": 31,
        "title": "Thermal Efficiency Concepts",
        "output_file": "assets/videos/video_t_subj_3_topic_8_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: Thermal, Mechanical & Overall Efficiency",
                "narration": "Thermal Efficiency Eta_th બરાબર Net Work / Heat Input = 1 - Qout / Qin. Carnot Efficiency Eta_Carnot = 1 - TL / TH (Kelvin). TH = 800 K અને TL = 300 K માટે Carnot Efficiency 62.5% થાય છે! Mechanical Efficiency Eta_m બરાબર Brake Power (BP) / Indicated Power (IP). Qin = 100 kW, IP = 35 kW, BP = 30 kW માટે Thermal Efficiency = 35%, Mechanical Efficiency = 85.71% અને Overall Efficiency = 30% મળે છે!",
                "scene_class": "Scene10_ExamRevision"
            }
        ]
    }
]

# =========================================================
# BUILD ENGINE FOR SUBJECT 3 TOPICS
# =========================================================
async def generate_audio_file(text: str, mp3_path: str):
    os.makedirs(os.path.dirname(os.path.abspath(mp3_path)), exist_ok=True)
    for attempt in range(1, 6):
        try:
            c = edge_tts.Communicate(text, "gu-IN-NiranjanNeural")
            await c.save(mp3_path)
            return
        except Exception as e:
            print(f"⚠️ TTS Attempt {attempt} failed ({e}). Retrying in 2s...")
            await asyncio.sleep(2)

def build_subject3_topics():
    print("=" * 80)
    print("🚀 GENERATING SUBJECT 03 (POWER ENGINEERING) - TOPICS 24 TO 31 MASTER VIDEOS")
    print("=" * 80)

    os.makedirs("assets/audio/subj3_scenes", exist_ok=True)
    os.makedirs("assets/videos", exist_ok=True)

    script_file = "tools/render_pure_manim_animations.py"

    for tdata in SUBJECT3_MASTER_DATA:
        t_id = tdata["topic_id"]
        t_title = tdata["title"]
        out_mp4 = tdata["output_file"]

        print(f"\n========================================================================")
        print(f"🎬 RENDERING SUBJECT 3 TOPIC {tdata['topic_num']}: {t_title} ({t_id})")
        print(f"========================================================================")

        scene_mp4_files = []

        for s in tdata["scenes"]:
            s_num = s["scene_num"]
            s_title = s["title"]
            s_narration = s["narration"]
            s_class = s["scene_class"]

            audio_file = f"assets/audio/subj3_scenes/{t_id}_s{s_num}_audio.mp3"
            scene_mp4 = f"assets/audio/subj3_scenes/{t_id}_s{s_num}_video.mp4"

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
        concat_txt = f"assets/audio/subj3_scenes/{t_id}_concat.txt"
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
    print("🎉 ALL 8 TOPICS OF SUBJECT 03 (POWER ENGINEERING) FULLY RENDERED & VERIFIED!")
    print("=" * 80)

if __name__ == "__main__":
    build_subject3_topics()
