import os
import time
import subprocess

def test_nvenc_encoder():
    print("=" * 60)
    print("⚡ B. FFMPEG NVENC BENCHMARK TEST")
    print("=" * 60)

    os.makedirs("tools/benchmark_output", exist_ok=True)
    out_mp4 = "tools/benchmark_output/nvenc_test_1080p.mp4"

    # Test FFmpeg NVENC 1080p 30fps encoding
    cmd = [
        "ffmpeg", "-y",
        "-f", "lavfi", "-i", "testsrc=size=1920x1080:rate=30",
        "-f", "lavfi", "-i", "sine=frequency=440:sample_rate=44100",
        "-c:v", "h264_nvenc",
        "-pix_fmt", "yuv420p",
        "-c:a", "aac",
        "-b:a", "192k",
        "-t", "10",
        out_mp4
    ]

    t0 = time.time()
    res = subprocess.run(cmd, capture_output=True, text=True)
    t1 = time.time()
    elapsed = t1 - t0

    if res.returncode == 0 and os.path.exists(out_mp4):
        size_bytes = os.path.getsize(out_mp4)
        print(f"✅ NVENC 1080p Test Successful!")
        print(f"• Encoding Time (10s video): {elapsed:.2f} seconds")
        print(f"• Speed Factor: {10.0 / elapsed:.1f}x real-time")
        print(f"• Output File Size: {size_bytes / (1024*1024):.2f} MB")
        print(f"• Output Path: {out_mp4}")
        return True
    else:
        print(f"❌ NVENC Test Failed: {res.stderr}")
        return False

if __name__ == "__main__":
    test_nvenc_encoder()
