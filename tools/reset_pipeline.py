import os
import shutil
import json

def reset_old_videos():
    print("=" * 70)
    print("🧹 PIPELINE RESET: Cleaning Old Static Slide Renders")
    print("=" * 70)

    # 1. Backup old manifest
    manifest_path = "assets/videos/video_manifest.json"
    backup_path = "assets/videos/video_manifest_backup_static.json"

    if os.path.exists(manifest_path):
        shutil.copy(manifest_path, backup_path)
        print(f"📦 Backed up old manifest to {backup_path}")

    # 2. Reset manifest for topic 1
    new_manifest = {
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
        json.dump(new_manifest, f, indent=2)
    print(f"✅ Reset {manifest_path}")

    # 3. Clean out old bad videos
    bad_files = [
        "assets/videos/thermo_01_final.mp4",
        "assets/videos/thermo_01_master_lesson.mp4",
        "assets/videos/thermo_01_full_lesson.mp4",
        "assets/videos/thermo_01_3d_demo.mp4"
    ]

    for bf in bad_files:
        if os.path.exists(bf):
            try:
                os.remove(bf)
                print(f"🗑️ Deleted bad video: {bf}")
            except Exception as e:
                print(f"⚠️ Warning deleting {bf}: {e}")

    # Clean out temporary scene directories
    temp_dirs = [
        "assets/audio/scenes",
        "assets/audio/master_scenes"
    ]
    for td in temp_dirs:
        if os.path.exists(td):
            try:
                shutil.rmtree(td)
                print(f"🗑️ Cleaned directory: {td}")
            except Exception as e:
                print(f"⚠️ Warning cleaning {td}: {e}")

    print("=" * 70)
    print("✨ PIPELINE RESET COMPLETE! Ready for Pure Manim 3D/2D Animation Pipeline.")
    print("=" * 70)

if __name__ == "__main__":
    reset_old_videos()
