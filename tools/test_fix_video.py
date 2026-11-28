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
    image = Image.new("RGB", (width, height), color=(15, 23, 42)) # Slate dark background
    draw = ImageDraw.Draw(image)

    try:
        title_font = ImageFont.truetype("arial.ttf", 54)
        subtitle_font = ImageFont.truetype("arial.ttf", 36)
        formula_font = ImageFont.truetype("arial.ttf", 52)
    except:
        title_font = ImageFont.load_default()
        subtitle_font = ImageFont.load_default()
        formula_font = ImageFont.load_default()

    # Draw Header Line & Title
    draw.rectangle([100, 100, 1820, 106], fill=(37, 99, 235)) # Blue accent line
    draw.text((100, 130), title_text, fill=(248, 250, 252), font=title_font)
    draw.text((100, 220), subtitle_text, fill=(148, 163, 184), font=subtitle_font)

    # Draw Formula Box
    draw.rectangle([100, 320, 1820, 520], fill=(30, 41, 59), outline=(34, 197, 94), width=4)
    draw.text((150, 390), f"Formula: {formula_text}", fill=(250, 204, 21), font=formula_font)

    # Draw Teacher Key Points Box
    draw.rectangle([100, 580, 1820, 920], fill=(30, 41, 59), outline=(51, 65, 85), width=2)
    draw.text((140, 620), "• 1. Heat Energy Supplied = Q", fill=(226, 232, 240), font=subtitle_font)
    draw.text((140, 700), "• 2. Change in Internal Energy = dU", fill=(226, 232, 240), font=subtitle_font)
    draw.text((140, 780), "• 3. Work Done by System = W", fill=(226, 232, 240), font=subtitle_font)
    draw.text((140, 850), "• Concept: Energy cannot be created or destroyed!", fill=(34, 197, 94), font=subtitle_font)

    image.save(output_image_path)
    print(f"🖼️ Slide Image rendered: {output_image_path}")

async def render_lecture_demo():
    os.makedirs("assets/videos", exist_ok=True)
    os.makedirs("assets/audio", exist_ok=True)

    topic_id = "thermo_01"
    img_path = f"assets/audio/{topic_id}_slide.png"
    audio_path = f"assets/audio/{topic_id}_speech.mp3"
    out_video_path = f"assets/videos/{topic_id}_test.mp4"
    final_target = f"assets/videos/{topic_id}_final.mp4"

    # 1. Create Slide Image
    create_slide_image(
        "1. Zeroth Law & First Law of Thermodynamics",
        "Q = dU + W",
        "Subject: Thermodynamics | Coaching Class Explanation",
        img_path
    )

    # 2. Conversational Gujarati Teacher Script (Natural Teaching Tone)
    teacher_script = (
        "ચાલો મિત્રો, આજે આપણે થર્મોડાયનામિક્સનો એકદમ રસપ્રદ અને મહત્વનો નિયમ સમજીએ! "
        "જોજો હોં, જ્યારે પણ આપણે કોઈ સિસ્ટમને બહારથી હીટ એટલે કે ઉષ્મા આપીએ છીએ, જેને આપણે ક્યુ કહીશું! "
        "ત્યારે એ ઉષ્માનું શું થાય છે? એમાંથી થોડી ઉર્જા સિસ્ટમ પોતાની આંતરિક ઉર્જા વધારવામાં વાપરે છે, એટલે કે ડેલ્ટા યુ! "
        "અને બાકીની ઉર્જામાંથી બહાર કાર્ય થાય છે, એટલે કે વર્ક ડન ડબલ્યુ! "
        "એટલે જ આપણું સૂત્ર બને છે: ક્યુ બરાબર ડેલ્ટા યુ વત્તા ડબલ્યુ! "
        "આ નિયમ બીજું કાંઈ નથી પણ અસલી લો ઓફ કન્ઝર્વેશન ઓફ એનર્જી છે. આ સમીકરણ મગજમાં ફિટ કરી લેજો, પરીક્ષામાં આના પરથી રોકડા માર્ક્સ મળશે!"
    )

    print("🎙️ Generating Natural Gujarati Teacher AI Audio...")
    communicate = edge_tts.Communicate(teacher_script, "gu-IN-NiranjanNeural", rate="-2%")
    await communicate.save(audio_path)

    # 3. Combine with MoviePy forcing yuv420p pixel format
    audio_clip = AudioFileClip(audio_path)
    image_clip = ImageClip(img_path).with_duration(audio_clip.duration)
    video = image_clip.with_audio(audio_clip)

    print(f"🎥 Rendering Video with YUV420P codec compatibility -> {out_video_path}...")

    ffmpeg_params = ["-pix_fmt", "yuv420p"]

    video.write_videofile(
        out_video_path,
        fps=24,
        codec="libx264",
        audio_codec="aac",
        ffmpeg_params=ffmpeg_params,
        threads=4,
        logger=None
    )

    audio_clip.close()
    image_clip.close()
    video.close()

    if os.path.exists(final_target):
        os.remove(final_target)
    os.rename(out_video_path, final_target)
    print(f"🎉 Fully Fixed Video Ready: {final_target}")

if __name__ == "__main__":
    asyncio.run(render_lecture_demo())
