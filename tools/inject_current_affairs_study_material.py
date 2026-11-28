import json
import os
import sys
sys.path.insert(0, "tools")
from generate_all_current_affairs import TOPICS_DATA

MASTER_FILE = "assets/study_material/master_study_material.json"

def main():
    if not os.path.exists(MASTER_FILE):
        print(f"File not found: {MASTER_FILE}")
        return

    with open(MASTER_FILE, "r", encoding="utf-8") as f:
        master = json.load(f)

    # Check if 'સામાન્ય વર્તમાન પ્રવાહો' already exists
    existing_idx = -1
    for idx, s in enumerate(master):
        if s.get("subject") == "સામાન્ય વર્તમાન પ્રવાહો":
            existing_idx = idx
            break

    topics_list = []
    tid = 9901
    for t in TOPICS_DATA:
        topic_name = t["topic"]
        events = t["events"]
        theory_lines = [f"## {t.get('title', topic_name)}", t.get("overview", ""), ""]
        theory_lines.append("### 📌 મુખ્ય વાર્ષિક મુદ્દાઓ & કરંટ અફેર્સ (છેલ્લા 6 મહિના):")
        for ev in events:
            date_str, title, person_org, desc, correct_ans, wrong_opts, correct_idx, source = ev
            theory_lines.append(f"* **{title} ({date_str})**: {desc} (સંસ્થા: {person_org}) [સ્રોત: {source}]")

        topic_obj = {
            "id": tid,
            "subject": "સામાન્ય વર્તમાન પ્રવાહો",
            "topic": topic_name,
            "title": t.get("title", topic_name),
            "overview": t.get("overview", "વર્તમાન પ્રવાહો અગત્યની માહિતી"),
            "concept": t.get("concept", ""),
            "definitions": [],
            "detailedTheory": "\n".join(theory_lines),
            "keyPoints": [f"{ev[1]} - {ev[3]}" for ev in events[:5]],
            "formulas": [],
            "solvedExamples": [],
            "importantPoints": [f"{ev[1]}" for ev in events],
            "examPoints": [f"{ev[1]} ({ev[0]})" for ev in events[:7]],
            "commonMistakes": [],
            "quickRevision": [f"{ev[1]}" for ev in events[:5]],
            "mcqs": [],
            "msqs": []
        }
        topics_list.append(topic_obj)
        tid += 1

    ca_subject = {
        "subject": "સામાન્ય વર્તમાન પ્રવાહો",
        "topics": topics_list
    }

    if existing_idx >= 0:
        master[existing_idx] = ca_subject
        print(f"Updated 'સામાન્ય વર્તમાન પ્રવાહો' in {MASTER_FILE} with {len(topics_list)} topics!")
    else:
        master.append(ca_subject)
        print(f"Added 'સામાન્ય વર્તમાન પ્રવાહો' to {MASTER_FILE} with {len(topics_list)} topics!")

    with open(MASTER_FILE, "w", encoding="utf-8") as f:
        json.dump(master, f, ensure_ascii=False, indent=2)

if __name__ == "__main__":
    main()
