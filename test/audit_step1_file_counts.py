import json
import os

subject_files = [
    ('Thermodynamics', 'thermodynamics.json'),
    ('Fluid Mechanics', 'fluid_mechanics.json'),
    ('Power Engineering', 'power_engineering.json'),
    ('I.C. Engines', 'ic_engines.json'),
    ('Refrigeration & Air Conditioning', 'refrigeration_air_conditioning.json'),
    ('Engineering Mechanics', 'engineering_mechanics.json'),
    ('Mechanics of Materials', 'mechanics_of_materials.json'),
    ('Kinematics & Theory of Machines', 'kinematics_theory_of_machines.json'),
    ('Engineering Materials', 'engineering_materials.json'),
    ('Manufacturing Processes', 'manufacturing_processes.json'),
    ('Metrology & Inspection', 'metrology_inspection.json'),
    ('Computer Integrated Manufacturing', 'computer_integrated_manufacturing.json'),
    ('Operations Research', 'operations_research.json'),
    ('Current Trends & Recent Advancements', 'current_trends_recent_advancements.json'),
]

total_base_mcqs = 0
file_report = []

for subj, fn in subject_files:
    fp = os.path.join('assets/questions', fn)
    if not os.path.exists(fp):
        print(f"ERROR: File {fp} does not exist!")
        continue

    with open(fp, 'r', encoding='utf-8') as f:
        data = json.load(f)

    q_count = len(data) if isinstance(data, list) else 0
    total_base_mcqs += q_count

    subtopics = set()
    if isinstance(data, list):
        for item in data:
            if isinstance(item, dict):
                st = item.get('subTopic') or item.get('topic') or 'General'
                subtopics.add(st.strip())

    file_report.append({
        'subject': subj,
        'fileName': fn,
        'questionCount': q_count,
        'subTopicCount': len(subtopics)
    })

print("=== STEP 1: ACTUAL BASE MCQ QUESTION COUNTS (14 SUBJECT JSON FILES) ===")
for item in file_report:
    print(f"  • {item['subject']:38s} | File: {item['fileName']:42s} | Count: {item['questionCount']:4d} MCQs | SubTopics: {item['subTopicCount']}")

print(f"\nTOTAL BASE MCQS ACROSS ALL 14 SUBJECT JSON FILES: {total_base_mcqs}")
