import json
import os

MASTER_FILE = "assets/questions/current_affairs.json"
CA_DIR = "assets/questions/current_affairs"

def check():
    print("=== CURRENT AFFAIRS TOPIC MAPPING AUDIT ===")

    assert os.path.exists(MASTER_FILE), "Master file missing"
    with open(MASTER_FILE, "r", encoding="utf-8") as f:
        master = json.load(f)

    print(f"Total Master Questions: {len(master)}")

    topic_counts = {}
    invalid_topics = []
    missing_fields = []

    for q in master:
        qid = q.get("id")
        subtopic = (q.get("subTopic") or q.get("topic") or "").strip()

        if not subtopic:
            invalid_topics.append(qid)

        topic_counts[subtopic] = topic_counts.get(subtopic, 0) + 1

        # Check fields
        if not q.get("question") or not q.get("options") or len(q.get("options", [])) < 4:
            missing_fields.append((qid, "Invalid question/options"))

        if q.get("correctAnswer") is None or not (0 <= q["correctAnswer"] < len(q["options"])):
            missing_fields.append((qid, "Invalid correctAnswer"))

        if not q.get("explanation"):
            missing_fields.append((qid, "Missing explanation"))

    print("\n--- Topic-wise MCQ Distribution ---")
    for topic_name, count in sorted(topic_counts.items(), key=lambda x: x[1], reverse=True):
        print(f"  • {topic_name}: {count} MCQs")

    print(f"\nTotal Topics Found: {len(topic_counts)}")
    print(f"Invalid / Empty Subtopics: {len(invalid_topics)}")
    print(f"Missing Field Violations: {len(missing_fields)}")

    assert len(invalid_topics) == 0, "Found questions with empty subtopics!"
    assert len(missing_fields) == 0, "Found questions with missing/invalid fields!"

    print("\n✅ SUCCESS: All Current Affairs MCQs are 100% mapped under valid topics with complete fields!")

if __name__ == "__main__":
    check()
