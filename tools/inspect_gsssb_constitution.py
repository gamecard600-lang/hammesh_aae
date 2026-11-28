import json
import glob

def search_constitution():
    found = []

    # 1. Search in pyq_papers.json
    if os.path.exists('assets/questions/pyq_papers.json'):
        with open('assets/questions/pyq_papers.json', 'r', encoding='utf-8') as f:
            data = json.load(f)
            for paper in data:
                exam_name = paper.get('examName', '') or paper.get('title', '')
                paper_id = paper.get('id', '')
                year = paper.get('year', 2024)
                advt = paper.get('advertisementNo', '')

                for q in paper.get('questions', []):
                    subj = (q.get('subject') or '').lower()
                    if 'constitution' in subj or 'બંધારણ' in subj:
                        found.append({
                            'source_file': 'pyq_papers.json',
                            'paper_id': paper_id,
                            'examName': exam_name,
                            'advt': advt,
                            'year': year,
                            'question': q
                        })

    # 2. Search in backups
    for b_path in glob.glob('assets/backups/**/*.json', recursive=True):
        if 'constitution' in b_path.lower():
            with open(b_path, 'r', encoding='utf-8') as f:
                data = json.load(f)
                if isinstance(data, list):
                    for q in data:
                        found.append({
                            'source_file': b_path,
                            'paper_id': 'backup',
                            'examName': q.get('examSource', 'GSSSB Official Backup'),
                            'advt': 'GSSSB Advt 2024-2026',
                            'year': 2024,
                            'question': q
                        })

    print(f"Total Constitution Questions Found across sources: {len(found)}")
    for idx, item in enumerate(found[:15], 1):
        q = item['question']
        print(f"\n[{idx}] Source: {item['examName']} ({item['advt']})")
        print(f"    Subtopic: {q.get('subTopic')}")
        print(f"    Q (GUJ): {q.get('gujaratiQuestion') or q.get('question')}")
        print(f"    Options: {q.get('options')}")
        print(f"    Ans: {q.get('correctAnswer')}")
        print(f"    Source Tag: {q.get('examSource')}")

if __name__ == '__main__':
    import os
    search_constitution()
