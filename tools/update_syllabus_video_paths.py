import json
import os

SYLLABUS_FILE = "assets/syllabus_data.json"

def update_syllabus_paths():
    if not os.path.exists(SYLLABUS_FILE):
        print(f"❌ {SYLLABUS_FILE} not found!")
        return

    with open(SYLLABUS_FILE, "r", encoding="utf-8") as f:
        data = json.load(f)

    updated_count = 0
    for item in data:
        t_id = item.get("topic_id") or item.get("id")
        if t_id:
            if t_id == "thermo_01":
                new_path = "assets/videos/video_t_thermo_01_concept.mp4"
            else:
                new_path = f"assets/videos/video_t_{t_id}_concept.mp4"

            item["video_path"] = new_path
            updated_count += 1

    with open(SYLLABUS_FILE, "w", encoding="utf-8") as f:
        json.dump(data, f, indent=2, ensure_ascii=False)

    print(f"✅ Updated {updated_count} topic video paths in {SYLLABUS_FILE}")

if __name__ == "__main__":
    update_syllabus_paths()
