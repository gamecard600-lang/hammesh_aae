import json
import os

SUBJECTS_FILE = "assets/questions/subjects.json"
QUESTIONS_DIR = "assets/questions"

SUBJECT_TO_FILE = {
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
    "Current Trends & Recent Advancements": "current_trends_recent_advancements.json",
    "Reasoning & Data Interpretation": "reasoning_data_interpretation.json",
    "Quantitative Aptitude": "quantitative_aptitude.json",
    "Constitution of India": "constitution_of_india.json",
    "Comprehension": "comprehension.json"
}

def find_empty_and_low_topics():
    with open(SUBJECTS_FILE, "r", encoding="utf-8") as f:
        subjects_data = json.load(f)

    empty_topics = []
    low_topics = []  # < 5 MCQs

    print("=====================================================")
    print("  EXHAUSTIVE AUDIT FOR EMPTY & LOW MCQ TOPICS")
    print("=====================================================")

    total_topics_checked = 0
    empty_topic_count = 0

    for subj in subjects_data:
        subj_name = subj["name"]
        topics = subj["subTopics"]
        fname = SUBJECT_TO_FILE.get(subj_name)
        if not fname:
            continue

        fpath = os.path.join(QUESTIONS_DIR, fname)
        if not os.path.exists(fpath):
            print(f"⚠️ Subject File Missing: {fname}")
            continue

        with open(fpath, "r", encoding="utf-8") as f:
            q_list = json.load(f)

        topic_counts = {}
        for q in q_list:
            t = q.get("subTopic", "").strip()
            topic_counts[t] = topic_counts.get(t, 0) + 1

        for idx, t_name in enumerate(topics, start=1):
            total_topics_checked += 1
            count = topic_counts.get(t_name, 0)

            if count == 0:
                empty_topic_count += 1
                empty_topics.append((subj_name, t_name))
                print(f"❌ ZERO MCQs: [{subj_name}] Topic {idx}: '{t_name}' -> 0 MCQs")
            elif count < 5:
                low_topics.append((subj_name, t_name, count))

    print("\n=====================================================")
    print("   AUDIT RESULT SUMMARY")
    print("=====================================================")
    print(f"Total Topics Checked: {total_topics_checked}")
    print(f"Total Zero MCQ Topics: {empty_topic_count}")
    print(f"Total Low MCQ Topics (< 5): {len(low_topics)}")
    if low_topics:
        print("\nLow MCQ Topics:")
        for s, t, c in low_topics:
            print(f" - [{s}] '{t}' -> {c} MCQs")
    print("=====================================================")

if __name__ == "__main__":
    find_empty_and_low_topics()
