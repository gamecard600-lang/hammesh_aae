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

# 1. Load subjects.json
with open('assets/questions/subjects.json', 'r', encoding='utf-8') as f:
    official_subjects = json.load(f)

# 2. Subject File Map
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

# 3. Load pyq_papers.json
with open('assets/questions/pyq_papers.json', 'r', encoding='utf-8') as f:
    pyq_papers = json.load(f)

# Function to check if a question is verified PYQ
def check_verified_pyq(q):
    exp = q.get('explanation', '')
    has_exp_tag = ('expected mcq' in exp.lower()) or ('expected' in exp.lower())
    esrc = str(q.get('examSource') or q.get('sourceLabel') or '').lower()
    is_gidc_gsecl = ('gidc' in esrc) or ('gsecl' in esrc)
    if not has_exp_tag and not is_gidc_gsecl:
        for pat in ['gwssb', 'gsssb', 'drdo', 'isro', 'gmc', 'gpsc', 'ssc je', 'rrb je', 'pgvcl', 'getco']:
            if pat in esrc:
                return True
    return False

subtopic_audit_report = []

for subj_entry in official_subjects:
    subj_name = subj_entry.get('name', '').strip()
    fn = subject_files_map.get(subj_name)
    if not fn:
        continue

    fp = os.path.join('assets/questions', fn)
    with open(fp, 'r', encoding='utf-8') as f:
        base_raw = json.load(f)

    base_qs = []
    seen_bids = set()
    for raw in base_raw:
        qid = raw.get('id')
        if qid not in seen_bids:
            seen_bids.add(qid)
            base_qs.append(raw)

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

    # Emulate loadQuestionsBySubject
    base_text_map = {}
    for i, bq in enumerate(base_qs):
        norm_t = normalize(bq.get('question', ''))
        if norm_t:
            base_text_map[norm_t] = i

    combined_subject_qs = [dict(bq) for bq in base_qs]
    added_pyq_ids = set(bq.get('id') for bq in base_qs)

    for pyq in pyq_qs:
        p_norm_t = normalize(pyq.get('question', ''))
        if p_norm_t and p_norm_t in base_text_map:
            base_idx = base_text_map[p_norm_t]
            base_q = combined_subject_qs[base_idx]
            # Enrich
            if not base_q.get('examSource'):
                base_q['examSource'] = pyq.get('examSource')
                base_q['officialPdfRef'] = pyq.get('officialPdfRef')
                base_q['officialAnswerKeyRef'] = pyq.get('officialAnswerKeyRef')
                base_q['originalQuestionNo'] = pyq.get('originalQuestionNo')
                base_q['isPYQ'] = True
        else:
            if pyq.get('id') not in added_pyq_ids:
                added_pyq_ids.add(pyq.get('id'))
                combined_subject_qs.append(dict(pyq))

    # Now emulate loadQuestionsBySubTopic for each official subtopic
    for official_subtopic in subj_entry.get('subTopics', []):
        target_norm = normalize(official_subtopic)

        # 1. Base MCQs for this subtopic
        subtopic_base_qs = []
        for bq in base_qs:
            bq_st = (bq.get('subTopic') or bq.get('topic') or '').strip()
            if bq_st == official_subtopic.strip():
                subtopic_base_qs.append(bq)
            else:
                q_norm = normalize(bq_st)
                if q_norm and target_norm and (q_norm == target_norm or q_norm in target_norm or target_norm in q_norm):
                    subtopic_base_qs.append(bq)

        # 2. Genuine PYQs for this subtopic
        subtopic_pyq_qs = []
        for pyq in pyq_qs:
            pyq_st = (pyq.get('subTopic') or pyq.get('topic') or '').strip()
            if pyq_st == official_subtopic.strip():
                subtopic_pyq_qs.append(pyq)
            else:
                q_norm = normalize(pyq_st)
                if q_norm and target_norm and (q_norm == target_norm or q_norm in target_norm or target_norm in q_norm):
                    subtopic_pyq_qs.append(pyq)

        # 3. Final Combined & Filtered Questions returned by loadQuestionsBySubTopic
        topic_returned_qs = []
        for q in combined_subject_qs:
            q_st = (q.get('subTopic') or q.get('topic') or '').strip()
            if q_st == official_subtopic.strip():
                topic_returned_qs.append(q)
            else:
                q_norm = normalize(q_st)
                if q_norm and target_norm and (q_norm == target_norm or q_norm in target_norm or target_norm in q_norm):
                    topic_returned_qs.append(q)

        # 4. Count stats
        dups_detected = len(subtopic_base_qs) + len(subtopic_pyq_qs) - len(topic_returned_qs)
        if dups_detected < 0:
            dups_detected = 0

        enriched_count = sum(1 for q in topic_returned_qs if q.get('examSource') and any(normalize(q.get('question', '')) == normalize(bq.get('question', '')) for bq in subtopic_base_qs))

        verified_cnt = sum(1 for q in topic_returned_qs if q.get('examSource') and check_verified_pyq(q))
        unverified_cnt = sum(1 for q in topic_returned_qs if q.get('examSource') and not check_verified_pyq(q))

        subtopic_audit_report.append({
            'subject': subj_name,
            'subTopic': official_subtopic,
            'baseMcqsCount': len(subtopic_base_qs),
            'uniquePyqCount': len(subtopic_pyq_qs),
            'duplicatesDetected': dups_detected,
            'questionsEnriched': enriched_count,
            'finalUniqueQuestionsReturned': len(topic_returned_qs),
            'verifiedPyqCount': verified_cnt,
            'unverifiedPyqCount': unverified_cnt
        })

print(f"Total Subtopics Audited: {len(subtopic_audit_report)}")

# Save JSON audit report
with open('test/subtopic_audit_report_full.json', 'w', encoding='utf-8') as f_out:
    json.dump(subtopic_audit_report, f_out, indent=2, ensure_ascii=False)

print("Saved full subtopic audit report to test/subtopic_audit_report_full.json")
