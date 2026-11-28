import os
import sys
import json
import argparse
try:
    from moviepy import ImageClip, VideoFileClip, AudioFileClip, concatenate_videoclips
except ImportError:
    from moviepy.editor import ImageClip, VideoFileClip, AudioFileClip, concatenate_videoclips

def render_concept_video(visual_path: str, audio_path: str, output_mp4: str, use_gpu: bool = True, fps: int = 30, threads: int = 8, freeze_last_frame: bool = True) -> bool:
    """
    Renders a Concept/Numerical video by syncing Manim/3D video clips or static slides with Gujarati audio.
    If audio is longer than video:
        - Freezes the last frame (ideal for Manim diagrams & formulas) if freeze_last_frame=True.
        - Loops short clips if freeze_last_frame=False.
    If video is longer than audio:
        - Trims video to match audio length.
    """
    if not os.path.exists(visual_path):
        print(f"❌ Visual asset missing: {visual_path}")
        return False
    if not os.path.exists(audio_path):
        print(f"❌ Audio asset missing: {audio_path}")
        return False

    codec = "h264_nvenc" if use_gpu else "libx264"
    audio_clip = None
    visual_clip = None
    final_video = None

    try:
        # 1. Load Audio
        audio_clip = AudioFileClip(audio_path)
        audio_duration = audio_clip.duration

        # 2. Check if visual is Video Clip or Static Image
        ext = os.path.splitext(visual_path)[1].lower()
        if ext in ['.mp4', '.mov', '.avi', '.mkv', '.gif']:
            raw_video = VideoFileClip(visual_path)
            if audio_duration > raw_video.duration:
                if freeze_last_frame:
                    print(f"ℹ️ Audio ({audio_duration:.2f}s) is longer than video ({raw_video.duration:.2f}s). Freezing last frame...")
                    # Capture last frame and extend duration
                    freeze_duration = audio_duration - raw_video.duration
                    last_frame = raw_video.to_ImageClip(t=max(0, raw_video.duration - 0.1)).set_duration(freeze_duration)
                    visual_clip = concatenate_videoclips([raw_video, last_frame])
                else:
                    print(f"ℹ️ Audio ({audio_duration:.2f}s) is longer than video. Looping video...")
                    visual_clip = raw_video.loop(duration=audio_duration)
            elif raw_video.duration > audio_duration:
                print(f"ℹ️ Video ({raw_video.duration:.2f}s) is longer than audio ({audio_duration:.2f}s). Trimming video...")
                visual_clip = raw_video.subclip(0, audio_duration)
            else:
                visual_clip = raw_video
        else:
            # Static image slide
            visual_clip = ImageClip(visual_path).set_duration(audio_duration)

        # 3. Attach Audio
        final_video = visual_clip.with_audio(audio_clip)

        # 4. Write output file using GPU (NVENC) or CPU fallback
        try:
            final_video.write_videofile(
                output_mp4,
                fps=fps,
                codec=codec,
                audio_codec="aac",
                threads=threads,
                logger=None
            )
        except Exception as gpu_err:
            if use_gpu:
                print(f"⚠️ GPU encoding ({codec}) failed. Falling back to CPU (libx264)... Error: {gpu_err}")
                final_video.write_videofile(
                    output_mp4,
                    fps=fps,
                    codec="libx264",
                    audio_codec="aac",
                    threads=threads,
                    logger=None
                )
            else:
                raise gpu_err

        return True
    except Exception as e:
        print(f"❌ Error rendering {output_mp4}: {e}")
        return False
    finally:
        # Resource Cleanup to prevent memory leaks during 330 video batch rendering
        if audio_clip:
            try: audio_clip.close()
            except: pass
        if visual_clip:
            try: visual_clip.close()
            except: pass
        if final_video:
            try: final_video.close()
            except: pass

def generate_hybrid_pipeline(json_file_path: str, output_dir: str, use_gpu: bool = True, fps: int = 30, threads: int = 8):
    """
    Processes a complete JSON batch of 330 Concept and Numerical topics.
    """
    if not os.path.exists(json_file_path):
        print(f"❌ JSON database not found: {json_file_path}")
        return

    os.makedirs(output_dir, exist_ok=True)

    with open(json_file_path, 'r', encoding='utf-8') as f:
        topics = json.load(f)

    total = len(topics)
    print(f"🚀 [Hybrid Pipeline] Starting generation for {total} topics using {'NVIDIA GPU (h264_nvenc)' if use_gpu else 'CPU (libx264)'}...\n")

    successful = 0
    skipped = 0
    failed = 0

    for idx, item in enumerate(topics, 1):
        topic_id = item.get("topic_id", f"topic_{idx}")
        category = item.get("category", "concept") # "concept" or "numerical"

        visual_path = item.get("visual_path") or item.get("image_path") or item.get("video_path", "")
        audio_path = item.get("audio_path", "")
        output_mp4 = os.path.join(output_dir, f"{topic_id}.mp4")

        print(f"⏳ [{idx}/{total}] [{category.upper()}] Processing: {topic_id}")

        if not visual_path or not audio_path or not os.path.exists(visual_path) or not os.path.exists(audio_path):
            print(f"⚠️ Skipping {topic_id}: Assets missing (visual: '{visual_path}', audio: '{audio_path}').")
            skipped += 1
            continue

        # For Numerical (Manim), freeze last frame; for Concept (3D loops), loop if desired
        freeze_frame = True if category.lower() == "numerical" else False

        ok = render_concept_video(visual_path, audio_path, output_mp4, use_gpu=use_gpu, fps=fps, threads=threads, freeze_last_frame=freeze_frame)
        if ok:
            print(f"✅ [{idx}/{total}] Completed: {topic_id}.mp4\n")
            successful += 1
        else:
            failed += 1

    print("=" * 60)
    print(f"🎉 Pipeline Complete! Total: {total} | Success: {successful} | Skipped: {skipped} | Failed: {failed}")
    print("=" * 60)

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="GSSSB AAE Hybrid Video Pipeline (MoviePy + Manim + NVENC GPU)")
    parser.add_argument("--json", type=str, help="Path to topics JSON file (e.g. qbank_thermo.json)")
    parser.add_argument("--output", type=str, help="Output folder for MP4 videos", default="ready_lectures_mp4")
    parser.add_argument("--visual", type=str, help="Path to single image or mp4 video clip")
    parser.add_argument("--audio", type=str, help="Path to single audio clip")
    parser.add_argument("--out", type=str, help="Path to output mp4 file")
    parser.add_argument("--no-gpu", action="store_true", help="Disable NVIDIA GPU acceleration")
    parser.add_argument("--fps", type=int, default=30, help="Frames per second (default 30)")
    parser.add_argument("--threads", type=int, default=8, help="Number of CPU threads")

    args = parser.parse_args()
    use_gpu = not args.no-gpu

    if args.json:
        generate_hybrid_pipeline(args.json, args.output, use_gpu=use_gpu, fps=args.fps, threads=args.threads)
    elif args.visual and args.audio and args.out:
        render_concept_video(args.visual, args.audio, args.out, use_gpu=use_gpu, fps=args.fps, threads=args.threads)
    else:
        print("Usage (Bulk JSON): python tools/video_generator.py --json qbank_thermo.json --output ready_lectures_mp4")
        print("Usage (Single File): python tools/video_generator.py --visual 3d_pump.mp4 --audio pump.mp3 --out pump.mp4")
