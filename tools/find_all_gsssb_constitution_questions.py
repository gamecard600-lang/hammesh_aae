import json
import glob
import os
import re

def is_constitution_q(q):
    subj = (q.get('subject') or '').lower()
    subtop = (q.get('subTopic') or q.get('topic') or '').lower()
    text = (q.get('question') or q.get('gujaratiQuestion') or '').lower()
    expl = (q.get('explanation') or '').lower()

    constitution_keywords = [
        'constitution', 'preamble', 'fundamental right', 'dpsp', 'fundamental dut',
        'president', 'governor', 'parliament', 'lok sabha', 'rajya sabha',
        'amendment', 'article', 'judiciary', 'supreme court', 'high court',
        'election commission', 'upsc', 'gpsc', 'cag', 'attorney general',
        'પ્રીએમ્બલ', 'આમુખ', 'બંધારણ', 'અનુચ્છેદ', 'મૂળભૂત અધિકાર', 'માર્ગદર્શક સિદ્ધાંત',
        'મૂળભૂત ફરજ', 'રાષ્ટ્રપતિ', 'ઉપરાષ્ટ્રપતિ', 'રાજ્યપાલ', 'સંસદ', 'લોકસભા',
        'રાજ્યસભા', 'સુપ્રીમ કોર્ટ', 'વડી અદાલત', 'ચૂંટણી પંચ', 'નાણા પંચ', 'સુધારો'
    ]

    for kw in constitution_keywords:
        if kw in subj or kw in subtop or kw in text or kw in expl:
            return True
    return False

def scan_all_files():
    all_found = []
    seen_texts = set()

    # 1. Search pyq_papers.json and backup files
    patterns = [
        'assets/**/*.json',
        'backup_*/**/*.json',
        'mcq_extracted/**/*.json',
        'assets/backups/**/*.json'
    ]

    for pat in patterns:
        for filepath in glob.glob(pat, recursive=True):
            if 'master_study_material' in filepath or 'topic_id_mapping' in filepath:
                continue
            try:
                with open(filepath, 'r', encoding='utf-8') as f:
                    data = json.load(f)

                    if isinstance(data, list):
                        for item in data:
                            if isinstance(item, dict):
                                # If it's a paper object containing 'questions'
                                if 'questions' in item and isinstance(item['questions'], list):
                                    exam_name = item.get('examName', '') or item.get('title', '')
                                    advt = item.get('advertisementNo', '')
                                    year = item.get('year', 2024)
                                    for q in item['questions']:
                                        if is_constitution_q(q):
                                            qtext = (q.get('gujaratiQuestion') or q.get('question') or '').strip()
                                            norm_t = re.sub(r'\s+', ' ', qtext).lower()
                                            if norm_t and norm_t not in seen_texts:
                                                seen_texts.add(norm_t)
                                                all_found.append({
                                                    'file': filepath,
                                                    'examName': exam_name or q.get('examSource', 'GSSSB Official'),
                                                    'advt': advt,
                                                    'year': year,
                                                    'q': q
                                                })
                                # If it's a direct question list
                                elif 'question' in item or 'gujaratiQuestion' in item:
                                    if is_constitution_q(item):
                                        qtext = (item.get('gujaratiQuestion') or item.get('question') or '').strip()
                                        norm_t = re.sub(r'\s+', ' ', qtext).lower()
                                        if norm_t and norm_t not in seen_texts:
                                            seen_texts.add(norm_t)
                                            all_found.append({
                                                'file': filepath,
                                                'examName': item.get('examSource', 'GSSSB Official'),
                                                'advt': 'GSSSB Advt',
                                                'year': 2024,
                                                'q': item
                                            })
            except Exception as e:
                pass

    print(f"Total Unique Constitution Questions Found in Workspace Archives: {len(all_found)}")
    return all_found

if __name__ == '__main__':
    questions = scan_all_files()
    for idx, item in enumerate(questions[:20], 1):
        q = item['q']
        print(f"\n[{idx}] Exam: {item['examName']} ({item['file']})")
        print(f"    Q: {q.get('gujaratiQuestion') or q.get('question')}")
        print(f"    Opts: {q.get('options')}")
        print(f"    Ans: {q.get('correctAnswer')}")
