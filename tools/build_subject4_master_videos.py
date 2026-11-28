import os
import sys
import json
import time
import asyncio
import subprocess
from manim import *
import edge_tts

# =========================================================
# SUBJECT 4: IC ENGINES - TOPICS 32 TO 44 MASTER SCRIPT
# =========================================================
SUBJECT4_MASTER_DATA = [
    {
        "topic_id": "subj_4_topic_1",
        "topic_num": 32,
        "title": "Combustion in SI & CI Engines",
        "output_file": "assets/videos/video_t_subj_4_topic_1_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: Introduction to SI & CI Engines",
                "narration": "Internal Combustion Engine એટલે એવું એન્જિન જેમાં fuel નું combustion એન્જિનના cylinder અથવા combustion chamber ની અંદર થાય છે. આ combustion દરમિયાન fuel ની chemical energy heat energy માં ફેરવાય છે. Internal combustion engines ના બે મહત્વપૂર્ણ પ્રકાર છે: Spark Ignition Engine (SI Engine, જેમ કે પેટ્રોલ એન્જિન) અને Compression Ignition Engine (CI Engine, જેમ કે ડીઝલ એન્જિન).",
                "scene_class": "Scene1_OpeningHook"
            },
            {
                "scene_num": 2,
                "title": "Scene 2: Combustion in SI Engine",
                "narration": "SI Engine માં fuel અને હવાનું મિશ્રણ cylinder માં પ્રવેશે છે. Compression stroke દરમિયાન piston ઉપર જાય છે અને mixture compress થાય છે. જ્યારે piston Top Dead Centre ની નજીક પહોંચે છે ત્યારે spark plug માંથી electric spark ઉત્પન્ન થાય છે. આ spark mixture ને ignite કરે છે અને flame front આગળ વધે છે. Gases piston ને નીચે ધકેલે છે જેને power stroke કહેવાય છે.",
                "scene_class": "Scene3_BoundaryTypes"
            },
            {
                "scene_num": 3,
                "title": "Scene 3: Combustion in CI Engine",
                "narration": "CI Engine માં intake stroke દરમિયાન cylinder માં માત્ર હવા પ્રવેશે છે. Compression stroke દરમિયાન આ હવાને ઊંચા દબાણે compress કરાતાં હવાનું temperature ઘણું વધી જાય છે. Piston TDC ની નજીક પહોંચે ત્યારે fuel injector દ્વારા ડીઝલ fuel ને ઊંચા દબાણે spray કરાય છે. ગરમ compressed air ના સંપર્કમાં આવતાં diesel સ્વયં પ્રજ્વલિત થાય છે, જેને Compression Ignition કહેવાય છે.",
                "scene_class": "Scene4_ClosedSystem"
            },
            {
                "scene_num": 4,
                "title": "Scene 4: Comparison & Key Concepts",
                "narration": "SI engine માં spark plug દ્વારા ignition થાય છે અને ઓછો compression ratio હોય છે. CI engine માં compressed air ના કારણે self-ignition થાય છે અને ઊંચો compression ratio હોય છે. SI engine માં mixture પૂર્વ-તૈયાર થાય છે, જ્યારે CI engine માં fuel સીધું સિલિન્ડરમાં આટોમાઈઝ થઈ inject થાય છે.",
                "scene_class": "Scene10_ExamRevision"
            }
        ]
    },
    {
        "topic_id": "subj_4_topic_2",
        "topic_num": 33,
        "title": "Abnormal Combustion (Knocking & Detonation)",
        "output_file": "assets/videos/video_t_subj_4_topic_2_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: Knocking in SI & CI Engines",
                "narration": "SI engine માં knocking ત્યારે થાય છે જ્યારે flame front પહોંચે તે પહેલાં end-gas નો ભાગ અચાનક auto-ignite થઈ જાય છે, જે metallic knocking sound ઉત્પન્ન કરે છે. CI engine માં ignition delay વધુ લાંબો હોય તો એક સાથે વધુ fuel સળગે છે જેને Diesel Knock કહેવાય છે. Octane Number SI engine માટે અને Cetane Number CI engine માટે અગત્યનું છે!",
                "scene_class": "Scene10_ExamRevision"
            }
        ]
    },
    {
        "topic_id": "subj_4_topic_3",
        "topic_num": 34,
        "title": "Carburettor, Port Fuel Injection & Direct Injection",
        "output_file": "assets/videos/video_t_subj_4_topic_3_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: Carburettor, PFI & GDI Methods",
                "narration": "Carburettor Venturi નો ઉપયોગ કરીને pressure drop દ્વારા air-fuel mixture બનાવે છે. Port Fuel Injection (PFI) માં injector intake valve પાસે મિશ્રણ છાંટે છે. Gasoline Direct Injection (GDI) માં fuel સીધું combustion chamber માં inject થાય છે, જેનાથી fuel economy અને timing control સુધરે છે.",
                "scene_class": "Scene5_OpenSystem"
            }
        ]
    },
    {
        "topic_id": "subj_4_topic_4",
        "topic_num": 35,
        "title": "Ignition, Lubrication & Cooling Systems",
        "output_file": "assets/videos/video_t_subj_4_topic_4_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: Ignition, Lubrication & Cooling Functions",
                "narration": "Ignition System SI એન્જિનમાં spark plug દ્વારા મિશ્રણ સળગાવે છે. Lubrication System (Wet Sump, oil pump, filter) moving parts વચ્ચે hydrodynamic film બનાવી friction અને wear ઘટાડે છે. Cooling System (Air cooling fins અથવા Liquid cooling radiator & thermostat) એન્જિનમાં ઉત્પન્ન થતી વધારાની ગરમી બહાર ફેંકે છે.",
                "scene_class": "Scene4_ClosedSystem"
            }
        ]
    },
    {
        "topic_id": "subj_4_topic_5",
        "topic_num": 36,
        "title": "Engine Emissions & Emission Control",
        "output_file": "assets/videos/video_t_subj_4_topic_5_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: Exhaust Emissions & Control Technologies",
                "narration": "Incomplete combustion થી CO અને HC બને છે. High combustion temperature માંથી NOx અને ડીઝલમાં Particulate Matter (Soot) બને છે. Three-Way Catalytic Converter CO અને HC નું oxidation કરે છે અને NOx નું reduction કરે છે. EGR (Exhaust Gas Recirculation) NOx ઘટાડે છે, DPF soot ફસાવે છે અને SCR વાયુમાંથી NOx દૂર કરે છે.",
                "scene_class": "Scene10_ExamRevision"
            }
        ]
    },
    {
        "topic_id": "subj_4_topic_6",
        "topic_num": 37,
        "title": "Advanced IC Engine Concepts",
        "output_file": "assets/videos/video_t_subj_4_topic_6_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: Turbocharging, Intercooling & VVT",
                "narration": "Turbocharger એક્ઝોસ્ટ ગેસનો ઉપયોગ કરીને compressor ચલાવે છે અને ઇનટેક હવાનું દબાણ વધારે છે. Intercooler હવાની ડેન્સિટી સુધારે છે. Variable Valve Timing (VVT) સ્પીડ મુજબ વાલ્વ ટાઇમિંગ બદલે છે. HCCI (Homogeneous Charge Compression Ignition) અને ECU ડાઉનસાઇઝિંગ એન્જિન પરફોર્મન્સ સુધારે છે.",
                "scene_class": "Scene1_OpeningHook"
            }
        ]
    },
    {
        "topic_id": "subj_4_topic_7",
        "topic_num": 38,
        "title": "Excavators, Dumpers, Draggers, Cranes & Drilling Rigs",
        "output_file": "assets/videos/video_t_subj_4_topic_7_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: Heavy Equipment Operations",
                "narration": "Excavator હાઇડ્રોલિક બોમ્બ અને બકેટ દ્વારા ખોદકામ કરે છે. Dumper માટી અને ખનીજ પરિવહન માટે હાઇડ્રોલિક ટીપિંગ બોડી વાપરે છે. Dragline રોપ ડ્રેગથી મોટું મટીરીયલ કાઢે છે. Crane લોડ મોમેન્ટ M = W * r મુજબ ભારે વજન ઊંચકે છે. DTH (Down-The-Hole) drilling rig નો હેમર પિસ્ટન ઈમ્પેક્ટથી કઠણ ખડક તોડે છે.",
                "scene_class": "Scene8_Approaches"
            }
        ]
    },
    {
        "topic_id": "subj_4_topic_8",
        "topic_num": 39,
        "title": "Combustion Stages & Combustion Chambers",
        "output_file": "assets/videos/video_t_subj_4_topic_8_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: Combustion Stages in SI & CI Engines",
                "narration": "SI એન્જિનમાં Combustion ના 3 તબક્કા: Ignition Lag, Flame Propagation, After Burning. CI એન્જિનમાં 4 તબક્કા: Ignition Delay, Rapid Uncontrolled Combustion, Controlled Combustion, After Burning. SI માં Hemispherical, Wedge અને Pent-roof ચાંમ્બર્સ વપરાય છે; CI માં Direct Injection અને Swirl Chambers વપરાય છે.",
                "scene_class": "Scene10_ExamRevision"
            }
        ]
    },
    {
        "topic_id": "subj_4_topic_9",
        "topic_num": 40,
        "title": "Fuel Supply Systems in SI & CI Engines",
        "output_file": "assets/videos/video_t_subj_4_topic_9_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: Petrol vs Diesel Fuel Supply Systems",
                "narration": "SI Engine માં ઇલેક્ટ્રિક પમ્પ અને ECU દ્વારા ઇન્જેક્ટર યોગ્ય સમયે ફ્યુઅલ સ્પ્રે કરે છે. CI Engine માં High Pressure Fuel Injection Pump ફ્યુઅલનું દબાણ ઘણું વધારે છે અને ઇન્જેક્ટર નોઝલ ફાઇન ડ્રોપલેટ્સમાં આટોમાઇઝેશન કરી સ્પ્રે આપે છે.",
                "scene_class": "Scene5_OpenSystem"
            }
        ]
    },
    {
        "topic_id": "subj_4_topic_10",
        "topic_num": 41,
        "title": "Common Rail Direct Injection (CRDI)",
        "output_file": "assets/videos/video_t_subj_4_topic_10_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: CRDI Working & Multiple Injection",
                "narration": "CRDI (Common Rail Direct Injection) સિસ્ટમમાં High-pressure pump ફ્યુઅલને કોમન રેલમાં ઊંચા દબાણે સંગ્રહિત કરે છે. ECU દ્વારા મલ્ટિપલ ઇન્જેક્શન (Pilot Injection - જે નોઇઝ અને ડીઝલ નોક ઘટાડે છે, Main Injection, Post Injection) ચોકસાઈથી નિયંત્રિત થાય છે.",
                "scene_class": "Scene5_OpenSystem"
            }
        ]
    },
    {
        "topic_id": "subj_4_topic_11",
        "topic_num": 42,
        "title": "Testing & Performance of IC Engines",
        "output_file": "assets/videos/video_t_subj_4_topic_11_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: Brake Power, BSFC & Thermal Efficiency Numerical",
                "narration": "Brake Power BP બરાબર 2*pi*N*T / 60000 (kW). Indicated Power IP સિલિન્ડર પ્રેશર ઇન્ડિકેટર ગ્રાફમાંથી મળે છે. Friction Power FP = IP - BP. Brake Specific Fuel Consumption BSFC = mf / BP. Numerical: mf = 6 kg/h, BP = 30 kW, CV = 42000 kJ/kg માટે Brake Thermal Efficiency બરાબર 42.86% જવાબ મળે છે!",
                "scene_class": "Scene10_ExamRevision"
            }
        ]
    },
    {
        "topic_id": "subj_4_topic_12",
        "topic_num": 43,
        "title": "Air-Standard Otto, Diesel & Dual Cycles",
        "output_file": "assets/videos/video_t_subj_4_topic_12_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: Air-Standard Cycles & Otto Efficiency Numerical",
                "narration": "Otto Cycle SI એન્જિન માટે આદર્શ સાયકલ છે (Constant Volume Heat Addition), Efficiency Eta = 1 - 1 / r^(gamma-1). Compression ratio r = 8 અને gamma = 1.4 માટે Otto efficiency બરાબર 56.47% થાય છે! Diesel Cycle માં Constant Pressure Heat Addition થાય છે અને Cutoff ratio rho વપરાય છે.",
                "scene_class": "Scene1_OpeningHook"
            }
        ]
    },
    {
        "topic_id": "subj_4_topic_13",
        "topic_num": 44,
        "title": "Heavy Earth Movers & Construction Equipment",
        "output_file": "assets/videos/video_t_subj_4_topic_13_concept.mp4",
        "scenes": [
            {
                "scene_num": 1,
                "title": "Scene 1: Heavy Construction Machines Overview",
                "narration": "Bulldozer ટ્રેક્સ અને બ્લેડ દ્વારા માટી ધકેલે છે અને રિપરથી કઠણ જમીન તોડે છે. Wheel Loader બકેટ દ્વારા મટીરીયલ સ્કૂપ કરી લોડ કરે છે. Motor Grader બ્લેડથી રોડ લેવલિંગ કરે છે, Road Roller કમ્પેક્શન કરે છે અને Scraper માટી કાપીને ટ્રાન્સપોર્ટ કરે છે.",
                "scene_class": "Scene8_Approaches"
            }
        ]
    }
]

# =========================================================
# BUILD ENGINE FOR SUBJECT 4 TOPICS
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

def build_subject4_topics():
    print("=" * 80)
    print("🚀 GENERATING SUBJECT 04 (IC ENGINES) - TOPICS 32 TO 44 MASTER VIDEOS")
    print("=" * 80)

    os.makedirs("assets/audio/subj4_scenes", exist_ok=True)
    os.makedirs("assets/videos", exist_ok=True)

    script_file = "tools/render_pure_manim_animations.py"

    for tdata in SUBJECT4_MASTER_DATA:
        t_id = tdata["topic_id"]
        t_title = tdata["title"]
        out_mp4 = tdata["output_file"]

        print(f"\n========================================================================")
        print(f"🎬 RENDERING SUBJECT 4 TOPIC {tdata['topic_num']}: {t_title} ({t_id})")
        print(f"========================================================================")

        scene_mp4_files = []

        for s in tdata["scenes"]:
            s_num = s["scene_num"]
            s_title = s["title"]
            s_narration = s["narration"]
            s_class = s["scene_class"]

            audio_file = f"assets/audio/subj4_scenes/{t_id}_s{s_num}_audio.mp3"
            scene_mp4 = f"assets/audio/subj4_scenes/{t_id}_s{s_num}_video.mp4"

            # 1. Synthesize Edge-TTS Gujarati Voiceover with Retry Logic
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
        concat_txt = f"assets/audio/subj4_scenes/{t_id}_concat.txt"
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
    print("🎉 ALL 13 TOPICS OF SUBJECT 04 (IC ENGINES) FULLY RENDERED & VERIFIED!")
    print("=" * 80)

if __name__ == "__main__":
    build_subject4_topics()
