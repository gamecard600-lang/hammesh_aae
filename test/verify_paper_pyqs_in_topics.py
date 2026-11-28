import json
import os

QUESTIONS_DIR = "assets/questions"

SUBJECT_FILES = [
    "thermodynamics.json",
    "fluid_mechanics.json",
    "power_engineering.json",
    "ic_engines.json",
    "refrigeration_air_conditioning.json",
    "engineering_mechanics.json",
    "mechanics_of_materials.json",
    "kinematics_theory_of_machines.json",
    "engineering_materials.json",
    "manufacturing_processes.json",
    "metrology_inspection.json",
    "computer_integrated_manufacturing.json",
    "operations_research.json",
    "current_trends_recent_advancements.json"
]

def verify_pyqs_in_topics():
    print("=====================================================")
    print("  VERIFYING PAPER PYQS INSIDE TOPIC JSON FILES")
    print("=====================================================")

    total_topic_questions = 0
    total_pyqs_in_topics = 0
    paper_sources_count = {}

    for fname in SUBJECT_FILES:
        fpath = os.path.join(QUESTIONS_DIR, fname)
        if not os.path.exists(fpath):
            continue

        with open(fpath, "r", encoding="utf-8") as f:
            q_list = json.load(f)

        total_topic_questions += len(q_list)

        for q in q_list:
            if q.get("isPYQ") or q.get("sourceType") == "ORIGINAL_PYQ":
                total_pyqs_in_topics += 1
                src = q.get("examSource", "Official PYQ")
                paper_sources_count[src] = paper_sources_count.get(src, 0) + 1

    print(f"Total Technical MCQs across 14 Subject/Topic Files: {total_topic_questions}")
    print(f"Total PYQs assigned directly to specific Topics:    {total_pyqs_in_topics}")
    print("\n--- SAMPLE PAPER PYQ DISTRIBUTION ACROSS TOPIC FILES ---")
    for src, count in sorted(paper_sources_count.items(), key=lambda x: x[1], reverse=True)[:10]:
        print(f" - {src}: {count} questions in topic files")

    print("=====================================================")

if __name__ == "__main__":
    verify_pyqs_in_topics()
