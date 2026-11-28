import json
import os
import re

def normalize(s):
    if not s:
        return ""
    s = re.sub(r'[\(\[\{][^\)\]\}]*[\)\]\}]', '', s)
    s = re.sub(r'[^a-zA-Z0-9]', ' ', s)
    return ' '.join(s.lower().split())

targets = [
    ('Thermodynamics', 'thermodynamics.json', 'First Law - Energy & Enthalpy'),
    ('Fluid Mechanics', 'fluid_mechanics.json', "Bernoulli's Equation & Dimensional Analysis"),
    ('I.C. Engines', 'ic_engines.json', 'Combustion in SI & CI Engines'),
    ('Manufacturing Processes', 'manufacturing_processes.json', 'Machine Tools & Metal Cutting Operations'),
    ('Metrology & Inspection', 'metrology_inspection.json', 'Quality Control & Statistical Quality Control'),
]

# Load pyq_papers.json
with open('assets/questions/pyq_papers.json', 'r', encoding='utf-8') as f:
    pyq_papers = json.load(f)

for subj_name, fn, subtopic_name in targets:
    print(f"\n==================================================")
    print(f"📌 {subj_name} → '{subtopic_name}'")
    print(f"==================================================")

    # Base questions
    fp = os.path.join('assets/questions', fn)
    with open(fp, 'r', encoding='utf-8') as f:
        base_raw = json.load(f)

    target_norm = normalize(subtopic_name)

    base_samples = []
    for q in base_raw:
        q_st = (q.get('subTopic') or q.get('topic') or '').strip()
        q_norm = normalize(q_st)
        if q_st == subtopic_name or (q_norm and target_norm and (q_norm == target_norm or q_norm in target_norm or target_norm in q_norm)):
            base_samples.append(q)

    print(f"Base MCQ Sample (Count: {len(base_samples)}):")
    for q in base_samples[:2]:
        print(f"  • ID: {q.get('id')} | Source/Type: Base Subject MCQ | Q: {q.get('question')[:70]}...")

    pyq_samples = []
    for paper in pyq_papers:
        is_model_p = paper.get('year') == 2026 or '2026' in paper.get('title', '') or 'model' in paper.get('title', '').lower()
        for pyq in paper.get('questions', []):
            q_exp = pyq.get('isExpected') == True or pyq.get('sourceType') == 'EXPECTED'
            exam_src = str(pyq.get('examSource') or pyq.get('sourceLabel') or '').strip()
            is_expected = is_model_p or q_exp or ('model' in exam_src.lower()) or ('expected' in exam_src.lower()) or ('2026' in exam_src.lower())

            if is_expected:
                continue

            pyq_subj_norm = normalize(pyq.get('subject', ''))
            target_subj_norm = normalize(subj_name)

            if (pyq_subj_norm == target_subj_norm or pyq_subj_norm in target_subj_norm or target_subj_norm in pyq_subj_norm):
                q_st = (pyq.get('subTopic') or pyq.get('topic') or '').strip()
                q_norm = normalize(q_st)
                if q_st == subtopic_name or (q_norm and target_norm and (q_norm == target_norm or q_norm in target_norm or target_norm in q_norm)):
                    pyq_samples.append(pyq)

    print(f"Genuine PYQ Samples (Count: {len(pyq_samples)}):")
    for q in pyq_samples[:3]:
        v_status = "Verified PYQ" if q.get('officialPdfRef') or ('gwssb' in str(q.get('examSource')).lower() or 'gsssb' in str(q.get('examSource')).lower() or 'ssc je' in str(q.get('examSource')).lower() or 'rrb je' in str(q.get('examSource')).lower() or 'gpsc' in str(q.get('examSource')).lower()) else "Unverified PYQ"
        print(f"  • ID: {q.get('id')} | Source: '{q.get('examSource')}' | Type: {v_status}")
        print(f"    Q: {q.get('question')[:70]}...")
        if q.get('officialPdfRef'):
            print(f"    PDF Ref: {q.get('officialPdfRef')}")
