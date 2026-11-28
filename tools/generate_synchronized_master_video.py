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
# 1. SCENE DEFINITIONS WITH DEDICATED SCRIPT & VISUAL SPEC
# =========================================================
SCENES_DATA = [
    {
        "scene_id": 1,
        "title": "Thermodynamics: Basic Fundamentals",
        "subtopic": "Definition & Scope of Thermodynamics",
        "narration": "નમસ્કાર વિદ્યાર્થી મિત્રો! આજે આપણે થર્મોડાયનામિક્સ વિષયના અત્યંત મહત્વના પ્રથમ ટોપિક થર્મોડાયનામિક સિસ્ટમ્સ અને કંટ્રોલ વોલ્યુમ વિશે સંપૂર્ણ વિગતવાર ભણીશું. સૌપ્રથમ પાયાની વ્યાખ્યા સમજીએ. થર્મોડાયનામિક્સ એ ગરમી, કાર્ય અને ઊર્જાના રૂપાંતરણનો અને પદાર્થની સ્થિતિમાં થતા ફેરફારોનો સૈદ્ધાંતિક અભ્યાસ છે.",
        "bullet_points": [
            "• Thermodynamics: Science of Heat, Work & Energy Transformation",
            "• Fundamental Topic: Systems, Boundaries & Control Volumes",
            "• GSSSB AAE Exam Core Concept"
        ],
        "formula": "Heat Energy (Q) <---> Work Energy (W)"
    },
    {
        "scene_id": 2,
        "title": "Thermodynamic Systems & Boundaries",
        "subtopic": "System, Surroundings, Boundary & Universe",
        "narration": "હવે થર્મોડાયનામિક સિસ્ટમની વ્યાખ્યા સમજીએ. અભ્યાસ માટે પસંદ કરેલો ચોક્કસ પદાર્થ કે અવકાશના ક્ષેત્રફળ ધરાવતા ભાગને સિસ્ટમ કહેવાય છે. સિસ્ટમની બહારનો બાકીનો તમામ વિસ્તાર સરાઉન્ડિંગ્સ કહેવાય છે. સિસ્ટમ અને સરાઉન્ડિંગ્સને અલગ કરતી વાસ્તવિક અથવા કલ્પિત સપાટીને બાઉન્ડ્રી કહેવાય છે. અને સિસ્ટમ વત્તા સરાઉન્ડિંગ્સ બરાબર યુનિવર્સ થાય છે!",
        "bullet_points": [
            "1. System: Quantity of matter under study",
            "2. Surroundings: Everything external to the system",
            "3. Boundary: Real or imaginary surface separating system & surroundings",
            "4. Universe = System + Surroundings"
        ],
        "formula": "Universe = System + Surroundings"
    },
    {
        "scene_id": 3,
        "title": "Classification of Systems: Closed System",
        "subtopic": "Control Mass (Closed System)",
        "narration": "સિસ્ટમના પ્રકારોમાં પહેલો પ્રકાર છે ક્લોઝ્ડ સિસ્ટમ અથવા કંટ્રોલ માસ! ક્લોઝ્ડ સિસ્ટમમાં માસ એટલે કે દળ અચળ રહે છે, એટલે કે માસ ટ્રાન્સફર થતું નથી. પરંતુ હીટ અને વર્ક એટલે કે એનર્જી સીમા પાર કરી શકે છે! ઉદાહરણ તરીકે પિસ્ટન સિલિન્ડર એસેમ્બલી જ્યારે તેના વાલ્વ બંધ હોય!",
        "bullet_points": [
            "• Control Mass: Mass is Constant (dm = 0)",
            "• Mass Transfer: NO (Mass cannot cross boundary)",
            "• Energy Transfer: YES (Heat Q & Work W can cross boundary)",
            "• Real Example: Sealed Piston-Cylinder Assembly"
        ],
        "formula": "dm = 0 (Mass Constant) | Energy Transfer Allowed"
    },
    {
        "scene_id": 4,
        "title": "Classification of Systems: Open System",
        "subtopic": "Control Volume (Open System)",
        "narration": "બીજો પ્રકાર છે ઓપન સિસ્ટમ અથવા કંટ્રોલ વોલ્યુમ! ઓપન સિસ્ટમમાં માસ ફ્લો અને એનર્જી ફ્લો બંને સીમા પાર કરી શકે છે! એટલે કે માસ અને એનર્જી બંનેનું આદાન-પ્રદાન શક્ય છે. ઈન્ડસ્ટ્રિયલ ઉદાહરણોમાં ટર્બાઈન, કમ્પ્રેસર, પમ્પ, બોઈલર અને નોઝલનો સમાવેશ થાય છે!",
        "bullet_points": [
            "• Control Volume: Space chosen for flow analysis",
            "• Mass Transfer: YES (Mass flows in & out across boundary)",
            "• Energy Transfer: YES (Heat & Work flow across boundary)",
            "• Real Examples: Steam Turbines, Compressors, Pumps, Boilers, Nozzles"
        ],
        "formula": "Mass Flow Rate: m_dot = Density * Area * Velocity (kg/s)"
    },
    {
        "scene_id": 5,
        "title": "Classification of Systems: Isolated System",
        "subtopic": "Isolated System Properties & Examples",
        "narration": "ત્રીજો પ્રકાર છે આઈસોલેટેડ સિસ્ટમ! જેમાં માસ કે એનર્જી કંઈપણ સીમા પાર કરી શકતું નથી! એટલે કે ક્યુ બરાબર ઝીરો, ડબલ્યુ બરાબર ઝીરો અને માસ પણ અચળ રહે છે! આપણી આખી યુનિવર્સ એ આઈસોલેટેડ સિસ્ટમનું શ્રેષ્ઠ ઉદાહરણ છે, તેમજ ઇન્સ્યુલેટેડ પાત્રમાં બરફ અને પાણીનું મિશ્રણ પણ આઈસોલેટેડ સિસ્ટમ બનાવે છે!",
        "bullet_points": [
            "• Isolated System: Neither Mass nor Energy crosses boundary",
            "• Heat Transfer Q = 0 | Work Transfer W = 0 | dm = 0",
            "• Ideal Example 1: Entire Universe",
            "• Ideal Example 2: Ice & Water Mixture in Insulated Flask"
        ],
        "formula": "Q = 0 | W = 0 | dm = 0"
    },
    {
        "scene_id": 6,
        "title": "Mass Flow Rate & Continuity Equation",
        "subtopic": "Governing Equations of Control Volume",
        "narration": "હવે કંટ્રોલ વોલ્યુમના ગણિતીય સમીકરણો સમજીએ. માસ ફ્લો રેટ એમ ડોટ બરાબર રો ગુણ્યા એ ગુણ્યા વી થાય છે, જ્યાં રો એ ડેન્સિટી, એ એ આડછેદનું ક્ષેત્રફળ અને વી એ ફ્લો વેલોસિટી દર્શાવે છે. અસંકોચનીય ફ્લુઈડ માટે કન્ટીન્યુઈટી ઈક્વેશન રો વન એ વન વી વન બરાબર રો ટુ એ ટુ વી ટુ થાય છે!",
        "bullet_points": [
            "• Mass Flow Rate: m_dot = rho * A * V (Unit: kg/s)",
            "• Volumetric Flow Rate: V_dot = A * V (Unit: m^3/s)",
            "• Continuity Equation: rho1 * A1 * V1 = rho2 * A2 * V2",
            "• Principle: Principle of Conservation of Mass"
        ],
        "formula": "m_dot = rho * A * V (kg/s) | rho1 A1 V1 = rho2 A2 V2"
    },
    {
        "scene_id": 7,
        "title": "Solved Numerical Example: Mass Flow Calculation",
        "subtopic": "Step-by-Step Problem Solving",
        "narration": "ચાલો એક અગત્યનો પરીક્ષાલક્ષી દાખલો ગણીએ! જો પાઈપનો આડછેદ એ બરાબર પોઈન્ટ ઝીરો ફાઈવ મીટર સ્ક્વેર હોય, પ્રવાહીની ઘનતા રો બરાબર એક હજાર કેજી પર મીટર ક્યુબ હોય અને વેગ ત્રણ મીટર પર સેકન્ડ હોય, તો માસ ફ્લો રેટ એમ ડોટ બરાબર રો ગુણ્યા એ ગુણ્યા વી, એટલે કે એક હજાર ગુણ્યા પોઈન્ટ ઝીરો ફાઈવ ગુણ્યા ત્રણ બરાબર એકસો પચાસ કેજી પર સેકન્ડ જવાબ મળે છે!",
        "bullet_points": [
            "• Given: Area A = 0.05 m², Density rho = 1000 kg/m³, Velocity V = 3 m/s",
            "• Formula: m_dot = rho * A * V",
            "• Calculation: m_dot = 1000 * 0.05 * 3",
            "• Final Answer: Mass Flow Rate = 150 kg/s"
        ],
        "formula": "Answer: Mass Flow Rate m_dot = 150 kg/s"
    },
    {
        "scene_id": 8,
        "title": "GSSSB AAE Exam Traps & High-Yield Points",
        "subtopic": "Frequent Examination Concepts",
        "narration": "GSSSB AAE ની પરીક્ષા માટેના મોસ્ટ આઈએમપી પોઈન્ટ્સ ખાસ નોંધી લો! પ્રથમ: ક્લોઝ્ડ સિસ્ટમમાં માસ ટ્રાન્સફર થતું નથી પણ એનર્જી ટ્રાન્સફર થાય છે! બીજું: ટર્બાઈન, કમ્પ્રેસર, પમ્પ અને નોઝલને કંટ્રોલ વોલ્યુમ એટલે કે ઓપન સિસ્ટમ ગણવામાં આવે છે! ત્રીજું: ખાલી ગેસ સિલિન્ડર ભરવાની પ્રોસેસ એ વેરિયેબલ ફ્લો પ્રોસેસનું ઉદાહરણ છે!",
        "bullet_points": [
            "• Golden Point 1: Closed system = Energy transfer YES, Mass transfer NO",
            "• Golden Point 2: Turbine, Compressor, Pump & Nozzle = Control Volume (Open System)",
            "• Golden Point 3: Universe = Ultimate Isolated System",
            "• Golden Point 4: Filling a gas cylinder = Variable Flow Process"
        ],
        "formula": "GSSSB AAE High-Yield Concept Checklist"
    },
    {
        "scene_id": 9,
        "title": "Lesson Summary & Recap",
        "subtopic": "Core Takeaways & Final Checklist",
        "narration": "આજના લેક્ચરમાં આપણે સિસ્ટમ, બાઉન્ડ્રી અને સરાઉન્ડિંગ્સની વ્યાખ્યાઓ, ક્લોઝ્ડ, ઓપન અને આઈસોલેટેડ સિસ્ટમ વચ્ચેનો તફાવત, માસ ફ્લો રેટનું સૂત્ર એમ ડોટ બરાબર રો એ વી, અને GSSSB AAE ના મહત્વના પોઈન્ટ્સ શીખ્યા. આ તમામ મુદ્દાઓ બરાબર રિવાઈઝ કરી લેજો. ઓલ ધ બેસ્ટ!",
        "bullet_points": [
            "✔ System, Boundary, Surroundings & Universe Defined",
            "✔ Closed (dm=0), Open (Mass & Energy Flow), Isolated (Q=0, W=0, dm=0)",
            "✔ Mass Flow Rate Equation: m_dot = rho * A * V (kg/s)",
            "✔ Complete Syllabus Topic Verified for GSSSB AAE Prep"
        ],
        "formula": "Thermodynamic Systems & Control Volume Complete!"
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
        font_main_title = ImageFont.truetype("arial.ttf", 46)
        font_sub_title = ImageFont.truetype("arial.ttf", 32)
        font_body = ImageFont.truetype("arial.ttf", 30)
        font_formula = ImageFont.truetype("arial.ttf", 40)
    except:
        font_main_title = ImageFont.load_default()
        font_sub_title = ImageFont.load_default()
        font_body = ImageFont.load_default()
        font_formula = ImageFont.load_default()

    # 1. FIXED HEADER BANNER (Top Reserved Zone: y=40 to y=150)
    draw.rectangle([60, 40, 1860, 46], fill=(37, 99, 235)) # Top Accent Line
    draw.text((60, 60), scene_info["title"], fill=(248, 250, 252), font=font_main_title)
    draw.text((60, 120), f"Subtopic: {scene_info['subtopic']}", fill=(148, 163, 184), font=font_sub_title)
    draw.rectangle([60, 165, 1860, 167], fill=(51, 65, 85)) # Separator Line

    # 2. CONTENT AREA: LEFT CONTAINER (Text Bullet Points: x=60 to x=1100, y=190 to y=840)
    draw.rectangle([60, 190, 1120, 840], fill=(30, 41, 59), outline=(51, 65, 85), width=2)
    draw.rectangle([60, 190, 1120, 230], fill=(51, 65, 85))
    draw.text((80, 195), "KEY CONCEPT TEACHING POINTS", fill=(203, 213, 225), font=font_sub_title)

    y_text = 260
    for bp in scene_info["bullet_points"]:
        draw.text((90, y_text), bp, fill=(241, 245, 249), font=font_body)
        y_text += 70

    # 3. CONTENT AREA: RIGHT CONTAINER (Diagram / Diagram Graphic: x=1150 to x=1860, y=190 to y=840)
    draw.rectangle([1150, 190, 1860, 840], fill=(30, 41, 59), outline=(37, 99, 235), width=3)
    draw.rectangle([1150, 190, 1860, 230], fill=(37, 99, 235))
    draw.text((1170, 195), "3D MECHANICAL VISUALIZATION", fill=(255, 255, 255), font=font_sub_title)

    # Render Visual Graphic inside Right Container
    # Cylinder & Piston Graphic Simulation
    cx, cy = 1505, 515
    draw.rectangle([cx - 180, cy - 200, cx + 180, cy + 200], outline=(100, 116, 139), width=4) # Cylinder Wall
    draw.rectangle([cx - 170, cy - 80, cx + 170, cy + 60], fill=(34, 197, 94), outline=(22, 163, 74), width=3) # Piston Head
    draw.rectangle([cx - 20, cy + 60, cx + 20, cy + 220], fill=(234, 179, 8)) # Connecting Rod
    draw.text((cx - 120, cy - 160), "Control Volume", fill=(148, 163, 184), font=font_sub_title)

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
    print("=" * 75)
    print("🎬 MASTER SYNCHRONIZED SCENE-BASED VIDEO PIPELINE")
    print("   (Preserves 100% Narration Depth + Zero Text Overlap + Perfect Sync)")
    print("=" * 75)

    os.makedirs("assets/audio/scenes", exist_ok=True)
    os.makedirs("assets/videos", exist_ok=True)

    t0_master = time.time()
    scene_video_clips = []

    for idx, scene in enumerate(SCENES_DATA, 1):
        scene_id = scene["scene_id"]
        frame_img_path = f"assets/audio/scenes/scene_{scene_id}_frame.png"
        scene_audio_path = f"assets/audio/scenes/scene_{scene_id}_speech.mp3"
        scene_video_path = f"assets/audio/scenes/scene_{scene_id}_video.mp4"

        print(f"\n--- Processing Scene {scene_id} / {len(SCENES_DATA)}: {scene['title']} ---")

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

        # Append scene clip path
        scene_video_clips.append(VideoFileClip(scene_video_path))

    # =========================================================
    # CONCATENATE ALL SYNCHRONIZED SCENES INTO MASTER MP4
    # =========================================================
    print("\n" + "=" * 75)
    print("🎞️ Concatenating All 9 Synchronized Scenes into Master Video...")
    print("=" * 75)

    master_video_path = "assets/videos/thermo_01_final.mp4"
    master_lesson_path = "assets/videos/thermo_01_master_lesson.mp4"

    final_master_clip = concatenate_videoclips(scene_video_clips, method="compose")

    final_master_clip.write_videofile(
        master_lesson_path,
        fps=24,
        codec="libx264",
        audio_codec="aac",
        ffmpeg_params=["-pix_fmt", "yuv420p"],
        threads=8,
        logger=None
    )

    total_duration = final_master_clip.duration

    for clip in scene_video_clips:
        clip.close()
    final_master_clip.close()

    # Safely overwrite assets/videos/thermo_01_final.mp4
    try:
        import shutil
        shutil.copy(master_lesson_path, master_video_path)
        print(f"✅ Successfully updated {master_video_path}")
    except Exception as e:
        print(f"⚠️ Copy warning: {e}")

    t_elapsed = time.time() - t0_master
    file_size_mb = os.path.getsize(master_lesson_path) / (1024 * 1024)

    print("=" * 75)
    print("🎉 MASTER SYNCHRONIZED VIDEO LESSON READY!")
    print("=" * 75)
    print(f"• Total Master Lesson Duration: {total_duration:.2f} seconds ({total_duration/60:.2f} minutes)")
    print(f"• Total Pipeline Execution Time: {t_elapsed:.2f} seconds ({t_elapsed/60:.2f} minutes)")
    print(f"• Output File Size:              {file_size_mb:.2f} MB")
    print(f"• Video Format:                 1080p @ 24 FPS (H.264 / yuv420p / AAC)")
    print(f"• Total Scenes Rendered:         {len(SCENES_DATA)} Scenes")
    print(f"• Master Video Path:            {master_video_path}")
    print("=" * 75)

if __name__ == "__main__":
    build_master_synchronized_video()
