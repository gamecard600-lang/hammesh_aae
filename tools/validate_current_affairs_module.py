import json
import os
import hashlib

CA_DIR = "assets/questions/current_affairs"
MANIFEST_PATH = os.path.join(CA_DIR, "manifest.json")
MASTER_PATH = "assets/questions/current_affairs.json"

def calculate_sha256(content_bytes: bytes) -> str:
    return hashlib.sha256(content_bytes).hexdigest()

def main():
    print("=== CURRENT AFFAIRS MODULE VALIDATION SUITE ===")

    # 1. Validate Manifest
    assert os.path.exists(MANIFEST_PATH), "manifest.json missing!"
    with open(MANIFEST_PATH, "r", encoding="utf-8") as f:
        manifest = json.load(f)

    assert "content_version" in manifest, "Missing content_version in manifest"
    assert "files" in manifest, "Missing files list in manifest"
    print(f"✅ Manifest syntax & schema valid (Version: {manifest['content_version']})")

    # 2. Validate Monthly Files & Checksums
    seen_ids = set()
    total_q_checked = 0

    for file_item in manifest["files"]:
        filename = file_item["filename"]
        filepath = os.path.join(CA_DIR, filename)
        assert os.path.exists(filepath), f"File {filename} declared in manifest missing on disk!"

        with open(filepath, "rb") as f:
            raw_bytes = f.read()

        # Verify SHA-256
        computed_hash = calculate_sha256(raw_bytes)
        assert computed_hash.lower() == file_item["sha256"].lower(), f"SHA-256 mismatch for {filename}!"

        q_list = json.loads(raw_bytes.decode("utf-8"))
        assert len(q_list) == file_item["question_count"], f"Question count mismatch in {filename}"

        for q in q_list:
            qid = int(q["id"])
            assert qid not in seen_ids, f"Duplicate question ID {qid} found in {filename}!"
            seen_ids.add(qid)

            assert len(q["options"]) == 4, f"Question {qid} does not have 4 options!"
            c_idx = q["correctAnswer"]
            assert 0 <= c_idx < 4, f"Question {qid} has invalid correctAnswer index {c_idx}"
            assert len(q["question"].strip()) > 0, f"Question {qid} text is empty!"
            assert len(q["explanation"].strip()) > 0, f"Question {qid} explanation is empty!"
            assert "officialSourceUrl" in q, f"Question {qid} missing officialSourceUrl!"

            total_q_checked += 1

        print(f"  ✓ {filename}: {len(q_list)} MCQs valid, SHA-256 verified.")

    # 3. Validate Master current_affairs.json Bundle
    assert os.path.exists(MASTER_PATH), "Master current_affairs.json missing!"
    with open(MASTER_PATH, "r", encoding="utf-8") as f:
        master_q = json.load(f)

    assert len(master_q) == total_q_checked, f"Master bundle question count ({len(master_q)}) != total checked ({total_q_checked})"
    print(f"✅ Master bundle current_affairs.json verified ({len(master_q)} MCQs)")

    print("\n🎉 ALL CURRENT AFFAIRS DATASET VERIFICATIONS PASSED SUCCESSFULLY!")

if __name__ == "__main__":
    main()
