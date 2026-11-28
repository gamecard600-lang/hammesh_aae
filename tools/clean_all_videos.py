import os
import shutil
import json

def clean_all_generated_videos():
    print("=" * 80)
    print("🗑️ CLEANING ALL GENERATED MP4 VIDEOS & SCENE ASSETS")
    print("=" * 80)

    videos_dir = "assets/videos"
    deleted_count = 0

    if os.path.exists(videos_dir):
        for f in os.listdir(videos_dir):
            if f.endswith(".mp4"):
                fp = os.path.join(videos_dir, f)
                try:
                    os.remove(fp)
                    print(f"  • Deleted MP4: {f}")
                    deleted_count += 1
                except Exception as e:
                    print(f"  ⚠️ Could not delete {f}: {e}")

    # Clean temporary scene audio and video directories
    temp_dirs = [
        "assets/audio/scenes",
        "assets/audio/master_scenes",
        "assets/audio/pure_scenes",
        "assets/audio/bulk_scenes",
        "assets/audio/pilots",
        "media/videos"
    ]

    for td in temp_dirs:
        if os.path.exists(td):
            try:
                shutil.rmtree(td)
                print(f"  • Deleted temp folder: {td}")
            except Exception as e:
                print(f"  ⚠️ Could not delete folder {td}: {e}")

    # Reset Manifest & Progress Tracker to Clean Pending State
    manifest_path = "assets/videos/video_manifest.json"
    progress_path = "assets/videos/video_generation_progress.json"

    clean_manifest = {
        "thermo_01": {
            "topic_id": "thermo_01",
            "subject_id": 1,
            "subject": "Thermodynamics",
            "title": "Thermodynamic Systems & Control Volume",
            "status": "Pending",
            "video_path": "assets/videos/video_t_thermo_01_concept.mp4",
            "duration_sec": 0,
            "file_size_mb": 0,
            "verified": False
        }
    }

    with open(manifest_path, "w", encoding="utf-8") as f:
        json.dump(clean_manifest, f, indent=2)

    with open(progress_path, "w", encoding="utf-8") as f:
        json.dump(clean_manifest, f, indent=2)

    print("=" * 80)
    print(f"✅ ALL {deleted_count} GENERATED VIDEOS DELETED CLEANLY!")
    print("   Ready to generate full-length videos according to your scripts!")
    print("=" * 80)

if __name__ == "__main__":
    clean_all_generated_videos()
