import json
import os
import shutil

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
    "Comprehension": "comprehension.json",
    "Current Affairs": "current_affairs.json"
}

def sync_pyqs_and_clean():
    print("=====================================================")
    print("  EXECUTING PYQ DEDUPLICATION & FIELD SYNC PROCESS")
    print("=====================================================")

    # 1. Check & Remove Unknown_Subject / Sorted_Questions if exists
    sorted_dir = os.path.join(QUESTIONS_DIR, "Sorted_Questions")
    if os.path.exists(sorted_dir):
        shutil.rmtree(sorted_dir)
        print("✅ Removed temporary Sorted_Questions directory.")

    unknown_dir = os.path.join(QUESTIONS_DIR, "Unknown_Subject")
    if os.path.exists(unknown_dir):
        shutil.rmtree(unknown_dir)
        print("✅ Removed Unknown_Subject directory.")

    # 2. Load Core Untouched Files
    pyq_papers_file = os.path.join(QUESTIONS_DIR, "pyq_papers.json")
    with open(pyq_papers_file, "r", encoding="utf-8") as f:
        pyq_papers_data = json.load(f)

    # Load all subject JSON files into memory
    subject_questions_map = {}
    for subj_name, file_name in SUBJECT_TO_FILE.items():
        file_path = os.path.join(QUESTIONS_DIR, file_name)
        if os.path.exists(file_path):
            with open(file_path, "r", encoding="utf-8") as f:
                subject_questions_map[file_name] = json.load(f)
        else:
            subject_questions_map[file_name] = []

    # 3. Extract & Merge PYQs from all 4 paper objects
    total_pyqs_processed = 0
    updated_in_place = 0
    appended_new = 0

    for paper in pyq_papers_data:
        paper_id = paper.get("id", "")
        exam_name = paper.get("examName", paper.get("title", ""))
        questions_array = paper.get("questions", [])

        print(f"Processing Paper: '{exam_name}' ({len(questions_array)} PYQs)...")

        for pyq in questions_array:
            total_pyqs_processed += 1
            qid = pyq.get("id")
            subj = pyq.get("subject", "").strip()

            # Map subject to filename
            file_name = SUBJECT_TO_FILE.get(subj, "thermodynamics.json")
            target_list = subject_questions_map[file_name]

            # Find existing entry by ID in target subject list
            existing_entry = None
            for item in target_list:
                if item.get("id") == qid:
                    existing_entry = item
                    break

            if existing_entry is not None:
                # Update existing entry with PYQ metadata fields from pyq_papers.json
                existing_entry["isPYQ"] = True
                existing_entry["isVerified"] = True
                existing_entry["sourceType"] = "ORIGINAL_PYQ"
                if pyq.get("examSource"):
                    existing_entry["examSource"] = pyq["examSource"]
                elif pyq.get("source"):
                    existing_entry["examSource"] = pyq["source"]
                else:
                    existing_entry["examSource"] = exam_name

                if "pyqReference" in pyq:
                    existing_entry["pyqReference"] = pyq["pyqReference"]

                updated_in_place += 1
            else:
                # Append missing PYQ object to target topic/subject array
                pyq["isPYQ"] = True
                pyq["isVerified"] = True
                pyq["sourceType"] = "ORIGINAL_PYQ"
                if "examSource" not in pyq:
                    pyq["examSource"] = exam_name
                target_list.append(pyq)
                appended_new += 1

    # 4. Save synced subject JSON files back to assets/questions/
    for file_name, q_list in subject_questions_map.items():
        file_path = os.path.join(QUESTIONS_DIR, file_name)
        with open(file_path, "w", encoding="utf-8") as f:
            json.dump(q_list, f, ensure_ascii=False, indent=2)

    print("\n=====================================================")
    print("   PYQ SYNC & DEDUPLICATION FINAL SUMMARY")
    print("=====================================================")
    print(f"Total PYQ Records Processed from pyq_papers.json: {total_pyqs_processed}")
    print(f"Updated in place by ID match:                  {updated_in_place}")
    print(f"Appended as new unique PYQs:                   {appended_new}")
    print("Core files pyq_papers.json, pyq_sources.json, subjects.json, nontechnical_syllabus.json UNTOUCHED & PRESERVED.")
    print("=====================================================")

if __name__ == "__main__":
    sync_pyqs_and_clean()
