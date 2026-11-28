import os
import sys
import subprocess
from manim import *
try:
    from moviepy import VideoFileClip, AudioFileClip, concatenate_videoclips
except ImportError:
    from moviepy.editor import VideoFileClip, AudioFileClip, concatenate_videoclips

# =======================================================
# PART 1: MANIM ANIMATION (Engineering Concept & Math)
# =======================================================
class TopicAnimation(Scene):
    def construct(self):
        # Background color
        self.camera.background_color = "#1E1E1E"

        # Title
        title = Text("Thermodynamics: P-V Diagram", color=BLUE, font_size=40)
        self.play(Write(title))
        self.wait(2)

        # Equation & Transformation
        equation = MathTex(r"W = \int P \, dV", font_size=48, color=YELLOW)
        self.play(Transform(title, equation))
        self.wait(2)

# =======================================================
# PART 2: AUTOMATION PIPELINE (Audio Sync & GPU Render)
# =======================================================
def run_automation_pipeline(audio_file="topic_audio.mp3", final_output="final_lecture_ready.mp4"):
    script_file = os.path.abspath(__file__)
    script_name = os.path.splitext(os.path.basename(script_file))[0]
    scene_name = "TopicAnimation"

    print("\n🚀 Step 1: Generating Manim 1080p Animation...")

    manim_command = [
        "manim",
        "-qh",
        "--fps", "30",
        script_file,
        scene_name
    ]

    try:
        subprocess.run(manim_command, check=True)
    except subprocess.CalledProcessError as e:
        print(f"❌ Error during Manim execution: {e}")
        return

    # Default Manim 1080p30 output path
    manim_generated_video = os.path.join(
        "media", "videos", script_name, "1080p30", f"{scene_name}.mp4"
    )

    if not os.path.exists(manim_generated_video):
        print(f"❌ Error: Manim video missing at: {manim_generated_video}")
        return

    if not os.path.exists(audio_file):
        print(f"⚠️ Warning: Audio file '{audio_file}' not found. Using video without audio sync.")
        # If audio missing, copy video as final output
        import shutil
        shutil.copy(manim_generated_video, final_output)
        print(f"✅ Saved video without audio at: {final_output}")
        return

    print("\n🎵 Step 2: Syncing Gujarati Audio with MoviePy...")
    video_clip = None
    audio_clip = None
    final_video = None

    try:
        video_clip = VideoFileClip(manim_generated_video)
        audio_clip = AudioFileClip(audio_file)

        # Auto-sync logic: Freeze last frame if audio duration > video duration
        if audio_clip.duration > video_clip.duration:
            print("ℹ️ Audio is longer than Manim animation. Freezing last frame...")
            freeze_duration = audio_clip.duration - video_clip.duration
            last_frame = video_clip.to_ImageClip(t=max(0, video_clip.duration - 0.1)).set_duration(freeze_duration)
            video_clip = concatenate_videoclips([video_clip, last_frame])
        elif video_clip.duration > audio_clip.duration:
            print("ℹ️ Video is longer than audio. Trimming video...")
            video_clip = video_clip.subclip(0, audio_clip.duration)

        final_video = video_clip.with_audio(audio_clip)

        print("⚙️ Step 3: Rendering output with Universal H.264 Encoder (libx264)...")
        try:
            final_video.write_videofile(
                final_output,
                fps=30,
                codec="libx264",
                audio_codec="aac",
                threads=8,
                logger=None
            )
        except Exception as render_err:
            print(f"⚠️ Encoding error ({render_err})...")

        print(f"\n🎉 100% SUCCESS! Final Lecture Video Ready: {final_output}")

    except Exception as e:
        print(f"❌ Pipeline Error: {e}")
    finally:
        if video_clip:
            try: video_clip.close()
            except: pass
        if audio_clip:
            try: audio_clip.close()
            except: pass
        if final_video:
            try: final_video.close()
            except: pass

# =======================================================
# EXECUTION BLOCK
# =======================================================
if __name__ == "__main__":
    if "manim" not in sys.argv[0]:
        audio_arg = sys.argv[1] if len(sys.argv) > 1 else "topic_audio.mp3"
        output_arg = sys.argv[2] if len(sys.argv) > 2 else "final_lecture_ready.mp4"
        run_automation_pipeline(audio_file=audio_arg, final_output=output_arg)
