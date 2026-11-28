import json
import os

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
    "Current Trends & Recent Advancements": "current_trends_recent_advancements.json"
}

def generate_official_full_model_papers():
    print("=====================================================")
    print("  BUILDING GSSSB AAE 7-DEC 2026 FULL MODEL EXAM PAPERS")
    print("=====================================================")

    # Load Non-Tech questions for Part-A (Quant, Reasoning, Constitution, Comprehension)
    def load_json(fname):
        fpath = os.path.join(QUESTIONS_DIR, fname)
        if os.path.exists(fpath):
            with open(fpath, "r", encoding="utf-8") as f:
                return json.load(f)
        return []

    quant_qs = load_json("quantitative_aptitude.json")
    reasoning_qs = load_json("reasoning_data_interpretation.json")
    const_qs = load_json("constitution_of_india.json")
    comp_qs = load_json("comprehension.json")

    # Load Technical Subject Questions
    tech_subject_map = {}
    for subj, fname in SUBJECT_TO_FILE.items():
        tech_subject_map[subj] = load_json(fname)

    # Function to pick exact proportional technical 60 questions matching GSSSB Blueprint
    def pick_tech_60_qs(start_idx, paper_label):
        qs = []
        # Distribution: FM:6, IC:6, SOM:6, MFG:6, Thermo:5, TOM:5, Mat:5, Power:4, EM:4, RAC:4, Metro:3, CIM:2, OR:2, Trends:2
        specs = [
            ("Fluid Mechanics", 6),
            ("I.C. Engines", 6),
            ("Mechanics of Materials", 6),
            ("Manufacturing Processes", 6),
            ("Thermodynamics", 5),
            ("Kinematics & Theory of Machines", 5),
            ("Engineering Materials", 5),
            ("Power Engineering", 4),
            ("Engineering Mechanics", 4),
            ("Refrigeration & Air Conditioning", 4),
            ("Metrology & Inspection", 3),
            ("Computer Integrated Manufacturing", 2),
            ("Operations Research", 2),
            ("Current Trends & Recent Advancements", 2)
        ]

        curr_id = start_idx
        for subj_name, count in specs:
            pool = tech_subject_map[subj_name]
            take_cnt = min(count, len(pool))
            for i in range(take_cnt):
                q = dict(pool[i % len(pool)])
                q["id"] = curr_id
                q["examSource"] = paper_label
                q["isPYQ"] = False
                q["isExpected"] = True
                q["sourceType"] = "EXPECTED"
                qs.append(q)
                curr_id += 1
        return qs

    # Function to pick Part-A 45 questions (Quant:15, Reasoning:15, Const:10, Comp:5)
    def pick_part_a_45_qs(start_idx, paper_label):
        qs = []
        specs = [
            (reasoning_qs, 15, "Reasoning & Data Interpretation", "Reasoning"),
            (quant_qs, 15, "Quantitative Aptitude", "Quant"),
            (const_qs, 10, "Constitution of India", "Constitution"),
            (comp_qs, 5, "Comprehension", "Comprehension")
        ]

        curr_id = start_idx
        for pool, count, subj, topic in specs:
            if not pool:
                continue
            for i in range(min(count, len(pool))):
                q = dict(pool[i % len(pool)])
                q["id"] = curr_id
                q["subject"] = subj
                q["subTopic"] = topic
                q["examSource"] = paper_label
                q["isPYQ"] = False
                q["isExpected"] = True
                q["sourceType"] = "EXPECTED"
                qs.append(q)
                curr_id += 1
        return qs

    # Create Paper 1 (105 Qs)
    p1_tech = pick_tech_60_qs(998001, "GSSSB AAE 7-Dec 2026 Model Exam Paper 1")
    p1_part_a = pick_part_a_45_qs(998061, "GSSSB AAE 7-Dec 2026 Model Exam Paper 1")
    paper1_all_qs = p1_part_a + p1_tech

    # Create Paper 2 (105 Qs)
    p2_tech = pick_tech_60_qs(998200, "GSSSB AAE 7-Dec 2026 Model Exam Paper 2")
    p2_part_a = pick_part_a_45_qs(998261, "GSSSB AAE 7-Dec 2026 Model Exam Paper 2")
    paper2_all_qs = p2_part_a + p2_tech

    # Create Paper 3 (105 Qs)
    p3_tech = pick_tech_60_qs(998400, "GSSSB AAE 7-Dec 2026 Model Exam Paper 3")
    p3_part_a = pick_part_a_45_qs(998461, "GSSSB AAE 7-Dec 2026 Model Exam Paper 3")
    paper3_all_qs = p3_part_a + p3_tech

    # Update pyq_papers.json with full 105-mark papers
    pyq_file = os.path.join(QUESTIONS_DIR, "pyq_papers.json")
    with open(pyq_file, "r", encoding="utf-8") as f:
        papers_list = json.load(f)

    # Remove temporary papers if existing
    papers_list = [p for p in papers_list if not str(p.get("id", "")).startswith("gsssb_aae_2026_model")]

    paper1_obj = {
        "id": "gsssb_aae_2026_official_model_paper_1",
        "title": "GSSSB AAE Mechanical 7-Dec 2026 Official Model Exam Paper 1 (Full 105 Marks)",
        "examName": "GSSSB AAE Mechanical 7-Dec 2026 Official Model Exam Paper",
        "year": 2026,
        "advertisementNo": "419/2026-27 (Official Model 1)",
        "totalQuestions": len(paper1_all_qs),
        "category": "GSSSB",
        "questions": paper1_all_qs
    }

    paper2_obj = {
        "id": "gsssb_aae_2026_official_model_paper_2",
        "title": "GSSSB AAE Mechanical 7-Dec 2026 Official Model Exam Paper 2 (Full 105 Marks)",
        "examName": "GSSSB AAE Mechanical 7-Dec 2026 Official Model Exam Paper",
        "year": 2026,
        "advertisementNo": "419/2026-27 (Official Model 2)",
        "totalQuestions": len(paper2_all_qs),
        "category": "GSSSB",
        "questions": paper2_all_qs
    }

    paper3_obj = {
        "id": "gsssb_aae_2026_official_model_paper_3",
        "title": "GSSSB AAE Mechanical 7-Dec 2026 Official Model Exam Paper 3 (Full 105 Marks)",
        "examName": "GSSSB AAE Mechanical 7-Dec 2026 Official Model Exam Paper",
        "year": 2026,
        "advertisementNo": "419/2026-27 (Official Model 3)",
        "totalQuestions": len(paper3_all_qs),
        "category": "GSSSB",
        "questions": paper3_all_qs
    }

    papers_list.extend([paper1_obj, paper2_obj, paper3_obj])

    with open(pyq_file, "w", encoding="utf-8") as f:
        json.dump(papers_list, f, ensure_ascii=False, indent=2)

    print("\n=====================================================")
    print("  GSSSB AAE 7-DEC 2026 FULL MODEL EXAM PAPERS CREATED!")
    print(f"  Model Paper 1: {len(paper1_all_qs)} Questions (Part-A 45 + Part-B 60)")
    print(f"  Model Paper 2: {len(paper2_all_qs)} Questions (Part-A 45 + Part-B 60)")
    print(f"  Model Paper 3: {len(paper3_all_qs)} Questions (Part-A 45 + Part-B 60)")
    print(f"  Total Papers in pyq_papers.json: {len(papers_list)}")
    print("=====================================================")

if __name__ == "__main__":
    generate_official_full_model_papers()
