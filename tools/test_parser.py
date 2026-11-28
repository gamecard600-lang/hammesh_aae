import os
import re

def parse_full_topic_script(file_path: str):
    if not os.path.exists(file_path):
        return []

    with open(file_path, "r", encoding="utf-8") as f:
        content = f.read()

    # Split by Topic
    topic_blocks = re.split(r"(Topic ID \d+:|Topic ID:\s*\d+|Topic ID \d+|## Topic ID \d+:|VIDEO \d+:|Topic:)", content)
    parsed = []

    for i in range(1, len(topic_blocks), 2):
        id_hdr = topic_blocks[i]
        b_text = topic_blocks[i+1] if i+1 < len(topic_blocks) else ""

        id_m = re.search(r"\d+", id_hdr)
        num_id = int(id_m.group(0)) if id_m else 0

        # Split block_text into Scene blocks by "NARRATION"
        scene_chunks = re.split(r"NARRATION\s*\n+", b_text)
        clean_narrations = []

        for chunk in scene_chunks[1:]: # Skip text before first NARRATION
            # Stop chunk at next VISUAL_INSTRUCTIONS or Scene or Topic header
            clean_c = re.split(r"(VISUAL_INSTRUCTIONS|Scene \d+|SCENE \d+|Topic ID|## Topic)", chunk)[0]
            clean_c = re.sub(r"\\[.*?\\]", "", clean_c)
            clean_c = clean_c.replace("\n", " ").strip()
            if len(clean_c) > 15:
                clean_narrations.append(clean_c)

        parsed.append({
            "numeric_id": num_id,
            "scene_count": len(clean_narrations),
            "total_words": sum(len(n.split()) for n in clean_narrations),
            "narrations": clean_narrations
        })

    return parsed

if __name__ == "__main__":
    for subj_num in range(5, 15):
        fp = f"C:/Users/hamme/Downloads/Subject {subj_num}.txt"
        res = parse_full_topic_script(fp)
        print(f"Subject {subj_num}: Parsed {len(res)} topics.")
        for t in res[:3]:
            print(f"  • Topic {t['numeric_id']}: {t['scene_count']} scenes, {t['total_words']} Gujarati words.")
