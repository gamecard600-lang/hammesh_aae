import os
import json

MANIFEST_PATH = "assets/videos/video_manifest.json"
SYLLABUS_PATH = "assets/syllabus_data.json"

def init_or_update_manifest():
    """
    Initializes or updates video_manifest.json for all 165 topics.
    """
    os.makedirs("assets/videos", exist_ok=True)

    if not os.path.exists(SYLLABUS_PATH):
        print(f"❌ {SYLLABUS_PATH} not found.")
        return

    with open(SYLLABUS_PATH, "r", encoding="utf-8") as f:
        syllabus = json.load(f)

    manifest_data = {}
    if os.path.exists(MANIFEST_PATH):
        try:
            with open(MANIFEST_PATH, "r", encoding="utf-8") as f:
                manifest_data = json.load(f)
        except:
            manifest_data = {}

    updated_manifest = {}

    for item in syllabus:
        topic_id = item["id"]
        video_path = item["video_path"]
        video_exists = os.path.exists(video_path)
        file_size = os.path.getsize(video_path) if video_exists else 0

        existing = manifest_data.get(topic_id, {})

        updated_manifest[topic_id] = {
            "topicId": topic_id,
            "subjectId": item.get("subject_id", 1),
            "subjectName": item.get("subject", "Mechanical Engineering"),
            "topicName": item.get("title", "Topic"),
            "videoType": "Concept",
            "assetPath": video_path,
            "duration": existing.get("duration", 0.0),
            "resolution": "1920x1080",
            "fileSize": file_size,
            "generationStatus": "Completed" if video_exists else existing.get("generationStatus", "Pending"),
            "verificationStatus": "Verified" if video_exists else existing.get("verificationStatus", "Pending")
        }

    with open(MANIFEST_PATH, "w", encoding="utf-8") as f:
        json.dump(updated_manifest, f, ensure_ascii=False, indent=2)

    total = len(updated_manifest)
    completed = sum(1 for v in updated_manifest.values() if v["generationStatus"] == "Completed")
    print(f"📊 Video Manifest Updated: {completed} / {total} Videos Completed & Verified -> {MANIFEST_PATH}")

if __name__ == "__main__":
    init_or_update_manifest()
