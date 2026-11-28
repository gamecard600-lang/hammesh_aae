import os
import sys
import json
import shutil
import subprocess
from manim import *
try:
    from moviepy import VideoFileClip, AudioFileClip, concatenate_videoclips
except ImportError:
    from moviepy.editor import VideoFileClip, AudioFileClip, concatenate_videoclips

# =======================================================
# PART 1: DYNAMIC MANIM ANIMATION
# =======================================================
class DynamicTopicAnimation(Scene):
    def construct(self):
        self.camera.background_color = "#1E1E1E"

        # Receive dynamic topic parameters from Environment Variables
        title_text = os.getenv("CURRENT_TITLE", "Mechanical Engineering")
        formula_text = os.getenv("CURRENT_FORMULA", r"E = mc^2")

        # 1. Render Topic Title
        title = Text(title_text, font_size=38, color=BLUE).to_edge(UP)
        self.play(Write(title), run_time=2)
        self.wait(1)

        # 2. Render Math Formula / Equation
        equation = MathTex(formula_text, font_size=52, color=YELLOW).next_to(title, DOWN, buff=0.8)
        self.play(Write(equation), run_time=2)

        # Highlight Box around final formula
        box = SurroundingRectangle(equation, color=GREEN, buff=0.25, corner_radius=0.1)
        self.play(Create(box))

        # Hold final visual state
        self.wait(2)


# =======================================================
# PART 2: THE BULK AUTOMATION LOOP (JSON + Audio Sync + GPU + Auto-Copy)
# =======================================================
def run_bulk_pipeline(json_file="assets/syllabus_data.json", output_folder="final_lectures", flutter_assets_dir="assets/videos"):
    if not os.path.exists(json_file):
        # Fallback to tools/syllabus_data.json if assets/ version missing
        json_file = "tools/syllabus_data.json"
        if not os.path.exists(json_file):
            print(f"❌ Error: JSON syllabus database missing: {json_file}")
            return

    os.makedirs(output_folder, exist_ok=True)
    os.makedirs(flutter_assets_dir, exist_ok=True)

    with open(json_file, 'r', encoding='utf-8') as f:
        topics = json.load(f)

    total_topics = len(topics)
    print(f"🚀 Found {total_topics} Topics in dataset. Starting Bulk Generation Pipeline...\n")

    script_file = os.path.abspath(__file__)
    script_name = os.path.splitext(os.path.basename(script_file))[0]
    scene_name = "DynamicTopicAnimation"

    successful = 0
    skipped = 0
    failed = 0

    for index, topic in enumerate(topics, 1):
        topic_id = topic.get("id") or topic.get("topic_id", f"topic_{index}")
        title = topic.get("title", "Engineering Concept")
        formula = topic.get("formula", r"P = \text{const}")
        audio_file = topic.get("audio_path", "")

        final_output = os.path.join(output_folder, f"{topic_id}_final.mp4")
        asset_target = os.path.join(flutter_assets_dir, f"{topic_id}_final.mp4")

        print("-" * 60)
        print(f"⚙️ Processing [{index}/{total_topics}]: {title} ({topic_id})")

        # Resume Capability: Skip if already rendered
        if os.path.exists(final_output):
            print(f"⏩ Video already exists: {final_output}")
            if not os.path.exists(asset_target):
                shutil.copy(final_output, asset_target)
                print(f"📁 Auto-copied to Flutter Assets: {asset_target}")
            skipped += 1
            continue

        if not audio_file or not os.path.exists(audio_file):
            print(f"⚠️ Audio missing for {topic_id}: '{audio_file}' -> Skipping.")
            skipped += 1
            continue

        # Pass dynamic data to Manim via Environment Variables
        os.environ["CURRENT_TITLE"] = title
        os.environ["CURRENT_FORMULA"] = formula

        # Step A: Execute Manim in background
        manim_command = ["manim", "-qh", "--fps", "30", script_file, scene_name]

        try:
            subprocess.run(manim_command, check=True, capture_output=True)

            manim_generated_video = os.path.join(
                "media", "videos", script_name, "1080p30", f"{scene_name}.mp4"
            )

            if not os.path.exists(manim_generated_video):
                print(f"❌ Error: Manim output missing at {manim_generated_video}")
                failed += 1
                continue

            # Step B: Sync Gujarati Audio with MoviePy (Last Frame Freeze)
            video_clip = VideoFileClip(manim_generated_video)
            audio_clip = AudioFileClip(audio_file)

            if audio_clip.duration > video_clip.duration:
                freeze_duration = audio_clip.duration - video_clip.duration
                last_frame = video_clip.to_ImageClip(t=max(0, video_clip.duration - 0.1)).with_duration(freeze_duration)
                video_clip = concatenate_videoclips([video_clip, last_frame])
            elif video_clip.duration > audio_clip.duration:
                video_clip = video_clip.subclip(0, audio_clip.duration)

            final_video = video_clip.with_audio(audio_clip)

            # Step C: Universal CPU Render with libx264
            try:
                final_video.write_videofile(
                    final_output,
                    fps=30,
                    codec="libx264",
                    audio_codec="aac",
                    ffmpeg_params=["-pix_fmt", "yuv420p"],
                    threads=8,
                    logger=None
                )
            except Exception as render_err:
                print(f"⚠️ Video rendering error ({render_err}). Retrying...")
                final_video.write_videofile(
                    final_output,
                    fps=30,
                    codec="libx264",
                    audio_codec="aac",
                    ffmpeg_params=["-pix_fmt", "yuv420p"],
                    threads=4,
                    logger=None
                )

            # Step D: Auto-copy rendered MP4 file straight to Flutter Assets
            shutil.copy(final_output, asset_target)
            print(f"✅ Success! Generated & Auto-copied: {asset_target}")
            successful += 1

            video_clip.close()
            audio_clip.close()
            if final_video: final_video.close()

        except Exception as e:
            print(f"❌ Error rendering {topic_id}: {e}")
            failed += 1

    print("=" * 60)
    print(f"🎉 MISSION ACCOMPLISHED! Total: {total_topics} | Success: {successful} | Skipped: {skipped} | Failed: {failed}")
    print("=" * 60)

# =======================================================
# EXECUTION BLOCK
# =======================================================
if __name__ == "__main__":
    if "manim" not in sys.argv[0]:
        json_arg = sys.argv[1] if len(sys.argv) > 1 else "assets/syllabus_data.json"
        out_arg = sys.argv[2] if len(sys.argv) > 2 else "final_lectures"
        run_bulk_pipeline(json_file=json_arg, output_folder=out_arg)
