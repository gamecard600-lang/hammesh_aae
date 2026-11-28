import os
import asyncio
from PIL import Image, ImageDraw, ImageFont
import edge_tts
from moviepy import ImageClip, AudioFileClip

def create_slide_image(title_text: str, formula_text: str, subtitle_text: str, output_image_path: str):
    """
    Renders a crisp 1080p Dark Mode Lecture Slide Image using PIL.
    """
    width, height = 1920, 1080
    image = Image.new("RGB", (width, height), color=(15, 23, 42)) # Slate dark background #0F172A
    draw = ImageDraw.Draw(image)

    # Try loading system font or fallback
    try:
        title_font = ImageFont.truetype("arial.ttf", 54)
        subtitle_font = ImageFont.truetype("arial.ttf", 36)
        formula_font = ImageFont.truetype("arial.ttf", 48)
    except:
        title_font = ImageFont.load_default()
        subtitle_font = ImageFont.load_default()
        formula_font = ImageFont.load_default()

    # Draw Header Line
    draw.rectangle([100, 120, 1820, 126], fill=(37, 99, 235)) # Blue accent line #2563EB

    # Draw Title
    draw.text((100, 150), title_text, fill=(248, 250, 252), font=title_font)

    # Draw Subtitle
    draw.text((100, 240), subtitle_text, fill=(148, 163, 184), font=subtitle_font)

    # Draw Formula Container Box
    draw.rectangle([100, 340, 1820, 540], fill=(30, 41, 59), outline=(34, 197, 94), width=4) # Green outline #22C55E

    # Draw Formula Text
    draw.text((150, 410), f"Formula: {formula_text}", fill=(250, 204, 21), font=formula_font) # Yellow text #FACC15

    # Draw Key Points Box
    draw.rectangle([100, 600, 1820, 920], fill=(30, 41, 59), outline=(51, 65, 85), width=2)
    draw.text((140, 640), "• GSSSB AAE Mechanical Syllabus Concept", fill=(226, 232, 240), font=subtitle_font)
    draw.text((140, 720), "• Energy Conservation Principle (Q = dU + W)", fill=(226, 232, 240), font=subtitle_font)
    draw.text((140, 800), "• 100% Offline Audio-Visual Lecture with Gujarati AI Voice", fill=(34, 197, 94), font=subtitle_font)

    image.save(output_image_path)
    print(f"🖼️ Slide Image rendered: {output_image_path}")

async def render_lecture_demo(topic_id: str, title: str, formula: str, subtitle: str, script_text: str):
    """
    Renders a complete lecture video with slide image and Gujarati AI voiceover.
    """
    os.makedirs("assets/videos", exist_ok=True)
    os.makedirs("assets/audio", exist_ok=True)

    img_path = f"assets/audio/{topic_id}_slide.png"
    audio_path = f"assets/audio/{topic_id}_speech.mp3"
    out_video_path = f"assets/videos/{topic_id}_demo.mp4"

    # 1. Render Slide Image
    create_slide_image(title, formula, subtitle, img_path)

    # 2. Generate Gujarati Audio
    print(f"🎙️ Generating Gujarati AI Audio for {topic_id}...")
    communicate = edge_tts.Communicate(script_text, "gu-IN-NiranjanNeural")
    await communicate.save(audio_path)
    print(f"✅ Audio saved: {audio_path}")

    # 3. Combine Slide Image and Audio with MoviePy
    audio_clip = AudioFileClip(audio_path)
    image_clip = ImageClip(img_path).with_duration(audio_clip.duration)
    video = image_clip.with_audio(audio_clip)

    print(f"🎥 Rendering MP4 Video ({audio_clip.duration:.1f}s) -> {out_video_path}...")
    video.write_videofile(
        out_video_path,
        fps=24,
        codec="libx264",
        audio_codec="aac",
        threads=4,
        logger=None
    )

    audio_clip.close()
    image_clip.close()
    video.close()

    # Safely replace _final.mp4 or copy
    final_target = f"assets/videos/{topic_id}_final.mp4"
    try:
        if os.path.exists(final_target):
            os.remove(final_target)
        os.rename(out_video_path, final_target)
        print(f"🎉 Fully Rendered Video Ready: {final_target}\n")
    except Exception as err:
        print(f"🎉 Fully Rendered Video Ready at: {out_video_path} (note: {err})\n")

async def main():
    # Demo Topic 1: Thermodynamics
    await render_lecture_demo(
        topic_id="thermo_01",
        title="1. Zeroth Law & First Law of Thermodynamics",
        formula="Q = dU + W",
        subtitle="Subject: Thermodynamics | GSSSB AAE Prep",
        script_text="નમસ્કાર વિદ્યાર્થી મિત્રો. આજે આપણે થર્મોડાયનામિક્સના પ્રથમ નિયમ ક્યુ બરાબર ડેલ્ટા યુ વત્તા ડબલ્યુ વિશે ભણીશું. પ્રથમ નિયમ એ ઉર્જા સંરક્ષણનો સિદ્ધાંત દર્શાવે છે. સિસ્ટમને આપેલી કુલ ઉષ્મા ક્યુ એ આંતરિક ઉર્જામાં ફેરફાર અને થયેલા કાર્યના સરવાળા બરાબર હોય છે."
    )

    # Demo Topic 2: Fluid Mechanics
    await render_lecture_demo(
        topic_id="fluid_01",
        title="2. Properties of Fluids & Continuity Equation",
        formula="A1 * V1 = A2 * V2",
        subtitle="Subject: Fluid Mechanics | GSSSB AAE Prep",
        script_text="નમસ્કાર. આજના લેક્ચરમાં આપણે ફ્લુઈડ મેકેનિક્સ અને કન્ટીન્યુઈટી ઈક્વેશન વિશે શીખીશું. કન્ટીન્યુઈટી ઈક્વેશન માસ કન્ઝર્વેશન એટલે કે દળ સંરક્ષણના સિદ્ધાંત પર કાર્ય કરે છે. આ એ વન વન બરાબર આ એ ટુ વ ટુ વડે દર્શાવી શકાય છે."
    )

if __name__ == "__main__":
    asyncio.run(main())
