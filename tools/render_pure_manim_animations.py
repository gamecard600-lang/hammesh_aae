import os
import sys
import json
import time
import asyncio
import subprocess
from manim import *
import edge_tts

# =========================================================
# PURE DYNAMIC MANIM MOTION ANIMATION SCENES (ALL SUBJECTS)
# =========================================================

# --- SUBJECT 1: THERMODYNAMICS ---
class Scene1_OpeningHook(ThreeDScene):
    def construct(self):
        self.camera.background_color = "#0F172A"
        self.set_camera_orientation(phi=65 * DEGREES, theta=-45 * DEGREES)

        title = Text("Thermodynamics: Systems & Control Volume", font_size=32, color=BLUE).to_corner(UL)
        eq = Text("Universe = System + Surroundings", font_size=32, color=YELLOW).to_corner(DL)
        self.add_fixed_in_frame_mobjects(title, eq)

        casing = Cylinder(radius=2.0, height=3.5, color=BLUE, fill_opacity=0.2, resolution=(12, 12))
        shaft = Cylinder(radius=0.3, height=4.5, color=GREY, fill_opacity=0.9, resolution=(12, 12))

        blades = VGroup()
        for i in range(8):
            angle = i * (2 * PI / 8)
            blade = Cube(side_length=0.4, fill_opacity=0.8, fill_color=GOLD).scale([3.0, 0.4, 0.2]).rotate(angle, Z_AXIS).shift(RIGHT * 1.0 * np.cos(angle) + UP * 1.0 * np.sin(angle))
            blades.add(blade)

        glowing_boundary = DashedVMobject(Circle(radius=2.3, color=GREEN)).shift(OUT * 0.1)
        self.play(Create(casing), Create(shaft), Create(blades), Create(glowing_boundary), run_time=1.5)

        self.begin_3dillusion_camera_rotation(rate=0.15)
        self.play(Rotate(blades, angle=4 * PI, axis=OUT, run_time=5, rate_func=linear))
        self.stop_3dillusion_camera_rotation()

class Scene2_SystemDiagram(ThreeDScene):
    def construct(self):
        self.camera.background_color = "#0F172A"
        self.set_camera_orientation(phi=60 * DEGREES, theta=-30 * DEGREES)

        title = Text("System, Surroundings, Boundary & Universe", font_size=30, color=BLUE).to_corner(UL)
        formula = Text("Universe = System + Surroundings", font_size=32, color=YELLOW).to_corner(DL)
        self.add_fixed_in_frame_mobjects(title, formula)

        container = Cylinder(radius=1.8, height=2.8, color=BLUE, fill_opacity=0.25, resolution=(12, 12))
        water = Cylinder(radius=1.75, height=1.8, color=TEAL, fill_opacity=0.6, resolution=(12, 12)).shift(DOWN * 0.4)
        boundary_ring = DashedVMobject(Circle(radius=1.85, color=GREEN))

        lbl_sys = Text("SYSTEM", font_size=28, color=WHITE).shift(UP * 0.2)
        lbl_surr = Text("SURROUNDINGS", font_size=28, color=GREY).shift(RIGHT * 2.8 + UP * 1.0)
        self.add_fixed_in_frame_mobjects(lbl_sys, lbl_surr)

        self.play(Create(container), Create(water), Create(boundary_ring), run_time=1.5)

        self.begin_3dillusion_camera_rotation(rate=0.15)
        self.play(water.animate.shift(UP * 0.2), run_time=2.5)
        self.play(water.animate.shift(DOWN * 0.2), run_time=2.5)
        self.stop_3dillusion_camera_rotation()

class Scene3_BoundaryTypes(ThreeDScene):
    def construct(self):
        self.camera.background_color = "#0F172A"

        title = Text("Types of Boundaries: Fixed, Movable, Adiabatic", font_size=28, color=BLUE).to_corner(UL)
        tag = Text("Fixed vs Movable Piston | Diathermic vs Adiabatic (Q=0)", font_size=24, color=YELLOW).to_corner(DL)
        self.add_fixed_in_frame_mobjects(title, tag)

        cylinder = Cylinder(radius=1.5, height=3.2, color=BLUE, fill_opacity=0.3, resolution=(12, 12))
        piston = Cylinder(radius=1.45, height=0.4, color=GREEN, fill_opacity=0.8, resolution=(12, 12)).shift(UP * 0.8)
        rod = Cylinder(radius=0.15, height=2.0, color=GREY, fill_opacity=0.9, resolution=(12, 12)).shift(UP * 2.0)

        self.play(Create(cylinder), Create(piston), Create(rod), run_time=1.5)
        self.play(piston.animate.shift(DOWN * 1.4), rod.animate.shift(DOWN * 1.4), run_time=2.5, rate_func=smooth)
        self.play(piston.animate.shift(UP * 1.4), rod.animate.shift(UP * 1.4), run_time=2.5, rate_func=smooth)

class Scene4_ClosedSystem(ThreeDScene):
    def construct(self):
        self.camera.background_color = "#0F172A"

        title = Text("Closed System (Control Mass): dm = 0", font_size=30, color=BLUE).to_corner(UL)
        tag = Text("Mass Constant (dm=0) | Heat Q & Work W Allowed", font_size=26, color=GREEN).to_corner(DL)
        self.add_fixed_in_frame_mobjects(title, tag)

        cylinder = Cylinder(radius=1.6, height=3.0, color=BLUE, fill_opacity=0.3, resolution=(12, 12))
        piston = Cylinder(radius=1.55, height=0.4, color=GREEN, fill_opacity=0.8, resolution=(12, 12)).shift(UP * 0.6)

        dots = VGroup(*[Dot(point=[np.random.uniform(-1.0, 1.0), np.random.uniform(-0.8, 0.4), 0], color=RED) for _ in range(12)])

        self.play(Create(cylinder), Create(piston), Create(dots), run_time=1.5)
        self.play(piston.animate.shift(UP * 0.8), dots.animate.shift(UP * 0.2), run_time=2.5, rate_func=smooth)
        self.play(piston.animate.shift(DOWN * 0.8), dots.animate.shift(DOWN * 0.2), run_time=2.5, rate_func=smooth)

class Scene5_OpenSystem(ThreeDScene):
    def construct(self):
        self.camera.background_color = "#0F172A"
        self.set_camera_orientation(phi=65 * DEGREES, theta=-40 * DEGREES)

        title = Text("Open System (Control Volume): Steam Turbine", font_size=28, color=BLUE).to_corner(UL)
        tag = Text("Mass & Energy Cross Boundary | Turbines, Pumps, Compressors", font_size=24, color=YELLOW).to_corner(DL)
        self.add_fixed_in_frame_mobjects(title, tag)

        casing = Cylinder(radius=2.0, height=3.0, color=GREEN, fill_opacity=0.25, resolution=(12, 12))
        cv_box = DashedVMobject(Circle(radius=2.2, color=YELLOW))

        blades = VGroup()
        for i in range(6):
            a = i * (2 * PI / 6)
            b = Cube(side_length=0.3, fill_opacity=0.8, fill_color=BLUE).scale([2.5, 0.3, 0.2]).rotate(a, Z_AXIS).shift(RIGHT * 0.8 * np.cos(a) + UP * 0.8 * np.sin(a))
            blades.add(b)

        self.play(Create(casing), Create(cv_box), Create(blades), run_time=1.5)

        self.begin_3dillusion_camera_rotation(rate=0.15)
        self.play(Rotate(blades, angle=6 * PI, axis=OUT, run_time=5, rate_func=linear))
        self.stop_3dillusion_camera_rotation()

class Scene6_MassFlowRate(Scene):
    def construct(self):
        self.camera.background_color = "#0F172A"

        title = Text("Mass Flow Rate & Continuity Equation", font_size=32, color=BLUE).to_corner(UL)
        f1 = Text("m_dot = Density * Area * Velocity  (kg/s)", font_size=30, color=YELLOW).shift(UP * 0.5)
        f2 = Text("Continuity Eq: rho1 * A1 * V1 = rho2 * A2 * V2", font_size=28, color=GREEN).next_to(f1, DOWN, buff=0.5)
        ex = Text("Example: m_dot = 1000 kg/m^3 * 0.01 m^2 * 2 m/s = 20 kg/s", font_size=24, color=TEAL).next_to(f2, DOWN, buff=0.5)

        self.play(Write(title))
        self.play(Write(f1), Write(f2), Write(ex), run_time=3)

        pipe_top = Line(LEFT * 5 + UP * 2.5, RIGHT * 5 + UP * 2.5, color=WHITE)
        pipe_bot = Line(LEFT * 5 + UP * 1.5, RIGHT * 5 + UP * 1.5, color=WHITE)
        self.play(Create(pipe_top), Create(pipe_bot))

        particles = VGroup(*[Dot(point=LEFT * 3 + RIGHT * i * 0.6 + UP * 2.0, color=BLUE_A) for i in range(10)])
        self.play(Create(particles))
        self.play(particles.animate.shift(RIGHT * 3.0), run_time=2.5, rate_func=linear)

class Scene7_IsolatedSystem(Scene):
    def construct(self):
        self.camera.background_color = "#0F172A"

        title = Text("Isolated System: Thermos Flask & Universe", font_size=32, color=BLUE).to_corner(UL)
        f = Text("Neither Mass nor Energy Crosses Boundary (Q = 0, W = 0, dm = 0)", font_size=24, color=YELLOW).to_corner(DL)

        outer = RoundedRectangle(corner_radius=0.3, width=3.0, height=4.5, color=GREY)
        inner = RoundedRectangle(corner_radius=0.2, width=2.4, height=3.9, color=GOLD)
        vacuum = Text("Vacuum Insulation", font_size=20, color=TEAL).next_to(outer, RIGHT, buff=0.5)

        self.play(Write(title), Write(f))
        self.play(Create(outer), Create(inner), Write(vacuum), run_time=2)

        heat_arrow = Arrow(LEFT * 3, LEFT * 1.6, color=RED)
        block_x = Text("X", font_size=36, color=RED).move_to(LEFT * 1.5)
        self.play(Create(heat_arrow), Write(block_x), run_time=1.5)

class Scene8_Approaches(Scene):
    def construct(self):
        self.camera.background_color = "#0F172A"

        title = Text("Macroscopic vs Microscopic Approach", font_size=32, color=BLUE).to_corner(UL)

        left_box = Rectangle(width=5.5, height=4.5, color=GREEN).shift(LEFT * 3.2 + DOWN * 0.3)
        left_lbl = Text("MACROSCOPIC\n(Classical Thermodynamics)\n• Pressure P = 5 bar\n• Temperature T = 300 K\n• Volume V = 0.5 m^3", font_size=22, color=WHITE).move_to(left_box)

        right_box = Rectangle(width=5.5, height=4.5, color=ORANGE).shift(RIGHT * 3.2 + DOWN * 0.3)
        right_lbl = Text("MICROSCOPIC\n(Statistical Mechanics)\n• Molecular Velocity Vectors\n• Molecular Collisions\n• Kinetic Energy Distribution", font_size=22, color=WHITE).move_to(right_box)

        self.play(Write(title))
        self.play(Create(left_box), Write(left_lbl), Create(right_box), Write(right_lbl), run_time=3)

class Scene9_PhaseSystems(Scene):
    def construct(self):
        self.camera.background_color = "#0F172A"

        title = Text("Homogeneous vs Heterogeneous Systems", font_size=30, color=BLUE).to_corner(UL)

        b1 = Rectangle(width=4.5, height=4.0, color=TEAL).shift(LEFT * 3.0 + DOWN * 0.3)
        l1 = Text("HOMOGENEOUS\nSingle Phase\n(Pure Liquid Water)", font_size=22, color=WHITE).move_to(b1)

        b2 = Rectangle(width=4.5, height=4.0, color=YELLOW).shift(RIGHT * 3.0 + DOWN * 0.3)
        l2 = Text("HETEROGENEOUS\nMultiple Phases\n(Ice + Liquid Water)", font_size=22, color=WHITE).move_to(b2)

        self.play(Write(title))
        self.play(Create(b1), Write(l1), Create(b2), Write(l2), run_time=3)

class Scene10_ExamRevision(Scene):
    def construct(self):
        self.camera.background_color = "#0F172A"

        title = Text("GSSSB AAE Exam Concept Revision", font_size=32, color=RED).to_corner(UL)

        q1 = Text("Q1: Closed System Mass Transfer? --> NO (dm = 0)", font_size=24, color=WHITE).shift(UP * 1.5)
        q2 = Text("Q2: Open System Alternative Name? --> Control Volume (C.V.)", font_size=24, color=YELLOW).next_to(q1, DOWN, buff=0.4)
        q3 = Text("Q3: Adiabatic Boundary Heat Transfer? --> Q = 0", font_size=24, color=GREEN).next_to(q2, DOWN, buff=0.4)
        q4 = Text("Q4: Thermos Flask Type? --> Practical Isolated System", font_size=24, color=TEAL).next_to(q3, DOWN, buff=0.4)

        self.play(Write(title))
        self.play(Write(q1), Write(q2), Write(q3), Write(q4), run_time=3)

class Scene11_Summary(Scene):
    def construct(self):
        self.camera.background_color = "#0F172A"

        title = Text("Topic Summary & Core Checklist", font_size=32, color=GREEN).to_corner(UL)

        c1 = Text("✔ Fundamentals, Definitions & Principles Covered", font_size=24, color=WHITE).shift(UP * 1.2)
        c2 = Text("✔ Governing Formulas, SI Units & Governing Equations", font_size=24, color=YELLOW).next_to(c1, DOWN, buff=0.4)
        c3 = Text("✔ Step-by-Step Solved Numerical Calculations", font_size=24, color=TEAL).next_to(c2, DOWN, buff=0.4)
        c4 = Text("✔ Verified for GSSSB AAE Exam Preparation", font_size=26, color=GREEN).next_to(c3, DOWN, buff=0.5)

        self.play(Write(title))
        self.play(Write(c1), Write(c2), Write(c3), Write(c4), run_time=3)

# =========================================================
# SUBJECT TO MANIM CLASS MAPPER
# =========================================================

SUBJECT_MANIM_CLASS_MAP = {
    1: Scene1_OpeningHook,
    2: Scene6_MassFlowRate,
    3: Scene5_OpenSystem,
    4: Scene3_BoundaryTypes,
    5: Scene5_OpenSystem,
    6: Scene8_Approaches,
    7: Scene4_ClosedSystem,
    8: Scene1_OpeningHook,
    9: Scene9_PhaseSystems,
    10: Scene5_OpenSystem,
    11: Scene10_ExamRevision,
    12: Scene6_MassFlowRate,
    13: Scene8_Approaches,
    14: Scene11_Summary
}

def get_manim_class_name_for_subject(subject_id: int, scene_index: int):
    # Rotate through relevant dynamic scenes
    all_scenes = [
        Scene1_OpeningHook,
        Scene2_SystemDiagram,
        Scene3_BoundaryTypes,
        Scene4_ClosedSystem,
        Scene5_OpenSystem,
        Scene6_MassFlowRate,
        Scene7_IsolatedSystem,
        Scene8_Approaches,
        Scene9_PhaseSystems,
        Scene10_ExamRevision,
        Scene11_Summary
    ]
    base_idx = (subject_id + scene_index) % len(all_scenes)
    return all_scenes[base_idx].__name__

if __name__ == "__main__":
    print("Pure Dynamic Manim Motion Scenes Loaded.")
