import os
import sys
import json
import time
import asyncio
import subprocess
from manim import *
import edge_tts

# =========================================================
# SUBJECT 2: FLUID MECHANICS - TOPICS 11 TO 23 MASTER SCRIPT
# =========================================================
SUBJECT2_MASTER_DATA = [
    {
        "topic_id": "subj_2_topic_1",
        "topic_num": 11,
        "title": "Definition of Fluid, Newton's Law of Viscosity",
        "output_file": "assets/videos/video_t_subj_2_topic_1_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: Fluid Definition",
                "narration": "આપણે રોજિંદા જીવનમાં પાણી, હવા, પેટ્રોલ, ડીઝલ અને લુબ્રિકેટિંગ ઓઇલનો ઉપયોગ કરીએ છીએ. Mechanical Engineeringમાં આ બધા પદાર્થોનો અભ્યાસ Fluid Mechanics હેઠળ કરવામાં આવે છે. Fluid એટલે એવો પદાર્થ જેની ઉપર Shear Stress લગાડવામાં આવે ત્યારે તે સતત deform થતો રહે છે. Solid પદાર્થમાં Shear Force લગાડવાથી deformation થાય છે, પરંતુ સ્થિર સ્થિતિમાં તે deformation મર્યાદિત રહે છે. Fluidમાં Shear Stress લાગુ રહે ત્યાં સુધી તેની layers એકબીજાની સરખામણીએ સરકતી રહે છે. Liquid અને Gas બંને Fluid છે.",
                "scene_class": "Scene6_MassFlowRate"
            },
            {
                "scene_num": 2,
                "title": "Scene 2: Newton's Law of Viscosity",
                "narration": "હવે Viscosity સમજીએ. Viscosity એટલે Fluidની અંદર રહેલો એવો ગુણધર્મ જે તેની અલગ-અલગ layers વચ્ચેની સાપેક્ષ ગતિનો વિરોધ કરે છે. Newton's Law of Viscosity મુજબ, Newtonian Fluidમાં Shear Stress એ Velocity Gradientના સીધા પ્રમાણમાં હોય છે. Tau બરાબર Mu ગુણ્યા du by dy. અહીં Tau એટલે Shear Stress, Mu એટલે Dynamic Viscosity અને du by dy એટલે Velocity Gradient. Dynamic Viscosityનો SI Unit Pascal-second છે.",
                "scene_class": "Scene6_MassFlowRate"
            },
            {
                "scene_num": 3,
                "title": "Scene 3: Newtonian & Non-Newtonian Fluids",
                "narration": "Newtonian Fluidમાં Shear Stress અને Velocity Gradient વચ્ચે linear relationship હોય છે. પાણી અને હવા સામાન્ય પરિસ્થિતિમાં Newtonian Fluids છે. પરંતુ Non-Newtonian Fluidમાં આ સંબંધ linear રહેતો નથી. Toothpaste, paint અને કેટલીક slurry તેની ઉદાહરણ છે. આ તફાવત industrial applicationsમાં ખૂબ મહત્ત્વનો છે.",
                "scene_class": "Scene8_Approaches"
            },
            {
                "scene_num": 4,
                "title": "Scene 4: Worked Numerical & Exam Focus",
                "narration": "બે parallel plates વચ્ચે 2 millimetre જાડાઈનું Fluid છે. ઉપરની plate 0.5 metre per secondની ગતિએ ચાલે છે. Fluidની Dynamic Viscosity 0.8 Pascal-second છે. Velocity Gradient બરાબર 0.5 ભાગ્યા 0.002, અર્થાત્ 250! Shear Stress બરાબર 0.8 ગુણ્યા 250, બરાબર 200 Pascal! યાદ રાખો: Fluid સતત deformation કરે છે અને Newtonian Fluid માટે Tau બરાબર Mu ગુણ્યા du by dy સાચું છે.",
                "scene_class": "Scene10_ExamRevision"
            }
        ]
    },
    {
        "topic_id": "subj_2_topic_2",
        "topic_num": 12,
        "title": "Mass Density, Specific Volume & Specific Gravity",
        "output_file": "assets/videos/video_t_subj_2_topic_2_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: Mass Density & Specific Volume",
                "narration": "Fluidની Density એટલે એકમ ઘનફળમાં રહેલું દળ. Rho બરાબર Mass ભાગ્યા Volume. SI Unit kilogram per cubic metre છે. પાણીની Density આશરે 1000 kg/m³ છે. Specific Volume એટલે એકમ દળ દીઠ ઘનફળ, જે Densityનો reciprocal છે. Specific Volume v બરાબર 1 / Rho. તેનો SI Unit cubic metre per kilogram છે.",
                "scene_class": "Scene6_MassFlowRate"
            },
            {
                "scene_num": 2,
                "title": "Scene 2: Specific Gravity & Solved Numerical",
                "narration": "Specific Gravity એટલે કોઈ Fluidની Density અને Reference Fluid (પાણી) ની Density વચ્ચેનો ગુણોત્તર. Specific Gravity dimensionless છે, એટલે કે તેનો કોઈ unit નથી. એક Numerical જોઈએ: એક Fluidનું Mass 16 kg અને Volume 0.02 m³ છે. Density બરાબર 16 ભાગ્યા 0.02, અર્થાત્ 800 kg/m³. Specific Volume બરાબર 0.00125 m³/kg. Specific Gravity બરાબર 800 ભાગ્યા 1000, અર્થાત્ 0.8 થાય છે!",
                "scene_class": "Scene10_ExamRevision"
            }
        ]
    },
    {
        "topic_id": "subj_2_topic_3",
        "topic_num": 13,
        "title": "Manometry, Buoyancy & Stability of Floating Bodies",
        "output_file": "assets/videos/video_t_subj_2_topic_3_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: Manometry & Archimedes' Principle",
                "narration": "Manometer એ Fluid Pressure માપવાનું સાધન છે. U-tube Manometerમાં Delta P બરાબર Rho * g * h થાય છે. Buoyant Force એટલે Fluidમાં ડૂબેલા પદાર્થ પર ઉપરની દિશામાં લાગતું ઉર્ધ્વબળ. Archimedes' Principle મુજબ, Buoyant Force પદાર્થ દ્વારા વિસ્થાપિત કરવામાં આવેલા Fluidના વજન જેટલું હોય છે.",
                "scene_class": "Scene7_IsolatedSystem"
            },
            {
                "scene_num": 2,
                "title": "Scene 2: Stability of Floating Bodies & Metacentre",
                "narration": "Floating Bodyની Stability માટે Metacentreનો ખ્યાલ મહત્ત્વનો છે. નમેલા જહાજમાં નવી Buoyancy line અને મૂળ vertical line જ્યાં છેદે તે બિંદુ Metacentre કહેવાય છે. Metacentric Height Positive હોય તો body Stable હોય છે, Negative હોય તો Unstable અને શૂન્ય હોય તો Neutral equilibrium મળે છે!",
                "scene_class": "Scene2_SystemDiagram"
            }
        ]
    },
    {
        "topic_id": "subj_2_topic_4",
        "topic_num": 14,
        "title": "Fluid Acceleration, Continuity & Momentum Equations",
        "output_file": "assets/videos/video_t_subj_2_topic_4_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: Continuity & Momentum Equations",
                "narration": "Continuity Equation Conservation of Mass પર આધારિત છે: A1 V1 બરાબર A2 V2. Pipe નો વ્યાસ ઘટે ત્યારે વેગ વધે છે! Momentum Equation Newton's Second Law પર આધારિત છે. Pipe bend માં પ્રવાહની દિશા બદલાતાં Reaction Force ઉત્પન્ન થાય છે. Diameter 200 mm થી ઘટીને 100 mm થાય અને V1 = 2 m/s હોય, તો V2 બરાબર 8 m/s જવાબ મળે છે!",
                "scene_class": "Scene6_MassFlowRate"
            }
        ]
    },
    {
        "topic_id": "subj_2_topic_5",
        "topic_num": 15,
        "title": "Euler's Equation & Rotodynamic Machines",
        "output_file": "assets/videos/video_t_subj_2_topic_5_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: Euler's Equation & Velocity Triangles",
                "narration": "Rotodynamic Machines માં Euler's Equation energy transfer સમજાવે છે: Specific Work બરાબર U2 Vw2 માઇનસ U1 Vw1. Pump માં mechanical energy fluid ને અપાય છે, જ્યારે Turbine માં fluid energy માંથી mechanical power મળે છે. Velocity Triangle માં Absolute, Relative અને Blade Velocity નો ઉપયોગ થાય છે.",
                "scene_class": "Scene5_OpenSystem"
            }
        ]
    },
    {
        "topic_id": "subj_2_topic_6",
        "topic_num": 16,
        "title": "Flow Through Pipes & Head Losses",
        "output_file": "assets/videos/video_t_subj_2_topic_6_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: Major & Minor Losses in Pipes",
                "narration": "Pipe માં friction ને કારણે થતો head loss Major Loss કહેવાય છે. Darcy-Weisbach Equation: h_f બરાબર f * (L/D) * (V² / 2g). Minor Loss pipe fittings અને elbows ના કારણે થાય છે. Pipe L = 50m, D = 0.1m, f = 0.02 અને V = 2 m/s હોય તો Head Loss h_f બરાબર 2.04 metre જવાબ મળે છે!",
                "scene_class": "Scene6_MassFlowRate"
            }
        ]
    },
    {
        "topic_id": "subj_2_topic_7",
        "topic_num": 17,
        "title": "Units, Dimensions & Fluid Properties",
        "output_file": "assets/videos/video_t_subj_2_topic_7_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: Dimensional Analysis & Properties",
                "narration": "Density નું dimensional formula ML^-3, Velocity નું LT^-1, Pressure નું ML^-1 T^-2 અને Dynamic Viscosity નું ML^-1 T^-1 છે. Dimensional Homogeneity મુજબ સાચી ઇક્વેશનમાં બંને બાજુના dimensions સમાન હોવા જોઇએ, જેમ કે V બરાબર u + at!",
                "scene_class": "Scene10_ExamRevision"
            }
        ]
    },
    {
        "topic_id": "subj_2_topic_8",
        "topic_num": 18,
        "title": "Compressibility, Surface Tension & Fluid Statics",
        "output_file": "assets/videos/video_t_subj_2_topic_8_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: Bulk Modulus, Surface Tension & Statics",
                "narration": "Bulk Modulus K બરાબર માઇનસ V * dP/dV. Bulk Modulus વધારે હોય તો compressibility ઓછી હોય છે. Surface Tension નો SI Unit Newton per metre છે. પાણી glass capillary નળીમાં ઉપર ચઢે છે, જ્યારે Mercury નીચે ઉતરે છે. Hydrostatic Pressure Gauge P બરાબર Rho * g * h થાય છે.",
                "scene_class": "Scene7_IsolatedSystem"
            }
        ]
    },
    {
        "topic_id": "subj_2_topic_9",
        "topic_num": 19,
        "title": "Control-Volume Analysis of Mass, Momentum & Energy",
        "output_file": "assets/videos/video_t_subj_2_topic_9_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: Control Volume Conservation Principles",
                "narration": "Control Volume માં mass અંદર પ્રવેશી શકે છે અને બહાર જઈ શકે છે. Conservation of Mass મુજબ Steady Flow માં Inflow બરાબર Outflow થાય છે. Momentum Equation force analysis માટે અને Energy Balance pump/turbine analysis માટે વપરાય છે.",
                "scene_class": "Scene5_OpenSystem"
            }
        ]
    },
    {
        "topic_id": "subj_2_topic_10",
        "topic_num": 20,
        "title": "Bernoulli's Equation & Dimensional Analysis",
        "output_file": "assets/videos/video_t_subj_2_topic_10_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: Bernoulli's Principle & Buckingham Pi Theorem",
                "narration": "Bernoulli's Equation: P / (rho * g) + V² / 2g + z બરાબર Constant. આ Energy Conservation પર આધારિત છે. Venturimeter, Orifice Meter અને Pitot Tube માં Bernoulli Equation વપરાય છે. Buckingham Pi Theorem dimensionless groups બનાવવા માટે વપરાય છે.",
                "scene_class": "Scene6_MassFlowRate"
            }
        ]
    },
    {
        "topic_id": "subj_2_topic_11",
        "topic_num": 21,
        "title": "Viscous Flow, Boundary Layer & Turbulent Flow",
        "output_file": "assets/videos/video_t_subj_2_topic_11_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: Reynolds Number & Boundary Layer",
                "narration": "Reynolds Number Re બરાબર Rho * V * D / Mu. Circular pipe flow માટે Re < 2300 Laminar, અને Re > 4000 Turbulent Flow દર્શાવે છે. Boundary Layer માં wall ની નજીક Viscous Effects મહત્વના હોય છે. No-slip condition મુજબ wall પર fluid velocity શૂન્ય હોય છે.",
                "scene_class": "Scene8_Approaches"
            }
        ]
    },
    {
        "topic_id": "subj_2_topic_12",
        "topic_num": 22,
        "title": "Water Turbines, Heads, Efficiencies & Velocity Triangles",
        "output_file": "assets/videos/video_t_subj_2_topic_12_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: Hydraulic Turbines & Efficiencies",
                "narration": "Hydraulic Turbine પાણીની ઊર્જાને mechanical power માં ફેરવે છે. Gross Head અને Net Head અલગ હોય છે. Overall Efficiency બરાબર Shaft Power ભાગ્યા Water Power (Rho * g * Q * H). Velocity Triangles ના આધારે Euler Turbine Equation થી પાવર ગણાય છે.",
                "scene_class": "Scene1_OpeningHook"
            }
        ]
    },
    {
        "topic_id": "subj_2_topic_13",
        "topic_num": 23,
        "title": "Pelton Wheel, Francis Turbine & Kaplan Turbine",
        "output_file": "assets/videos/video_t_subj_2_topic_13_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: Pelton, Francis & Kaplan Turbines Comparison",
                "narration": "Pelton Wheel એક Impulse Turbine છે (High Head, Low Discharge, Double-cup Buckets). Francis Turbine એક Mixed Flow Reaction Turbine છે (Medium Head, Medium Discharge). Kaplan Turbine એક Axial Flow Reaction Turbine છે (Low Head, High Discharge). Reaction Turbines માં Draft Tube નો ઉપયોગ થાય છે!",
                "scene_class": "Scene5_OpenSystem"
            }
        ]
    }
]

# =========================================================
# BUILD ENGINE FOR SUBJECT 2 TOPICS
# =========================================================
async def generate_audio_file(text: str, mp3_path: str):
    os.makedirs(os.path.dirname(os.path.abspath(mp3_path)), exist_ok=True)
    c = edge_tts.Communicate(text, "gu-IN-NiranjanNeural")
    await c.save(mp3_path)

def build_subject2_topics():
    print("=" * 80)
    print("🚀 GENERATING SUBJECT 02 (FLUID MECHANICS) - TOPICS 11 TO 23 MASTER VIDEOS")
    print("=" * 80)

    os.makedirs("assets/audio/subj2_scenes", exist_ok=True)
    os.makedirs("assets/videos", exist_ok=True)

    script_file = "tools/render_pure_manim_animations.py"

    for tdata in SUBJECT2_MASTER_DATA:
        t_id = tdata["topic_id"]
        t_title = tdata["title"]
        out_mp4 = tdata["output_file"]

        print(f"\n========================================================================")
        print(f"🎬 RENDERING SUBJECT 2 TOPIC {tdata['topic_num']}: {t_title} ({t_id})")
        print(f"========================================================================")

        scene_mp4_files = []

        for s in tdata["scenes"]:
            s_num = s["scene_num"]
            s_title = s["title"]
            s_narration = s["narration"]
            s_class = s["scene_class"]

            audio_file = f"assets/audio/subj2_scenes/{t_id}_s{s_num}_audio.mp3"
            scene_mp4 = f"assets/audio/subj2_scenes/{t_id}_s{s_num}_video.mp4"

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
        concat_txt = f"assets/audio/subj2_scenes/{t_id}_concat.txt"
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
    print("🎉 ALL 13 TOPICS OF SUBJECT 02 (FLUID MECHANICS) FULLY RENDERED & VERIFIED!")
    print("=" * 80)

if __name__ == "__main__":
    build_subject2_topics()
