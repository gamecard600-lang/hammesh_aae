import os
import sys
try:
    from moviepy import VideoFileClip, AudioFileClip, concatenate_videoclips
except ImportError:
    from moviepy.editor import VideoFileClip, AudioFileClip, concatenate_videoclips

def merge_manim_and_audio(manim_video_path: str, gujarati_audio_path: str, output_path: str, fps: int = 30):
    """
    Merges a Manim-rendered MP4 video (without audio) with a Gujarati voiceover audio file.
    Includes Auto-Synchronization: Freezes the last frame if audio is longer than the video animation.
    """
    print(f"🔄 Merging start: {output_path}")

    if not os.path.exists(manim_video_path):
        print(f"❌ Error: Video file not found: {manim_video_path}")
        return
    if not os.path.exists(gujarati_audio_path):
        print(f"❌ Error: Audio file not found: {gujarati_audio_path}")
        return

    video_clip = None
    audio_clip = None
    final_video = None

    try:
        # 1. Load Manim Video (silent) & Gujarati Audio
        video_clip = VideoFileClip(manim_video_path)
        audio_clip = AudioFileClip(gujarati_audio_path)

        # --- Synchronization Logic ---
        if audio_clip.duration > video_clip.duration:
            print("⚠️ Audio is longer than Manim video. Freezing the last frame to sync...")
            freeze_duration = audio_clip.duration - video_clip.duration
            last_frame = video_clip.to_ImageClip(t=max(0, video_clip.duration - 0.1)).set_duration(freeze_duration)
            video_clip = concatenate_videoclips([video_clip, last_frame])
        elif video_clip.duration > audio_clip.duration:
            print("⚠️ Video is longer than audio. Trimming video duration to match audio...")
            video_clip = video_clip.subclip(0, audio_clip.duration)

        # 2. Attach Audio
        final_video = video_clip.with_audio(audio_clip)

        # 3. Export Video with GPU Acceleration (h264_nvenc) or CPU fallback
        try:
            final_video.write_videofile(
                output_path,
                fps=fps,
                codec="h264_nvenc",
                audio_codec="aac",
                threads=8,
                logger=None
            )
        except Exception as gpu_err:
            print(f"⚠️ GPU encoding failed ({gpu_err}). Falling back to CPU (libx264)...")
            final_video.write_videofile(
                output_path,
                fps=fps,
                codec="libx264",
                audio_codec="aac",
                threads=8,
                logger=None
            )

        print(f"✅ Success! Final Video saved at: {output_path}")

    except Exception as e:
        print(f"❌ Processing Error: {str(e)}")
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

if __name__ == "__main__":
    if len(sys.argv) == 4:
        merge_manim_and_audio(sys.argv[1], sys.argv[2], sys.argv[3])
    else:
        print("Usage: python tools/merge_video_audio.py <manim_video_path> <gujarati_audio_path> <output_path>")
        print("Example: python tools/merge_video_audio.py PVDiagram.mp4 explanation.mp3 output.mp4")
