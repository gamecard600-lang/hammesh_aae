import json
import os
import shutil
import glob

# 1. Create safety backup directory assets/backups/questions_v2/
backup_dir = 'assets/backups/questions_v2'
os.makedirs(backup_dir, exist_ok=True)

# Copy all 14 subject JSON files and pyq_papers.json and subjects.json
files_to_backup = glob.glob('assets/questions/*.json')
for f in files_to_backup:
    dest = os.path.join(backup_dir, os.path.basename(f))
    shutil.copyfile(f, dest)

print(f"✅ Safety backup created in '{backup_dir}' with {len(files_to_backup)} files.")

# 2. Inspect highest existing ID across all files
max_id = 0
all_ids = set()

for f in files_to_backup:
    with open(f, 'r', encoding='utf-8') as fp:
        try:
            data = json.load(fp)
            if isinstance(data, list):
                for item in data:
                    if isinstance(item, dict):
                        qid = int(item.get('id', 0))
                        if qid > max_id:
                            max_id = qid
                        all_ids.add(qid)
                        if 'questions' in item and isinstance(item['questions'], list):
                            for q in item['questions']:
                                if isinstance(q, dict):
                                    qqid = int(q.get('id', 0))
                                    if qqid > max_id:
                                        max_id = qqid
                                    all_ids.add(qqid)
        except Exception as e:
            print(f"Error reading {f}: {e}")

print(f"Highest Existing Question ID: {max_id}")
print(f"Total Unique IDs across all JSON files: {len(all_ids)}")
