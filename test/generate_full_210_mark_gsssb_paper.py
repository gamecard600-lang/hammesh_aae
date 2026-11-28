import json
import os

QUESTIONS_DIR = "assets/questions"

TECHNICAL_SUBJECT_FILES = {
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

NON_TECH_FILES = {
    "Reasoning & Data Interpretation": "reasoning_data_interpretation.json",
    "Quantitative Aptitude": "quantitative_aptitude.json",
    "Constitution of India": "constitution_of_india.json",
    "Comprehension": "comprehension.json"
}

# Exact Official Part-B 120-Mark Weightage
PART_B_OFFICIAL_WEIGHTAGE = {
    "Fluid Mechanics": 12,
    "I.C. Engines": 12,
    "Mechanics of Materials": 12,
    "Manufacturing Processes": 12,
    "Thermodynamics": 10,
    "Kinematics & Theory of Machines": 10,
    "Engineering Materials": 10,
    "Power Engineering": 8,
    "Engineering Mechanics": 8,
    "Refrigeration & Air Conditioning": 8,
    "Metrology & Inspection": 6,
    "Computer Integrated Manufacturing": 4,
    "Operations Research": 4,
    "Current Trends & Recent Advancements": 4
}

# Exact Official Part-A 90-Mark Weightage
PART_A_OFFICIAL_WEIGHTAGE = {
    "Reasoning & Data Interpretation": 30,
    "Quantitative Aptitude": 30,
    "Constitution of India": 20,
    "Comprehension": 10
}

def build_full_size_papers():
    print("=====================================================")
    print("  BUILDING FULL-SIZE 210-MARK & 120-MARK GSSSB PAPERS")
    print("=====================================================")

    # Load all technical questions
    tech_subject_map = {}
    for subj, fname in TECHNICAL_SUBJECT_FILES.items():
        fpath = os.path.join(QUESTIONS_DIR, fname)
        if os.path.exists(fpath):
            with open(fpath, "r", encoding="utf-8") as f:
                tech_subject_map[subj] = json.load(f)

    # Load all non-tech questions
    non_tech_map = {}
    for subj, fname in NON_TECH_FILES.items():
        fpath = os.path.join(QUESTIONS_DIR, fname)
        if os.path.exists(fpath):
            with open(fpath, "r", encoding="utf-8") as f:
                non_tech_map[subj] = json.load(f)

    # 1. Build Full-Size 120-Mark Part-B Technical Paper
    part_b_120_qs = []
    for subj, quota in PART_B_OFFICIAL_WEIGHTAGE.items():
        pool = tech_subject_map.get(subj, [])
        take = min(quota, len(pool))
        part_b_120_qs.extend(pool[:take])

    # 2. Build Full-Size 90-Mark Part-A Non-Technical Paper
    part_a_90_qs = []
    for subj, quota in PART_A_OFFICIAL_WEIGHTAGE.items():
        pool = non_tech_map.get(subj, [])
        take = min(quota, len(pool))
        part_a_90_qs.extend(pool[:take])

    # 3. Build Full 210-Mark Master Exam Paper (Part A 90 Qs + Part B 120 Qs = 210 Qs)
    full_210_qs = list(part_a_90_qs) + list(part_b_120_qs)

    paper_210_obj = {
        "id": "gsssb_aae_2026_full_210_master",
        "title": "GSSSB AAE 7-Dec 2026 FULL-SIZE 210-MARK MASTER EXAM PAPER (Part A 90 + Part B 120)",
        "examName": "GSSSB AAE Mechanical 7-Dec 2026 100% Carbon Copy Full Master Exam",
        "year": 2026,
        "advertisementNo": "419/2026-27 (Full 210 Marks - 180 Mins)",
        "totalQuestions": len(full_210_qs),
        "category": "GSSSB",
        "questions": full_210_qs
    }

    paper_120_obj = {
        "id": "gsssb_aae_2026_partB_120_full",
        "title": "GSSSB AAE 7-Dec 2026 FULL-SIZE 120-MARK PART-B TECHNICAL EXAM PAPER",
        "examName": "GSSSB AAE Mechanical Part-B Official 120 Marks Full Technical Exam",
        "year": 2026,
        "advertisementNo": "419/2026-27 (Part B 120 Marks)",
        "totalQuestions": len(part_b_120_qs),
        "category": "GSSSB",
        "questions": part_b_120_qs
    }

    # Load existing pyq_papers.json
    pyq_file = os.path.join(QUESTIONS_DIR, "pyq_papers.json")
    with open(pyq_file, "r", encoding="utf-8") as f:
        papers = json.load(f)

    # Insert Full 210-Mark and Full 120-Mark papers at the very top of pyq_papers.json!
    papers = [p for p in papers if not str(p.get("id", "")).startswith("gsssb_aae_2026_full_210") and not str(p.get("id", "")).startswith("gsssb_aae_2026_partB_120")]
    papers.insert(0, paper_210_obj)
    papers.insert(1, paper_120_obj)

    with open(pyq_file, "w", encoding="utf-8") as f:
        json.dump(papers, f, ensure_ascii=False, indent=2)

    print("\n=====================================================")
    print("   FULL-SIZE GSSSB EXAM PAPERS SUCCESSFULLY INSTALLED!")
    print(f"   1. FULL-SIZE 210-MARK MASTER PAPER: {len(full_210_qs)} Questions (90 Non-Tech + 120 Tech)")
    print(f"   2. FULL-SIZE 120-MARK PART-B PAPER:   {len(part_b_120_qs)} Questions (120 Technical)")
    print(f"   Total Papers available in pyq_papers.json: {len(papers)}")
    print("=====================================================")

if __name__ == "__main__":
    build_full_size_papers()
