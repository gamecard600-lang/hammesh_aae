import os
import re

def parse_full_syllabus_script(file_path: str, subj_id: int):
    if not os.path.exists(file_path):
        return []

    with open(file_path, "r", encoding="utf-8") as f:
        content = f.read()

    # Regex for topic headers: Topic ID 45:, Topic 86 |, Topic 128:, etc.
    topic_pattern = r"(Topic\s+ID\s+\d+:|Topic\s+ID\s+\d+|Topic\s+\d+\s*\||Topic\s+\d+:)"
    topic_blocks = re.split(topic_pattern, content)

    parsed_topics = []

    for i in range(1, len(topic_blocks), 2):
        id_hdr = topic_blocks[i]
        b_text = topic_blocks[i+1] if i+1 < len(topic_blocks) else ""

        id_m = re.search(r"\d+", id_hdr)
        num_id = int(id_m.group(0)) if id_m else 0

        # Split block_text into narration sections
        # Look for NARRATION or paragraphs after VISUAL_INSTRUCTIONS
        narration_chunks = re.split(r"NARRATION\s*\n*", b_text)

        clean_narrations = []
        for chunk in narration_chunks[1:]:
            # Clean until next VISUAL_INSTRUCTIONS or Scene or Topic
            clean_c = re.split(r"(VISUAL_INSTRUCTIONS|Scene\s+\d+|SCENE\s+\d+|Topic\s+\d+|##)", chunk)[0]
            clean_c = re.sub(r"\\[.*?\\]", "", clean_c)
            clean_c = clean_c.replace("\n", " ").strip()
            if len(clean_c) > 15:
                clean_narrations.append(clean_c)

        if not clean_narrations:
            # Fallback for single narration block without multiple NARRATION labels
            lines = [l.strip() for l in b_text.splitlines() if l.strip() and not l.startswith("VISUAL_INSTRUCTIONS") and not l.startswith("#") and not l.startswith("•")]
            full_txt = " ".join(lines)
            if len(full_txt) > 30:
                clean_narrations = [full_txt]

        parsed_topics.append({
            "numeric_id": num_id,
            "scene_count": len(clean_narrations),
            "total_words": sum(len(n.split()) for n in clean_narrations),
            "narrations": clean_narrations
        })

    return parsed_topics

if __name__ == "__main__":
    for subj_num in range(5, 15):
        fp = f"C:/Users/hamme/Downloads/Subject {subj_num}.txt"
        res = parse_full_syllabus_script(fp, subj_num)
        print(f"Subject {subj_num}: Parsed {len(res)} topics.")
        for t in res[:2]:
            print(f"  • Topic {t['numeric_id']}: {t['scene_count']} scenes, {t['total_words']} Gujarati words.")
