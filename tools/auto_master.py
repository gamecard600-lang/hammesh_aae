import os
import sys
import json
import asyncio
import subprocess
import shutil
from manim import *
try:
    from moviepy import VideoFileClip, AudioFileClip, concatenate_videoclips
except ImportError:
    from moviepy.editor import VideoFileClip, AudioFileClip, concatenate_videoclips

try:
    import edge_tts
except ImportError:
    print("⚠️ 'edge-tts' package is not installed. Install using: pip install edge-tts")

# =========================================================
# 1. AI GUJARATI VOICE GENERATOR (Edge TTS)
# =========================================================
async def generate_gujarati_audio(text: str, output_mp3: str, voice: str = "gu-IN-NiranjanNeural"):
    """
    Generates clear, natural Gujarati AI voiceover using Microsoft Edge TTS.
    """
    os.makedirs(os.path.dirname(os.path.abspath(output_mp3)), exist_ok=True)
    communicate = edge_tts.Communicate(text, voice)
    await communicate.save(output_mp3)

# =========================================================
# 2. MANIM ANIMATION CLASS
# =========================================================
class AutoTopicAnimation(Scene):
    def construct(self):
        self.camera.background_color = "#1E1E1E"

        title_text = os.getenv("CURRENT_TITLE", "Mechanical Engineering")
        formula_text = os.getenv("CURRENT_FORMULA", r"Q = \Delta U + W")

        # 1. Title Animation
        title = Text(title_text, font_size=36, color=BLUE).to_edge(UP)
        self.play(Write(title), run_time=2)
        self.wait(1)

        # 2. Formula Animation
        equation = MathTex(formula_text, font_size=52, color=YELLOW).next_to(title, DOWN, buff=0.8)
        self.play(Write(equation), run_time=2)

        # Highlight Box
        box = SurroundingRectangle(equation, color=GREEN, buff=0.25, corner_radius=0.1)
        self.play(Create(box))

        # Hold visual state for audio sync
        self.wait(5)

# =========================================================
# 3. THE MASTER AUTOMATION PIPELINE
# =========================================================
def run_full_automation(json_file="assets/syllabus_data.json", output_folder="assets/videos"):
    if not os.path.exists(json_file):
        print(f"❌ JSON dataset missing: {json_file}")
        return

    os.makedirs(output_folder, exist_ok=True)

    with open(json_file, 'r', encoding='utf-8') as f:
        topics = json.load(f)

    total_topics = len(topics)
    print(f"🚀 100% Auto Pipeline Started for {total_topics} Topics...\n")

    script_file = os.path.abspath(__file__)
    script_name = os.path.splitext(os.path.basename(script_file))[0]
    scene_name = "AutoTopicAnimation"

    successful = 0
    skipped = 0
    failed = 0

    for index, topic in enumerate(topics, 1):
        topic_id = topic.get("id") or topic.get("topic_id", f"topic_{index}")
        title = topic.get("title", "Mechanical Concept")
        formula = topic.get("formula", r"P = \text{const}")
        script = topic.get("gujarati_script", f"આજે આપણે {title} વિશે વાત કરીશું.")

        temp_audio_file = f"temp_audio_{topic_id}.mp3"
        final_video_path = os.path.join(output_folder, f"{topic_id}_final.mp4")

        print("-" * 60)
        print(f"⚙️ Processing [{index}/{total_topics}]: {title} ({topic_id})")

        # Resume Capability: Skip if already rendered
        if os.path.exists(final_video_path):
            print(f"⏩ Video already exists: {final_video_path} -> Skipping.")
            skipped += 1
            continue

        try:
            # Step A: Generate Gujarati AI Voiceover
            print(f"🎙️ Generating Gujarati AI Audio for {topic_id}...")
            asyncio.run(generate_gujarati_audio(script, temp_audio_file))

            # Step B: Generate Manim Video
            os.environ["CURRENT_TITLE"] = title
            os.environ["CURRENT_FORMULA"] = formula

            manim_command = ["manim", "-qh", "--fps", "30", script_file, scene_name]
            subprocess.run(manim_command, check=True, capture_output=True)

            manim_generated_video = os.path.join(
                "media", "videos", script_name, "1080p30", f"{scene_name}.mp4"
            )

            if not os.path.exists(manim_generated_video):
                print(f"❌ Error: Manim video missing at {manim_generated_video}")
                failed += 1
                continue

            # Step C: Sync Audio & Video with MoviePy GPU Acceleration
            print(f"🔄 Merging Audio & Video with NVENC GPU...")
            video_clip = VideoFileClip(manim_generated_video)
            audio_clip = AudioFileClip(temp_audio_file)

            if audio_clip.duration > video_clip.duration:
                freeze_duration = audio_clip.duration - video_clip.duration
                last_frame = video_clip.to_ImageClip(t=max(0, video_clip.duration - 0.1)).with_duration(freeze_duration)
                video_clip = concatenate_videoclips([video_clip, last_frame])
            elif video_clip.duration > audio_clip.duration:
                video_clip = video_clip.subclip(0, audio_clip.duration)

            final_video = video_clip.with_audio(audio_clip)

            try:
                final_video.write_videofile(
                    final_video_path,
                    fps=30,
                    codec="libx264",
                    audio_codec="aac",
                    ffmpeg_params=["-pix_fmt", "yuv420p"],
                    threads=8,
                    logger=None
                )
            except Exception as render_err:
                print(f"⚠️ Video rendering error ({render_err}). Retrying with libx264...")
                final_video.write_videofile(
                    final_video_path,
                    fps=30,
                    codec="libx264",
                    audio_codec="aac",
                    ffmpeg_params=["-pix_fmt", "yuv420p"],
                    threads=4,
                    logger=None
                )

            video_clip.close()
            audio_clip.close()
            if final_video: final_video.close()

            # Clean up temporary audio file
            if os.path.exists(temp_audio_file):
                os.remove(temp_audio_file)

            print(f"✅ FINAL READY: {final_video_path}")
            successful += 1

        except Exception as e:
            print(f"❌ Error rendering {topic_id}: {e}")
            failed += 1

    print("=" * 60)
    print(f"🎉 MISSION ACCOMPLISHED! Total: {total_topics} | Success: {successful} | Skipped: {skipped} | Failed: {failed}")
    print("=" * 60)

if __name__ == "__main__":
    if "manim" not in sys.argv[0]:
        run_full_automation()
