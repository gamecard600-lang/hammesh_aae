import os
import sys
import json
import asyncio
import argparse

try:
    import edge_tts
except ImportError:
    print("⚠️ 'edge-tts' package is not installed. Install using: pip install edge-tts")

async def generate_gujarati_audio(text: str, output_mp3_path: str, voice: str = "gu-IN-NiranjanNeural"):
    """
    Generates high-quality natural Gujarati AI voiceover using Microsoft Edge TTS.

    Voices:
        - gu-IN-NiranjanNeural (Male)
        - gu-IN-DhwaniNeural (Female)
    """
    os.makedirs(os.path.dirname(os.path.abspath(output_mp3_path)), exist_ok=True)
    print(f"🎙️ Generating Gujarati Voiceover for: {output_mp3_path}")

    communicate = edge_tts.Communicate(text, voice)
    await communicate.save(output_mp3_path)
    print(f"✅ Voiceover saved: {output_mp3_path}")

async def batch_generate_voiceovers(json_file_path: str, voice: str = "gu-IN-NiranjanNeural"):
    """
    Batch generates audio voiceovers for all topics listed in syllabus_data.json.
    """
    if not os.path.exists(json_file_path):
        print(f"❌ JSON dataset missing: {json_file_path}")
        return

    with open(json_file_path, 'r', encoding='utf-8') as f:
        topics = json.load(f)

    print(f"🚀 Batch generating Gujarati Voiceovers for {len(topics)} topics using {voice}...\n")

    for idx, topic in enumerate(topics, 1):
        topic_id = topic.get("id") or topic.get("topic_id", f"topic_{idx}")
        title = topic.get("title", "")
        formula = topic.get("formula", "")
        audio_path = topic.get("audio_path", f"assets/audio/{topic_id}.mp3")

        # Create explanatory Gujarati text script
        script_text = f"નમસ્કાર. આજે આપણે ભણીશું {title}. આ ટોપિકનું મુખ્ય સમીકરણ છે: {formula}."

        if os.path.exists(audio_path):
            print(f"⏩ Audio exists: {audio_path} -> Skipping.")
            continue

        try:
            await generate_gujarati_audio(script_text, audio_path, voice=voice)
        except Exception as e:
            print(f"❌ Error generating audio for {topic_id}: {e}")

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Gujarati AI Voiceover Generator (Edge-TTS)")
    parser.add_argument("--text", type=str, help="Single Gujarati text prompt")
    parser.add_argument("--out", type=str, help="Output MP3 file path")
    parser.add_argument("--json", type=str, help="Path to syllabus_data.json for bulk audio generation")
    parser.add_argument("--voice", type=str, default="gu-IN-NiranjanNeural", help="Voice: gu-IN-NiranjanNeural or gu-IN-DhwaniNeural")

    args = parser.parse_args()

    if args.json:
        asyncio.run(batch_generate_voiceovers(args.json, voice=args.voice))
    elif args.text and args.out:
        asyncio.run(generate_gujarati_audio(args.text, args.out, voice=args.voice))
    else:
        print("Usage (Bulk JSON): python tools/voiceover_generator.py --json assets/syllabus_data.json")
        print("Usage (Single Text): python tools/voiceover_generator.py --text 'થર્મોડાયનામિક્સનો નિયમ' --out assets/audio/thermo_01.mp3")
