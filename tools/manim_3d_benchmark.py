import os
import sys
import time
import subprocess
from manim import *

class Benchmark3DPistonCylinder(ThreeDScene):
    def construct(self):
        self.camera.background_color = "#0F172A"

        # 1. 3D Camera Setup
        self.set_camera_orientation(phi=70 * DEGREES, theta=-45 * DEGREES)

        # 2. Header Label
        title = Text("3D Mechanical Cylinder System", font_size=32, color=BLUE).to_corner(UL)
        self.add_fixed_in_frame_mobjects(title)

        # 3. Lightweight 3D Geometry
        cylinder = Cylinder(radius=1.5, height=3.0, color=BLUE, fill_opacity=0.3, resolution=(16, 16))
        piston = Cylinder(radius=1.45, height=0.4, color=GREEN, fill_opacity=0.8, resolution=(16, 16)).shift(UP * 0.8)

        self.play(Create(cylinder), Create(piston), run_time=1.5)

        # 4. Camera Orbit & Motion
        self.begin_3dillusion_camera_rotation(rate=0.2)
        self.play(piston.animate.shift(DOWN * 1.2), run_time=1.5)
        self.play(piston.animate.shift(UP * 1.2), run_time=1.5)
        self.stop_3dillusion_camera_rotation()

        formula = Text("Work W = Integral P dV", font_size=32, color=YELLOW).to_corner(DL)
        self.add_fixed_in_frame_mobjects(formula)
        self.wait(1)

def run_manim_3d_benchmark():
    print("=" * 60)
    print("🎬 C. MANIM 3D BENCHMARK TEST (1080p 30 FPS)")
    print("=" * 60)

    script_file = os.path.abspath(__file__)
    script_name = os.path.splitext(os.path.basename(script_file))[0]
    scene_name = "Benchmark3DPistonCylinder"

    cmd = ["manim", "-qh", "--fps", "30", script_file, scene_name]

    t0 = time.time()
    res = subprocess.run(cmd, capture_output=True, text=True)
    t1 = time.time()
    elapsed = t1 - t0

    out_mp4 = os.path.join("media", "videos", script_name, "1080p30", f"{scene_name}.mp4")

    if res.returncode == 0 and os.path.exists(out_mp4):
        size_bytes = os.path.getsize(out_mp4)
        print(f"✅ Manim 3D Render Successful!")
        print(f"• Total Render Time: {elapsed:.2f} seconds")
        print(f"• Output File Size: {size_bytes / (1024*1024):.2f} MB")
        print(f"• Output Path: {out_mp4}")
        return elapsed, size_bytes
    else:
        print(f"❌ Manim 3D Render Failed: {res.stderr}")
        return 0, 0

if __name__ == "__main__":
    run_manim_3d_benchmark()
