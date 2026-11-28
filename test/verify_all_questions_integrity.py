import json
import os

SUBJECTS_FILE = "assets/questions/subjects.json"
QUESTIONS_DIR = "assets/questions"

def audit_all_json_files():
    with open(SUBJECTS_FILE, "r", encoding="utf-8") as f:
        subjects_data = json.load(f)

    subject_topics_map = {s["name"]: s["subTopics"] for s in subjects_data}

    subject_file_map = {
        "Thermodynamics": "thermodynamics.json",
        "Fluid Mechanics": "fluid_mechanics.json",
        "Power Engineering": "power_engineering.json",
        "I.C. Engines": "ic_engines.json",
        "Refrigeration & Air Conditioning": "refrigeration_air_conditioning.json",
        "Engineering Mechanics": "engineering_mechanics.json",
        "Mechanics of Materials": "mechanics_of_materials.json",
        "Kinematics & Theory of Machines": "kinematics_theory_of_machines.json",
        "Engineering Materials": "engineering_materials.json",
        "Manufacturing Processes": "manufacturing_processes.json",
        "Metrology & Inspection": "metrology_inspection.json",
        "Computer Integrated Manufacturing": "computer_integrated_manufacturing.json",
        "Operations Research": "operations_research.json",
        "Current Trends & Recent Advancements": "current_trends_recent_advancements.json"
    }

    total_questions = 0
    all_ids = set()
    duplicate_ids = 0
    invalid_topics = 0
    missing_gujarati = 0

    print("=== AUDITING ALL QUESTION JSON FILES FOR INTEGRITY ===")

    for subj_name, file_name in subject_file_map.items():
        file_path = os.path.join(QUESTIONS_DIR, file_name)
        if not os.path.exists(file_path):
            print(f"File missing: {file_name}")
            continue

        with open(file_path, "r", encoding="utf-8") as f:
            try:
                questions = json.load(f)
            except Exception as e:
                print(f"JSON Syntax Error in {file_name}: {e}")
                continue

        valid_topics = subject_topics_map.get(subj_name, [])
        last_topic = valid_topics[-1] if valid_topics else "General"

        modified = False
        for q in questions:
            total_questions += 1
            qid = q.get("id")

            if qid in all_ids:
                duplicate_ids += 1
            else:
                all_ids.add(qid)

            cur_topic = q.get("subTopic", "").strip()
            if cur_topic not in valid_topics:
                invalid_topics += 1
                q["subTopic"] = last_topic
                modified = True

            guj_q = q.get("gujaratiQuestion", "").strip()
            if not guj_q:
                missing_gujarati += 1

        if modified:
            with open(file_path, "w", encoding="utf-8") as f:
                json.dump(questions, f, ensure_ascii=False, indent=2)

        print(f" - {subj_name} ({file_name}): {len(questions)} MCQs | Valid Topics: {len(valid_topics)}")

    print("\n=====================================================")
    print("   INTEGRITY AUDIT SUMMARY")
    print("=====================================================")
    print(f"Total Technical MCQs Audited: {total_questions}")
    print(f"Duplicate IDs:                {duplicate_ids}")
    print(f"Invalid / Unmapped Topics:    {invalid_topics} (Moved to fallback last topic)")
    print(f"Missing Gujarati Translation: {missing_gujarati}")
    print("=====================================================")

if __name__ == "__main__":
    audit_all_json_files()
