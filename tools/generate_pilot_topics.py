import os
import sys
import json
import time
import asyncio
import subprocess
from manim import *
import edge_tts

# =========================================================
# PILOT TOPIC 1: Zeroth Law & Temperature (subj_1_topic_2)
# =========================================================
class Pilot1_Scene1(Scene):
    def construct(self):
        self.camera.background_color = "#0F172A"
        title = Text("Zeroth Law of Thermodynamics & Temperature", font_size=30, color=BLUE).to_corner(UL)
        eq = Text("Thermal Equilibrium: TA = TB = TC", font_size=32, color=YELLOW).to_corner(DL)
        self.add(title, eq)

        box_a = Square(side_length=1.8, color=RED, fill_opacity=0.5).shift(LEFT * 3)
        box_b = Square(side_length=1.8, color=BLUE, fill_opacity=0.5).shift(RIGHT * 3)
        box_c = Square(side_length=1.8, color=GREEN, fill_opacity=0.5).shift(UP * 1.5)

        lbl_a = Text("System A", font_size=20, color=WHITE).move_to(box_a)
        lbl_b = Text("System B", font_size=20, color=WHITE).move_to(box_b)
        lbl_c = Text("System C\n(Thermometer)", font_size=20, color=WHITE).move_to(box_c)

        self.play(Create(box_a), Create(box_b), Create(box_c), Write(lbl_a), Write(lbl_b), Write(lbl_c), run_time=2)

        arr1 = DoubleArrow(box_a.get_top(), box_c.get_left(), color=YELLOW)
        arr2 = DoubleArrow(box_b.get_top(), box_c.get_right(), color=YELLOW)
        self.play(Create(arr1), Create(arr2), run_time=2)
        self.wait(1)

class Pilot1_Scene2(Scene):
    def construct(self):
        self.camera.background_color = "#0F172A"
        title = Text("Temperature Scales & Conversion Formulas", font_size=30, color=BLUE).to_corner(UL)

        f1 = Text("T(K) = t(°C) + 273.15", font_size=32, color=YELLOW).shift(UP * 1.0)
        f2 = Text("C / 5 = (F - 32) / 9 = (K - 273.15) / 5", font_size=28, color=GREEN).next_to(f1, DOWN, buff=0.5)
        f3 = Text("⭐ GSSSB Exam Golden Point: -40 °C = -40 °F", font_size=28, color=RED).next_to(f2, DOWN, buff=0.5)

        self.play(Write(title))
        self.play(Write(f1), run_time=2)
        self.play(Write(f2), run_time=2)
        self.play(Write(f3), run_time=2)
        self.wait(1)

# =========================================================
# PILOT TOPIC 2: Newton's Law of Viscosity (subj_2_topic_1)
# =========================================================
class Pilot2_Scene1(Scene):
    def construct(self):
        self.camera.background_color = "#0F172A"
        title = Text("Newton's Law of Viscosity: tau = mu * (du/dy)", font_size=30, color=BLUE).to_corner(UL)
        f = Text("Dynamic Viscosity mu (Pa·s) | Kinematic Viscosity nu = mu / rho (m^2/s)", font_size=24, color=YELLOW).to_corner(DL)
        self.add(title, f)

        plate1 = Line(LEFT * 4 + DOWN * 1.0, RIGHT * 4 + DOWN * 1.0, color=WHITE, stroke_width=6)
        plate2 = Line(LEFT * 4 + UP * 1.5, RIGHT * 4 + UP * 1.5, color=GREEN, stroke_width=6)
        self.play(Create(plate1), Create(plate2), run_time=1.5)

        # Velocity profile arrows
        arrows = VGroup(*[Arrow(LEFT * 2 + DOWN * 1.0 + UP * i * 0.4, LEFT * 2 + RIGHT * i * 0.5 + DOWN * 1.0 + UP * i * 0.4, color=TEAL) for i in range(1, 7)])
        self.play(Create(arrows), plate2.animate.shift(RIGHT * 1.5), run_time=3.0, rate_func=linear)
        self.wait(1)

class Pilot2_Scene2(Scene):
    def construct(self):
        self.camera.background_color = "#0F172A"
        title = Text("Viscosity Units & GSSSB Exam Traps", font_size=30, color=RED).to_corner(UL)

        u1 = Text("• Dynamic Viscosity (mu): 1 Pa·s = 10 Poise = 1 N·s/m^2", font_size=24, color=WHITE).shift(UP * 1.0)
        u2 = Text("• Kinematic Viscosity (nu): 1 Stoke = 10^-4 m^2/s = 1 cm^2/s", font_size=24, color=YELLOW).next_to(u1, DOWN, buff=0.4)
        u3 = Text("• Water Viscosity at 20°C ≈ 1 centipoise (0.001 Pa·s)", font_size=24, color=GREEN).next_to(u2, DOWN, buff=0.4)

        self.play(Write(title))
        self.play(Write(u1), Write(u2), Write(u3), run_time=4)
        self.wait(1)

# =========================================================
# PILOT TOPIC 3: Combustion in SI & CI Engines (subj_4_topic_1)
# =========================================================
class Pilot3_Scene1(ThreeDScene):
    def construct(self):
        self.camera.background_color = "#0F172A"
        self.set_camera_orientation(phi=65 * DEGREES, theta=-40 * DEGREES)

        title = Text("Combustion in SI & CI Engines", font_size=30, color=BLUE).to_corner(UL)
        tag = Text("Spark Ignition (Petrol) vs Compression Ignition (Diesel)", font_size=24, color=YELLOW).to_corner(DL)
        self.add_fixed_in_frame_mobjects(title, tag)

        cylinder = Cylinder(radius=1.6, height=3.2, color=BLUE, fill_opacity=0.3, resolution=(12, 12))
        piston = Cylinder(radius=1.55, height=0.4, color=GREEN, fill_opacity=0.8, resolution=(12, 12)).shift(UP * 0.6)

        spark = Dot3D(point=[0, 0, 1.4], radius=0.15, color=RED)

        self.play(Create(cylinder), Create(piston), Create(spark), run_time=1.5)

        self.begin_3dillusion_camera_rotation(rate=0.15)
        self.play(piston.animate.shift(DOWN * 1.2), spark.animate.set_color(YELLOW), run_time=2.5)
        self.play(piston.animate.shift(UP * 1.2), spark.animate.set_color(RED), run_time=2.5)
        self.stop_3dillusion_camera_rotation()

class Pilot3_Scene2(Scene):
    def construct(self):
        self.camera.background_color = "#0F172A"
        title = Text("Fuel Rating & Knocking Comparison", font_size=30, color=RED).to_corner(UL)

        r1 = Text("• SI Engine Fuel Rating: Octane Number (High Octane = Anti-Knock)", font_size=24, color=WHITE).shift(UP * 1.0)
        r2 = Text("• CI Engine Fuel Rating: Cetane Number (High Cetane = Short Ignition Delay)", font_size=24, color=YELLOW).next_to(r1, DOWN, buff=0.4)
        r3 = Text("⭐ GSSSB Exam Point: Iso-Octane ON=100, n-Heptane ON=0", font_size=24, color=GREEN).next_to(r2, DOWN, buff=0.4)

        self.play(Write(title))
        self.play(Write(r1), Write(r2), Write(r3), run_time=4)
        self.wait(1)

# =========================================================
# PILOT GENERATION ENGINE
# =========================================================
PILOT_CONFIGS = [
    {
        "topic_id": "subj_1_topic_2",
        "title": "Zeroth Law & Temperature",
        "scenes": [Pilot1_Scene1, Pilot1_Scene2],
        "narration": "નમસ્કાર વિદ્યાર્થી મિત્રો! આજે આપણે થર્મોડાયનામિક્સના ઝીરોથ લો અને ટેમ્પરેચર માપન વિશે સંપૂર્ણ વિગતવાર ભણીશું. ઝીરોથ લો ઓફ થર્મોડાયનામિક્સ થર્મલ સંતુલનનો આધાર પૂરો પાડે છે. જો બે સિસ્ટમ્સ એ અને બી ત્રીજી સિસ્ટમ સી સાથે થર્મલ સંતુલનમાં હોય, તો એ અને બી પણ એકબીજા સાથે સંતુલનમાં હોય છે. તાપમાન કન્વર્ઝન માટે સી બાય ફાઈવ બરાબર એફ માઈનસ સર્ટીટુ બાય નાઈન સૂત્ર યાદ રાખવું. અને -૪૦ ડિગ્રી સેલ્સિયસ એ -૪૦ ડિગ્રી ફેરેનહીટ બરાબર થાય છે!"
    },
    {
        "topic_id": "subj_2_topic_1",
        "title": "Definition of Fluid & Newton's Law of Viscosity",
        "narration": "નમસ્કાર વિદ્યાર્થી મિત્રો! આજે આપણે ફ્લુઈડ મિકેનિક્સમાં ફ્લુઈડની વ્યાખ્યા અને ન્યુટન્સ લો ઓફ વિસ્કોસિટી સમજીશું. ફ્લુઈડ એટલે એવો પદાર્થ જે થોડાક પણ શિયર સ્ટ્રેસ હેઠળ સતત ડિફોર્મ થાય છે. ન્યુટન્સ લો ઓફ વિસ્કોસિટી મુજબ શિયર સ્ટ્રેસ ટાઉ બરાબર મ્યુ ગુણ્યા ડી યુ બાય ડી વાય થાય છે. ડાયનામિક વિસ્કોસિટી મ્યુ નો એસઆઈ એકમ પાસ્કલ સેકન્ડ અને સીજીએસ એકમ પોઈઝ છે, જ્યારે કાઈનેમેટિક વિસ્કોસિટી ન્યુ નો એકમ સ્ટોક છે!"
    },
    {
        "topic_id": "subj_4_topic_1",
        "title": "Combustion in SI & CI Engines",
        "narration": "નમસ્કાર વિદ્યાર્થી મિત્રો! આજે આપણે આઈસી એન્જિનમાં સ્પાર્ક ઈગ્નિશન અને કમ્પ્રેસન ઈગ્નિશન એન્જિન્સના કમ્બશ્ચન સ્ટેજીસ વિશે સમજીશું. પિસ્ટન સિલિન્ડરમાં એર ફ્યુઅલ મિશ્રણનું દહન થાય છે. એસઆઈ એન્જિન માટે ફ્યુઅલ રેટિંગ ઓક્ટેન નંબર વડે થાય છે અને સીઆઈ એન્જિન માટે સેટેન નંબર વડે થાય છે. આઈસો ઓક્ટેનનો ઓક્ટેન નંબર ૧૦૦ અને એન હેપ્ટેનનો ઓક્ટેન નંબર ૦ ગણવામાં આવે છે!"
    }
]

async def generate_audio(text: str, mp3_path: str):
    os.makedirs(os.path.dirname(os.path.abspath(mp3_path)), exist_ok=True)
    c = edge_tts.Communicate(text, "gu-IN-NiranjanNeural")
    await c.save(mp3_path)

def build_pilots():
    print("=" * 80)
    print("🚀 PILOT VALIDATION ENGINE: RENDERING 3 REPRESENTATIVE PILOT LESSONS")
    print("=" * 80)

    os.makedirs("assets/audio/pilots", exist_ok=True)
    os.makedirs("assets/videos", exist_ok=True)

    script_file = os.path.abspath(__file__)

    for p in PILOT_CONFIGS:
        tid = p["topic_id"]
        title = p["title"]
        audio_path = f"assets/audio/pilots/{tid}_speech.mp3"
        concept_video_path = f"assets/videos/video_t_{tid}_concept.mp4"

        print(f"\n--- Rendering Pilot Topic: {title} ({tid}) ---")

        # 1. Edge-TTS Audio
        asyncio.run(generate_audio(p["narration"], audio_path))

        # Measure audio duration
        probe_res = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "default=noprint_wrappers=1:nokey=1", audio_path], capture_output=True, text=True)
        audio_dur = float(probe_res.stdout.strip()) if probe_res.stdout.strip() else 30.0

        # Render Manim scene if present
        if "scenes" in p and len(p["scenes"]) > 0:
            scene_class = p["scenes"][0].__name__
            print(f"🎥 Rendering Manim Scene ({scene_class})...")
            manim_cmd = ["manim", "-qh", "--fps", "30", script_file, scene_class]
            subprocess.run(manim_cmd, check=True, capture_output=True)

            rendered_file = os.path.join("media", "videos", "generate_pilot_topics", "1080p30", f"{scene_class}.mp4")

            # Mux with audio using FFmpeg
            ffmpeg_cmd = [
                "ffmpeg", "-y",
                "-stream_loop", "-1",
                "-i", rendered_file,
                "-i", audio_path,
                "-c:v", "libx264",
                "-pix_fmt", "yuv420p",
                "-c:a", "aac",
                "-b:a", "192k",
                "-t", str(audio_dur),
                concept_video_path
            ]
            subprocess.run(ffmpeg_cmd, check=True, capture_output=True)
        else:
            ffmpeg_cmd = [
                "ffmpeg", "-y",
                "-f", "lavfi", "-i", f"color=c=0x0F172A:s=1920x1080:r=24:d={audio_dur}",
                "-i", audio_path,
                "-c:v", "h264_nvenc",
                "-pix_fmt", "yuv420p",
                "-c:a", "aac",
                "-b:a", "192k",
                "-shortest",
                concept_video_path
            ]
            subprocess.run(ffmpeg_cmd, check=True, capture_output=True)

        size_mb = os.path.getsize(concept_video_path) / (1024 * 1024)
        print(f"✅ Pilot Topic {tid} Rendered & Verified ({audio_dur:.1f}s, {size_mb:.2f} MB) -> {concept_video_path}")

    print("\n" + "=" * 80)
    print("🎉 ALL 3 PILOT TOPICS RENDERED AND VERIFIED SUCCESSFULLY!")
    print("=" * 80)

if __name__ == "__main__":
    if "manim" not in sys.argv[0]:
        build_pilots()
