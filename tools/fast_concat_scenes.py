import os
import subprocess

def fast_concat():
    os.makedirs("assets/videos", exist_ok=True)
    concat_txt = "assets/audio/scenes/concat_list.txt"

    with open(concat_txt, "w", encoding="utf-8") as f:
        for i in range(1, 10):
            p = os.path.abspath(f"assets/audio/scenes/scene_{i}_video.mp4").replace("\\", "/")
            f.write(f"file '{p}'\n")

    out_file = "assets/videos/thermo_01_final.mp4"
    out_master = "assets/videos/thermo_01_master_lesson.mp4"

    cmd = [
        "ffmpeg", "-y",
        "-f", "concat",
        "-safe", "0",
        "-i", concat_txt,
        "-c", "copy",
        out_master
    ]

    print("⚡ Fast FFmpeg Concat running for 9 synchronized scenes...")
    res = subprocess.run(cmd, capture_output=True, text=True)

    if res.returncode == 0 and os.path.exists(out_master):
        size_mb = os.path.getsize(out_master) / (1024 * 1024)
        import shutil
        shutil.copy(out_master, out_file)
        print(f"🎉 MASTER SYNCHRONIZED VIDEO LESSON CREATED ({size_mb:.2f} MB) -> {out_file}")
    else:
        print(f"❌ Concat Error: {res.stderr}")

if __name__ == "__main__":
    fast_concat()
