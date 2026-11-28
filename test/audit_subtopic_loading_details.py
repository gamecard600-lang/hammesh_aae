import json
import glob
import os
import re

def normalize(s):
    if not s:
        return ""
    s = re.sub(r'[\(\[\{][^\)\]\}]*[\)\]\}]', '', s)
    s = re.sub(r'[^a-zA-Z0-9]', ' ', s)
    return ' '.join(s.lower().split())

# 1. Load subjects.json official subtopics
with open('assets/questions/subjects.json', 'r', encoding='utf-8') as f:
    official_subjects = json.load(f)

# 2. Load 14 subject JSON files
subject_files_map = {
    'Thermodynamics': 'thermodynamics.json',
    'Fluid Mechanics': 'fluid_mechanics.json',
    'Power Engineering': 'power_engineering.json',
    'I.C. Engines': 'ic_engines.json',
    'Refrigeration & Air Conditioning': 'refrigeration_air_conditioning.json',
    'Engineering Mechanics': 'engineering_mechanics.json',
    'Mechanics of Materials': 'mechanics_of_materials.json',
    'Kinematics & Theory of Machines': 'kinematics_theory_of_machines.json',
    'Engineering Materials': 'engineering_materials.json',
    'Manufacturing Processes': 'manufacturing_processes.json',
    'Metrology & Inspection': 'metrology_inspection.json',
    'Computer Integrated Manufacturing': 'computer_integrated_manufacturing.json',
    'Operations Research': 'operations_research.json',
    'Current Trends & Recent Advancements': 'current_trends_recent_advancements.json',
}

# Load pyq_papers.json
with open('assets/questions/pyq_papers.json', 'r', encoding='utf-8') as f:
    pyq_papers = json.load(f)

# Evaluate each subject
overall_audit = []

for subj_name, fn in subject_files_map.items():
    fp = os.path.join('assets/questions', fn)
    with open(fp, 'r', encoding='utf-8') as f:
        base_raw = json.load(f)

    # Process base questions
    base_qs = []
    seen_ids = set()
    for raw in base_raw:
        qid = raw.get('id')
        if qid not in seen_ids:
            seen_ids.add(qid)
            base_qs.append(raw)

    # Process genuine PYQs
    pyq_qs = []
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

            if (pyq_subj_norm == target_subj_norm or
                pyq_subj_norm in target_subj_norm or
                target_subj_norm in pyq_subj_norm):
                pyq_qs.append(pyq)

    # Emulate QuestionService.loadQuestionsBySubject(subj_name)
    base_text_map = {}
    for i, bq in enumerate(base_qs):
        norm_t = normalize(bq.get('question', ''))
        if norm_t:
            base_text_map[norm_t] = i

    combined_qs = list(base_qs)
    added_pyq_ids = set(bq.get('id') for bq in base_qs)

    enriched_count = 0
    unique_pyq_added_count = 0
    duplicate_pyq_detected_count = 0

    for pyq in pyq_qs:
        p_norm_t = normalize(pyq.get('question', ''))
        if p_norm_t and p_norm_t in base_text_map:
            duplicate_pyq_detected_count += 1
            base_idx = base_text_map[p_norm_t]
            base_q = combined_qs[base_idx]
            # Check if enriched
            if not base_q.get('examSource'):
                enriched_count += 1
                base_q['examSource'] = pyq.get('examSource')
                base_q['officialPdfRef'] = pyq.get('officialPdfRef')
                base_q['officialAnswerKeyRef'] = pyq.get('officialAnswerKeyRef')
                base_q['originalQuestionNo'] = pyq.get('originalQuestionNo')
                base_q['isPYQ'] = True
        else:
            if pyq.get('id') not in added_pyq_ids:
                added_pyq_ids.add(pyq.get('id'))
                combined_qs.append(pyq)
                unique_pyq_added_count += 1

    overall_audit.append({
        'subject': subj_name,
        'baseCount': len(base_qs),
        'pyqTotalMapped': len(pyq_qs),
        'duplicatePyqDetected': duplicate_pyq_detected_count,
        'enrichedBaseCount': enriched_count,
        'uniquePyqAddedCount': unique_pyq_added_count,
        'finalSubjectQuestionsCount': len(combined_qs)
    })

print("=== SUBJECT LEVEL QUESTION SERVICE AUDIT ===")
for a in overall_audit:
    print(f"Subject: {a['subject']:38s} | Base: {a['baseCount']:4d} | PYQs: {a['pyqTotalMapped']:4d} | Dups: {a['duplicatePyqDetected']:3d} | Enriched: {a['enrichedBaseCount']:3d} | Unique PYQ Added: {a['uniquePyqAddedCount']:4d} | Combined Total: {a['finalSubjectQuestionsCount']:4d}")
