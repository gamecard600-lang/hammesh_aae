import json
import os

def build_master_syllabus():
    subjects_file = "assets/questions/subjects.json"
    output_json = "assets/syllabus_data.json"

    if not os.path.exists(subjects_file):
        print(f"❌ Cannot find {subjects_file}")
        return

    with open(subjects_file, "r", encoding="utf-8") as f:
        subjects = json.load(f)

    master_topics = []

    # Mapping custom legacy topic IDs for backward compatibility
    legacy_map = {
        (1, 0): ("thermo_01", "assets/videos/thermo_01_final.mp4"),
        (2, 0): ("fluid_01", "assets/videos/fluid_01_final.mp4"),
    }

    for sub in subjects:
        sub_id = sub["id"]
        sub_name = sub["name"]
        topics = sub["subTopics"]

        for idx, topic_name in enumerate(topics):
            key = (sub_id, idx)
            if key in legacy_map:
                topic_id, video_path = legacy_map[key]
            else:
                topic_id = f"subj_{sub_id}_topic_{idx + 1}"
                video_path = f"assets/videos/{topic_id}_final.mp4"

            # Create rich Gujarati coaching script template for Edge-TTS
            script_text = (
                f"ચાલો મિત્રો! આજે આપણે {sub_name} વિષયના બહુ જ મહત્વના ટોપિક {topic_name} વિશે વિગતવાર સમજીએ. "
                f"{topic_name} નો ઉપયોગ એન્જિનિયરિંગમાં અને GSSSB AAE ની પરીક્ષા માટે અત્યંત અગત્યનો છે. "
                f"આ કન્સેપ્ટના મુખ્ય સિદ્ધાંતો, સમીકરણો અને પ્રેક્ટિકલ વર્કિંગને ધ્યાનથી સમજો. "
                f"પરીક્ષામાં આના આધારે ડાયરેક્ટ થીયરી અને ન્યુમેરિકલ પ્રશ્નો પૂછાય છે. આ સમીકરણ અને ડાયાગ્રામ મગજમાં બરાબર ફિટ કરી લેજો."
            )

            topic_entry = {
                "id": topic_id,
                "topic_id": topic_id,
                "subject_id": sub_id,
                "subject": sub_name,
                "title": topic_name,
                "formula": f"Concept #{idx+1}: {topic_name}",
                "audio_path": f"assets/audio/{topic_id}.mp3",
                "video_path": video_path,
                "gujarati_script": script_text
            }
            master_topics.append(topic_entry)

    with open(output_json, "w", encoding="utf-8") as f:
        json.dump(master_topics, f, ensure_ascii=False, indent=2)

    print(f"✅ Generated master syllabus database with {len(master_topics)} topics in {output_json}")

if __name__ == "__main__":
    build_master_syllabus()
