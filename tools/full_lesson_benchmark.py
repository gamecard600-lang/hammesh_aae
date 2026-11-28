import os
import sys
import time
import json
import asyncio
import subprocess
from manim import *
from moviepy import VideoFileClip, AudioFileClip, concatenate_videoclips

try:
    import edge_tts
except ImportError:
    print("⚠️ 'edge-tts' package is not installed.")

# =========================================================
# MULTI-SCENE 3D & 2D MANIM LESSON ANIMATION
# =========================================================
class FullLessonAnimation(ThreeDScene):
    def construct(self):
        self.camera.background_color = "#0F172A"

        # -------------------------------------------------
        # SCENE 1: TOPIC INTRODUCTION
        # -------------------------------------------------
        title = Text("1. Thermodynamic Systems & Control Volume", font_size=36, color=BLUE).to_corner(UL)
        subtitle = Text("GSSSB AAE Mechanical Master Blueprint", font_size=24, color=GREY).next_to(title, DOWN, aligned_edge=LEFT)
        self.add_fixed_in_frame_mobjects(title, subtitle)
        self.wait(2)

        # -------------------------------------------------
        # SCENE 2: SYSTEM, BOUNDARY, SURROUNDINGS (3D)
        # -------------------------------------------------
        self.set_camera_orientation(phi=70 * DEGREES, theta=-45 * DEGREES)
        cylinder = Cylinder(radius=1.5, height=3.0, color=BLUE, fill_opacity=0.3, resolution=(16, 16))
        piston = Cylinder(radius=1.45, height=0.4, color=GREEN, fill_opacity=0.8, resolution=(16, 16)).shift(UP * 0.8)
        boundary_top = DashedVMobject(Circle(radius=1.55, color=YELLOW)).shift(UP * 1.5)
        boundary_bottom = DashedVMobject(Circle(radius=1.55, color=YELLOW)).shift(DOWN * 1.5)

        self.play(Create(cylinder), Create(boundary_top), Create(boundary_bottom), run_time=2)
        self.play(Create(piston), run_time=1)

        # 3D Camera Rotation
        self.begin_3dillusion_camera_rotation(rate=0.15)
        self.play(piston.animate.shift(DOWN * 1.2), run_time=2)
        self.play(piston.animate.shift(UP * 1.2), run_time=2)
        self.stop_3dillusion_camera_rotation()

        # -------------------------------------------------
        # SCENE 3: TYPES OF SYSTEMS (CLOSED, OPEN, ISOLATED)
        # -------------------------------------------------
        self.set_camera_orientation(phi=0, theta=-90 * DEGREES) # Reset to 2D view
        self.play(FadeOut(cylinder), FadeOut(piston), FadeOut(boundary_top), FadeOut(boundary_bottom))

        types_title = Text("Types of Thermodynamic Systems", font_size=32, color=YELLOW).to_edge(UP)
        closed_box = Text("1. Closed System (Control Mass): Mass Constant (dm=0), Heat/Work Transfer Possible", font_size=20, color=WHITE).shift(UP * 1.0)
        open_box = Text("2. Open System (Control Volume): Both Mass Flow & Energy Flow Cross Boundary", font_size=20, color=GREEN).next_to(closed_box, DOWN, buff=0.4)
        iso_box = Text("3. Isolated System: Neither Mass nor Energy Transfer (Q=0, W=0, dm=0) e.g. Universe", font_size=20, color=ORANGE).next_to(open_box, DOWN, buff=0.4)

        self.play(Write(types_title))
        self.play(Write(closed_box))
        self.play(Write(open_box))
        self.play(Write(iso_box))
        self.wait(3)

        # -------------------------------------------------
        # SCENE 4: MASS FLOW RATE & CONTINUITY EQUATION
        # -------------------------------------------------
        self.play(FadeOut(types_title), FadeOut(closed_box), FadeOut(open_box), FadeOut(iso_box))

        formula_title = Text("Key Mass Flow & Continuity Formulas", font_size=30, color=BLUE).to_edge(UP)
        f1 = Text("Universe = System + Surroundings", font_size=24, color=WHITE).shift(UP * 1.2)
        f2 = Text("Mass Flow Rate: m_dot = Density * Area * Velocity (kg/s)", font_size=24, color=YELLOW).next_to(f1, DOWN, buff=0.4)
        f3 = Text("Volumetric Flow Rate: V_dot = Area * Velocity (m^3/s)", font_size=24, color=GREEN).next_to(f2, DOWN, buff=0.4)
        f4 = Text("Continuity Equation: Density_1 * A1 * V1 = Density_2 * A2 * V2", font_size=20, color=TEAL).next_to(f3, DOWN, buff=0.3)

        self.play(Write(formula_title))
        self.play(Write(f1))
        self.play(Write(f2))
        self.play(Write(f3))
        self.play(Write(f4))
        self.wait(3)

        # -------------------------------------------------
        # SCENE 5: SOLVED NUMERICAL EXAMPLE
        # -------------------------------------------------
        self.play(FadeOut(formula_title), FadeOut(f1), FadeOut(f2), FadeOut(f3), FadeOut(f4))

        num_title = Text("Solved Example: Mass Flow Rate Calculation", font_size=28, color=ORANGE).to_edge(UP)
        given = Text("Given: Pipe Area A = 0.05 m^2, Density rho = 1000 kg/m^3, Velocity V = 3 m/s", font_size=20, color=WHITE).shift(UP * 1.0)
        calc = Text("Formula: m_dot = rho * A * V = 1000 * 0.05 * 3", font_size=22, color=YELLOW).next_to(given, DOWN, buff=0.4)
        ans = Text("Answer: Mass Flow Rate m_dot = 150 kg/s", font_size=26, color=GREEN).next_to(calc, DOWN, buff=0.5)
        ans_box = SurroundingRectangle(ans, color=GREEN, buff=0.2)

        self.play(Write(num_title))
        self.play(Write(given))
        self.play(Write(calc))
        self.play(Write(ans), Create(ans_box))
        self.wait(3)

        # -------------------------------------------------
        # SCENE 6: GSSSB AAE EXAM TRAPS & RECAP
        # -------------------------------------------------
        self.play(FadeOut(num_title), FadeOut(given), FadeOut(calc), FadeOut(ans), FadeOut(ans_box))

        exam_title = Text("GSSSB AAE High-Yield Exam Points & Traps", font_size=28, color=RED).to_edge(UP)
        e1 = Text("• Closed System: Mass is Constant (dm = 0), Energy Transfer is Possible", font_size=20, color=WHITE).shift(UP * 1.0)
        e2 = Text("• Open System: Turbines, Compressors, Pumps, Boilers & Nozzles (Control Volume)", font_size=20, color=YELLOW).next_to(e1, DOWN, buff=0.3)
        e3 = Text("• Isolated System: Universe is the ideal Isolated System (Q = 0, W = 0, dm = 0)", font_size=20, color=GREEN).next_to(e2, DOWN, buff=0.3)
        e4 = Text("• Variable Flow Process: Filling a gas cylinder (mass changes with time)", font_size=20, color=TEAL).next_to(e3, DOWN, buff=0.3)

        self.play(Write(exam_title))
        self.play(Write(e1))
        self.play(Write(e2))
        self.play(Write(e3))
        self.play(Write(e4))
        self.wait(4)

# =========================================================
# AI GUJARATI VOICEOVER GENERATOR
# =========================================================
async def generate_full_narration(text: str, output_mp3: str):
    os.makedirs(os.path.dirname(os.path.abspath(output_mp3)), exist_ok=True)
    communicate = edge_tts.Communicate(text, "gu-IN-NiranjanNeural")
    await communicate.save(output_mp3)

# =========================================================
# BENCHMARK EXECUTION PIPELINE
# =========================================================
def run_full_lesson_benchmark():
    print("=" * 70)
    print("🎓 REALISTIC FULL-LESSON BENCHMARK PIPELINE")
    print("=" * 70)

    # 1. Content Extraction Stage
    t_start = time.time()
    t0 = time.time()
    study_file = "assets/study_material/master_study_material.json"
    with open(study_file, "r", encoding="utf-8") as f:
        data = json.load(f)
    t_extract = time.time() - t0

    # 2. Comprehensive Gujarati Narration Script
    t0 = time.time()
    comprehensive_gujarati_script = (
        "ચાલો મિત્રો! આજે આપણે થર્મોડાયનામિક્સ વિષયના અત્યંત મહત્વના પ્રથમ ટોપિક થર્મોડાયનામિક સિસ્ટમ્સ અને કંટ્રોલ વોલ્યુમ વિશે સંપૂર્ણ વિગતવાર ભણીશું. "
        "સૌપ્રથમ પાયાની વ્યાખ્યાઓ સમજીએ. થર્મોડાયનામિક્સ એ ગરમી, કાર્ય અને ઊર્જાના રૂપાંતરણનો સૈદ્ધાંતિક અભ્યાસ છે. "
        "સિસ્ટમ એટલે અભ્યાસ માટે પસંદ કરેલો ચોક્કસ પદાર્થ કે અવકાશનો ક્ષેત્રફળ ધરાવતો ભાગ. સિસ્ટમની બહારનો બાકીનો તમામ વિસ્તાર સરાઉન્ડિંગ્સ કહેવાય છે, "
        "અને સિસ્ટમ તથા સરાઉન્ડિંગ્સને અલગ કરતી સપાટીને બાઉન્ડ્રી કહેવામાં આવે છે. સિસ્ટમ અને સરાઉન્ડિંગ્સ બંનેના સમૂહને યુનિવર્સ કહે છે, એટલે કે યુનિવર્સ બરાબર સિસ્ટમ વત્તા સરાઉન્ડિંગ્સ! "
        "હવે સિસ્ટમના મુખ્ય ત્રણ પ્રકારો ધ્યાનથી સમજો. "
        "પ્રથમ છે ક્લોઝ્ડ સિસ્ટમ અથવા કંટ્રોલ માસ! ક્લોઝ્ડ સિસ્ટમમાં માસ અચળ રહે છે, એટલે કે માસ ટ્રાન્સફર થતું નથી, પરંતુ હીટ અને વર્ક ટ્રાન્સફર સીમા પાર કરી શકે છે. ઉદાહરણ તરીકે વાલ્વ બંધ હોય તેવું પિસ્ટન સિલિન્ડર! "
        "બીજું છે ઓપન સિસ્ટમ અથવા કંટ્રોલ વોલ્યુમ! ઓપન સિસ્ટમમાં માસ ફ્લો અને એનર્જી ફ્લો બંને સીમા પાર કરે છે, જેમ કે ટર્બાઈન, કમ્પ્રેસર, પમ્પ, બોઈલર અને નોઝલ! "
        "અને ત્રીજું છે આઈસોલેટેડ સિસ્ટમ! જેમાં માસ કે એનર્જી કંઈપણ સીમા પાર કરી શકતું નથી. આખી યુનિવર્સ એ આઈસોલેટેડ સિસ્ટમનું શ્રેષ્ઠ ઉદાહરણ છે! "
        "હવે માસ ફ્લો રેટનું સૂત્ર સમજીએ. માસ ફ્લો રેટ એમ ડોટ બરાબર રો ગુણ્યા એ ગુણ્યા વી થાય છે, જ્યાં રો એ ડેન્સિટી, એ એ ક્ષેત્રફળ અને વી એ વેગ દર્શાવે છે. "
        "અસંકોચનીય ફ્લુઈડ માટે કન્ટીન્યુઈટી ઈક્વેશન રો વન એ વન વી વન બરાબર રો ટુ એ ટુ વી ટુ થાય છે. "
        "ચાલો એક અગત્યનો દાખલો ગણીએ. જો પાઈપનું ક્ષેત્રફળ એ બરાબર પોઈન્ટ ઝીરો ફાઈવ મીટર સ્ક્વેર, ડેન્સિટી એક હજાર કેજી પર મીટર ક્યુબ અને વેગ ત્રણ મીટર પર સેકન્ડ હોય, "
        "તો માસ ફ્લો રેટ એમ ડોટ બરાબર એક હજાર ગુણ્યા પોઈન્ટ ઝીરો ફાઈવ ગુણ્યા ત્રણ બરાબર એકસો પચાસ કેજી પર સેકન્ડ જવાબ મળે છે! "
        "GSSSB AAE ની પરીક્ષા માટેના ગોલ્ડન પોઈન્ટ્સ ખાસ યાદ રાખો: ક્લોઝ્ડ સિસ્ટમમાં માસ ટ્રાન્સફર થતું નથી. ટર્બાઈન, નોઝલ, કમ્પ્રેસરને કંટ્રોલ વોલ્યુમ એટલે કે ઓપન સિસ્ટમ ગણવામાં આવે છે, "
        "અને ખાલી ગેસ સિલિન્ડર ભરવાની પ્રોસેસ એ વેરિયેબલ ફ્લો પ્રોસેસનું ઉદાહરણ છે. આ બધા પોઈન્ટ્સ પરીક્ષા માટે અત્યંત આઈએમપી છે!"
    )
    t_script = time.time() - t0

    # 3. Audio Synthesis (Edge-TTS)
    t0 = time.time()
    audio_output = "assets/audio/thermo_01_full.mp3"
    print("🎙️ Generating Full-Length Gujarati AI Narration...")
    asyncio.run(generate_full_narration(comprehensive_gujarati_script, audio_output))
    t_audio = time.time() - t0

    # Measure Audio Duration
    audio_clip = AudioFileClip(audio_output)
    audio_duration = audio_clip.duration
    audio_clip.close()

    # 4. Manim 3D & 2D Scene Rendering
    t0 = time.time()
    script_file = os.path.abspath(__file__)
    script_name = os.path.splitext(os.path.basename(script_file))[0]
    scene_name = "FullLessonAnimation"

    print(f"🎥 Rendering Multi-Scene 3D & 2D Manim Lesson ({scene_name})...")
    manim_cmd = ["manim", "-qh", "--fps", "30", script_file, scene_name]
    subprocess.run(manim_cmd, check=True, capture_output=True)
    t_manim = time.time() - t0

    rendered_manim = os.path.join("media", "videos", script_name, "1080p30", f"{scene_name}.mp4")

    # 5. MoviePy Composition & Audio Sync
    t0 = time.time()
    video_clip = VideoFileClip(rendered_manim)

    # Sync visual duration to exact narration length
    if audio_duration > video_clip.duration:
        freeze_duration = audio_duration - video_clip.duration
        last_frame = video_clip.to_ImageClip(t=max(0, video_clip.duration - 0.1)).with_duration(freeze_duration)
        video_clip = concatenate_videoclips([video_clip, last_frame])
    elif video_clip.duration > audio_duration:
        video_clip = video_clip.subclip(0, audio_duration)

    audio_clip = AudioFileClip(audio_output)
    final_video = video_clip.with_audio(audio_clip)
    t_comp = time.time() - t0

    # 6. FFmpeg NVENC Hardware Encoding
    t0 = time.time()
    final_mp4 = "assets/videos/thermo_01_full_lesson.mp4"
    os.makedirs(os.path.dirname(os.path.abspath(final_mp4)), exist_ok=True)

    print(f"⚡ Encoding Final MP4 Video with FFmpeg NVENC GPU -> {final_mp4}...")
    try:
        final_video.write_videofile(
            final_mp4,
            fps=30,
            codec="h264_nvenc",
            audio_codec="aac",
            ffmpeg_params=["-pix_fmt", "yuv420p"],
            threads=8,
            logger=None
        )
    except Exception as gpu_err:
        print(f"⚠️ NVENC encoding failed ({gpu_err}). Falling back to CPU libx264...")
        final_video.write_videofile(
            final_mp4,
            fps=30,
            codec="libx264",
            audio_codec="aac",
            ffmpeg_params=["-pix_fmt", "yuv420p"],
            threads=8,
            logger=None
        )

    t_encode = time.time() - t0
    t_total = time.time() - t_start

    video_clip.close()
    audio_clip.close()
    final_video.close()

    # 7. Final Quality Verification
    file_size_mb = os.path.getsize(final_mp4) / (1024 * 1024) if os.path.exists(final_mp4) else 0

    print("=" * 70)
    print("📊 FULL-LESSON PIPELINE BENCHMARK RESULTS")
    print("=" * 70)
    print(f"1. Content Extraction Time:     {t_extract:.3f} seconds")
    print(f"2. Master Script Prep Time:     {t_script:.3f} seconds")
    print(f"3. Gujarati Audio Synthesis:    {t_audio:.2f} seconds (Narration: {audio_duration:.2f}s / {audio_duration/60:.2f} mins)")
    print(f"4. Manim 3D/2D Render Time:     {t_manim:.2f} seconds")
    print(f"5. Audio-Visual Composition:   {t_comp:.2f} seconds")
    print(f"6. FFmpeg NVENC GPU Encoding:   {t_encode:.2f} seconds (Speed: {audio_duration / t_encode:.1f}x real-time)")
    print("-" * 70)
    print(f"🌟 TOTAL FULL-LESSON RUN TIME: {t_total:.2f} seconds ({t_total/60:.2f} minutes)")
    print(f"🌟 FINAL VIDEO DURATION:       {audio_duration:.2f} seconds ({audio_duration/60:.2f} minutes)")
    print(f"🌟 FINAL MP4 FILE SIZE:         {file_size_mb:.2f} MB")
    print(f"🌟 VIDEO RESOLUTION & FPS:      1920x1080 @ 30 FPS (H.264 / yuv420p / AAC)")
    print("=" * 70)

    # 8. Calculate Realistic Estimates for 10, 50, and 165 Lessons
    time_per_lesson = t_total
    print("\n📈 REALISTIC BATCH GENERATION ESTIMATES (Based on Measured Full-Lesson Timings):")
    print(f"• 10 Full Lessons:   {(time_per_lesson * 10) / 60:.1f} Minutes (~{((time_per_lesson * 10) / 3600):.2f} Hours)")
    print(f"• 50 Full Lessons:   {(time_per_lesson * 50) / 60:.1f} Minutes (~{((time_per_lesson * 50) / 3600):.2f} Hours)")
    print(f"• 165 Full Lessons:  {(time_per_lesson * 165) / 60:.1f} Minutes (~{((time_per_lesson * 165) / 3600):.2f} Hours)")
    print("=" * 70)

if __name__ == "__main__":
    if "manim" not in sys.argv[0]:
        run_full_lesson_benchmark()
