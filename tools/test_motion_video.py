import os
import sys
import math
import asyncio
import numpy as np
from PIL import Image, ImageDraw, ImageFont
import edge_tts
from moviepy import VideoClip, AudioFileClip

def draw_mechanical_frame(t: float) -> np.ndarray:
    """
    Renders a dynamic 1080p frame with a rotating gear, reciprocating piston, and moving label.
    """
    width, height = 1920, 1080
    image = Image.new("RGB", (width, height), color=(15, 23, 42)) # Slate dark #0F172A
    draw = ImageDraw.Draw(image)

    try:
        font_large = ImageFont.truetype("arial.ttf", 52)
        font_med = ImageFont.truetype("arial.ttf", 36)
        font_small = ImageFont.truetype("arial.ttf", 28)
    except:
        font_large = ImageFont.load_default()
        font_med = ImageFont.load_default()
        font_small = ImageFont.load_default()

    # 1. Header Banner
    draw.rectangle([80, 80, 1840, 86], fill=(37, 99, 235))
    draw.text((80, 110), "GSSSB AAE Mechanical Engineering", fill=(248, 250, 252), font=font_large)
    draw.text((80, 180), "Topic: Reciprocating Engine & Thermodynamic Cycle Motion", fill=(148, 163, 184), font=font_med)

    # 2. Draw Rotating Flywheel / Gear on Left (Center: 500, 600)
    cx, cy, radius = 500, 600, 180
    angle_rad = t * 3.0 # Rotate with time

    # Draw Flywheel Outer Circle
    draw.ellipse([cx - radius, cy - radius, cx + radius, cy + radius], outline=(59, 130, 246), width=6)
    draw.ellipse([cx - 30, cy - 30, cx + 30, cy + 30], fill=(234, 179, 8)) # Center hub

    # Draw Rotating Spokes (4 spokes)
    for i in range(4):
        spoke_angle = angle_rad + (i * math.pi / 2)
        sx = cx + int(radius * math.cos(spoke_angle))
        sy = cy + int(radius * math.sin(spoke_angle))
        draw.line([cx, cy, sx, sy], fill=(239, 68, 68), width=5)

    # 3. Draw Reciprocating Piston on Right (Piston movement synced with rotation)
    piston_x = 1100 + int(120 * math.cos(angle_rad))
    piston_y = 600

    # Cylinder Body
    draw.rectangle([950, 520, 1550, 680], outline=(100, 116, 139), width=4)
    # Piston Head
    draw.rectangle([piston_x - 60, 530, piston_x + 60, 670], fill=(34, 197, 94), outline=(22, 163, 74), width=3)
    # Connecting Rod
    draw.line([cx + int(radius * math.cos(angle_rad)), cy + int(radius * math.sin(angle_rad)), piston_x, piston_y], fill=(250, 204, 21), width=6)

    # 4. Animated Formula Label
    slide_offset = int(10 * math.sin(t * 4))
    draw.rectangle([100, 880 + slide_offset, 1820, 980 + slide_offset], fill=(30, 41, 59), outline=(34, 197, 94), width=3)
    draw.text((140, 905 + slide_offset), f"Mechanical Motion: t = {t:.2f}s | Work Done W = ∫ P dV", fill=(250, 204, 21), font=font_med)

    return np.array(image)

async def generate_motion_demo():
    os.makedirs("assets/videos", exist_ok=True)
    os.makedirs("assets/audio", exist_ok=True)

    audio_path = "assets/audio/motion_demo_speech.mp3"
    out_video_path = "assets/videos/thermo_01_final.mp4"

    script_text = "નમસ્કાર. આ એનિમેશનમાં તમે એન્જિન સિલિન્ડરમાં પિસ્ટનનું મોશન અને ફ્લાયવ્હીલનું રોટેશન જોઈ શકો છો. થર્મોડાયનામિક્સમાં આ વર્કિંગ સિદ્ધાંત ખૂબ જ મહત્વનો છે."

    print("🎙️ Generating Gujarati AI Audio...")
    communicate = edge_tts.Communicate(script_text, "gu-IN-NiranjanNeural")
    await communicate.save(audio_path)

    audio_clip = AudioFileClip(audio_path)
    duration = audio_clip.duration

    print(f"🎥 Rendering 1080p Mechanical Motion Video ({duration:.1f}s)...")

    # Create VideoClip from frame generator
    video_clip = VideoClip(lambda t: draw_mechanical_frame(t), duration=duration)
    final_video = video_clip.with_audio(audio_clip)

    final_video.write_videofile(
        out_video_path,
        fps=24,
        codec="libx264",
        audio_codec="aac",
        ffmpeg_params=["-pix_fmt", "yuv420p"],
        threads=4,
        logger=None
    )

    audio_clip.close()
    video_clip.close()
    final_video.close()

    print(f"🎉 Mechanical Motion Video Ready: {out_video_path}")

if __name__ == "__main__":
    import numpy as np
    asyncio.run(generate_motion_demo())
