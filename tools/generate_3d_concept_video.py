import os
import sys
import json
import asyncio
import subprocess
import shutil
from manim import *
from moviepy import VideoFileClip, AudioFileClip, concatenate_videoclips

try:
    import edge_tts
except ImportError:
    print("⚠️ 'edge-tts' package is not installed. Install using: pip install edge-tts")

# =========================================================
# MANIM 3D CONCEPT SCENE CLASS (ThreeDScene)
# =========================================================
class Concept3DScene(ThreeDScene):
    def construct(self):
        self.camera.background_color = "#0F172A"

        # 1. 3D Camera Setup
        self.set_camera_orientation(phi=70 * DEGREES, theta=-45 * DEGREES)

        title_text = os.getenv("CURRENT_TITLE", "Thermodynamic Systems & Control Volume")
        formula_text = os.getenv("CURRENT_FORMULA", r"Q = \Delta U + W")

        # Fixed 2D Header Overlay
        title = Text(title_text, font_size=32, color=BLUE).to_corner(UL)
        self.add_fixed_in_frame_mobjects(title)

        # 2. 3D Control Volume Geometry (3D Cylinder + Piston)
        cylinder = Cylinder(radius=1.5, height=3.2, color=BLUE, fill_opacity=0.25)
        piston = Cylinder(radius=1.45, height=0.4, color=GREEN, fill_opacity=0.8).shift(UP * 0.8)

        # 3D Dashed Boundary Rings
        boundary_top = DashedVMobject(Circle(radius=1.55, color=YELLOW)).shift(UP * 1.6)
        boundary_bottom = DashedVMobject(Circle(radius=1.55, color=YELLOW)).shift(DOWN * 1.6)

        # 3. 3D Scene Animation
        self.play(Create(cylinder), Create(boundary_top), Create(boundary_bottom), run_time=2)
        self.play(Create(piston), run_time=1.5)

        # 4. Smooth 3D Camera Orbit
        self.begin_3dillusion_camera_rotation(rate=0.15)

        # Piston motion animation
        self.play(piston.animate.shift(DOWN * 1.2), run_time=2)
        self.play(piston.animate.shift(UP * 1.2), run_time=2)

        self.stop_3dillusion_camera_rotation()

        # Fixed 2D Formula Overlay
        equation = Text(formula_text, font_size=36, color=YELLOW).to_corner(DL)
        box = SurroundingRectangle(equation, color=GREEN, buff=0.2)
        self.add_fixed_in_frame_mobjects(equation, box)

        self.wait(3)

# =========================================================
# AI GUJARATI VOICEOVER GENERATOR
# =========================================================
async def generate_gujarati_audio(text: str, output_mp3: str, voice: str = "gu-IN-NiranjanNeural"):
    os.makedirs(os.path.dirname(os.path.abspath(output_mp3)), exist_ok=True)
    communicate = edge_tts.Communicate(text, voice)
    await communicate.save(output_mp3)

# =========================================================
# RENDER SINGLE TOPIC 3D CONCEPT VIDEO
# =========================================================
def render_topic_3d_video(topic_id: str, title: str, formula: str, script_text: str, output_path: str):
    temp_audio = f"assets/audio/{topic_id}_speech.mp3"

    print(f"🎙️ Generating Gujarati AI Audio for {topic_id}...")
    asyncio.run(generate_gujarati_audio(script_text, temp_audio))

    os.environ["CURRENT_TITLE"] = title
    os.environ["CURRENT_FORMULA"] = formula

    script_file = os.path.abspath(__file__)
    script_name = os.path.splitext(os.path.basename(script_file))[0]
    scene_name = "Concept3DScene"

    print(f"🎥 Rendering 3D Manim Animation for {topic_id}...")
    manim_cmd = ["manim", "-qh", "--fps", "30", script_file, scene_name]
    subprocess.run(manim_cmd, check=True, capture_output=True)

    rendered_manim = os.path.join("media", "videos", script_name, "1080p30", f"{scene_name}.mp4")

    if not os.path.exists(rendered_manim):
        print(f"❌ Manim 3D rendering failed for {topic_id}")
        return False

    print(f"🔄 Compositing 3D Visuals & Gujarati Narration -> {output_path}...")
    audio_clip = AudioFileClip(temp_audio)
    video_clip = VideoFileClip(rendered_manim)

    if audio_clip.duration > video_clip.duration:
        freeze_duration = audio_clip.duration - video_clip.duration
        last_frame = video_clip.to_ImageClip(t=max(0, video_clip.duration - 0.1)).with_duration(freeze_duration)
        video_clip = concatenate_videoclips([video_clip, last_frame])
    elif video_clip.duration > audio_clip.duration:
        video_clip = video_clip.subclip(0, audio_clip.duration)

    final_video = video_clip.with_audio(audio_clip)

    os.makedirs(os.path.dirname(os.path.abspath(output_path)), exist_ok=True)

    try:
        final_video.write_videofile(
            output_path,
            fps=30,
            codec="libx264",
            audio_codec="aac",
            ffmpeg_params=["-pix_fmt", "yuv420p"],
            threads=8,
            logger=None
        )
    except Exception as e:
        print(f"❌ Compositing error: {e}")
        return False

    video_clip.close()
    audio_clip.close()
    final_video.close()

    print(f"🎉 3D Concept Video Completed & Verified: {output_path}")
    return True

if __name__ == "__main__":
    if "manim" not in sys.argv[0]:
        demo_topic = "thermo_01"
        demo_title = "Thermodynamic Systems & Control Volume"
        demo_formula = r"Q = \Delta U + W"
        demo_script = "ચાલો મિત્રો! હવે આપણે પિસ્ટન સિલિન્ડર કંટ્રોલ વોલ્યુમ સિસ્ટમને ત્રણ પરિમાણમાં સમજીએ. સિલિન્ડરની અંદર પિસ્ટન ઉપર અને નીચે ગતિ કરે છે, અને સિસ્ટમ બાઉન્ડ્રીમાંથી એનર્જી ટ્રાન્સફર થાય છે."
        demo_output = "assets/videos/thermo_01_3d_demo.mp4"

        render_topic_3d_video(demo_topic, demo_title, demo_formula, demo_script, demo_output)
