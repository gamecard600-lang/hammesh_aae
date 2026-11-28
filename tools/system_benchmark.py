import os
import sys
import time
import subprocess
import json

def get_system_specs():
    print("=" * 60)
    print("💻 A. HARDWARE & SOFTWARE DETECTION")
    print("=" * 60)

    # Python version
    print(f"• Python Version: {sys.version.split()[0]}")

    # CPU & RAM
    try:
        import psutil
        print(f"• CPU Logical Cores: {psutil.cpu_count(logical=True)}")
        print(f"• CPU Physical Cores: {psutil.cpu_count(logical=False)}")
        ram_gb = psutil.virtual_memory().total / (1024 ** 3)
        print(f"• System Total RAM: {ram_gb:.2f} GB")
    except Exception as e:
        print(f"• CPU/RAM Check: {e}")

    # NVIDIA GPU & VRAM via nvidia-smi
    print("\n--- NVIDIA GPU & CUDA Detection ---")
    try:
        res = subprocess.run(["nvidia-smi", "--query-gpu=name,memory.total,memory.free,driver_version", "--format=csv,noheader"], capture_output=True, text=True)
        if res.returncode == 0:
            gpu_info = res.stdout.strip()
            print(f"• GPU Details: {gpu_info}")
        else:
            print("• nvidia-smi failed or NVIDIA GPU not active.")
    except Exception as e:
        print(f"• nvidia-smi check: {e}")

    # FFmpeg Version & NVENC
    print("\n--- FFmpeg & NVENC Encoder Detection ---")
    try:
        res = subprocess.run(["ffmpeg", "-version"], capture_output=True, text=True)
        first_line = res.stdout.splitlines()[0] if res.stdout else "Unknown"
        print(f"• FFmpeg Version: {first_line}")

        encoders_res = subprocess.run(["ffmpeg", "-encoders"], capture_output=True, text=True)
        has_nvenc = "h264_nvenc" in encoders_res.stdout
        print(f"• FFmpeg h264_nvenc Available: {'✅ YES' if has_nvenc else '❌ NO (Use libx264)'}")
    except Exception as e:
        print(f"• FFmpeg check: {e}")

    # Manim Version
    print("\n--- Manim & MoviePy Version ---")
    try:
        res = subprocess.run(["manim", "--version"], capture_output=True, text=True)
        print(f"• Manim Version: {res.stdout.strip()}")
    except Exception as e:
        print(f"• Manim check: {e}")

    try:
        import moviepy
        print(f"• MoviePy Version: {moviepy.__version__}")
    except Exception as e:
        print(f"• MoviePy check: {e}")

    # Blender Check
    print("\n--- Blender CAD Renderer Check ---")
    try:
        res = subprocess.run(["blender", "--version"], capture_output=True, text=True)
        first_line = res.stdout.splitlines()[0] if res.stdout else "Installed"
        print(f"• Blender Status: ✅ {first_line}")
    except FileNotFoundError:
        print("• Blender Status: ℹ️ Not installed in PATH (Manim 3D Engine will be primary visual renderer).")
    except Exception as e:
        print(f"• Blender check: {e}")

if __name__ == "__main__":
    get_system_specs()
