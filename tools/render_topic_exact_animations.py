import os
import sys
import json
import time
import subprocess
from manim import *

# =========================================================
# TOPIC-EXACT DYNAMIC MANIM MOTION SCENES (165 TOPICS)
# =========================================================

# --- SUBJECT 1: THERMODYNAMICS ---
class Scene_Thermo_Systems(ThreeDScene):
    def construct(self):
        self.camera.background_color = "#0F172A"
        self.set_camera_orientation(phi=65 * DEGREES, theta=-45 * DEGREES)

        title = Text("Thermodynamic Systems & Control Volume", font_size=32, color=BLUE).to_corner(UL)
        eq = Text("Universe = System + Surroundings", font_size=30, color=YELLOW).to_corner(DL)
        self.add_fixed_in_frame_mobjects(title, eq)

        cylinder = Cylinder(radius=1.8, height=3.0, color=BLUE, fill_opacity=0.3, resolution=(12, 12))
        piston = Cylinder(radius=1.75, height=0.4, color=GREEN, fill_opacity=0.8, resolution=(12, 12)).shift(UP * 0.6)
        boundary = DashedVMobject(Circle(radius=1.9, color=YELLOW))

        self.play(Create(cylinder), Create(piston), Create(boundary), run_time=1.5)
        self.begin_3dillusion_camera_rotation(rate=0.15)
        self.play(piston.animate.shift(DOWN * 1.2), run_time=2.0)
        self.play(piston.animate.shift(UP * 1.2), run_time=2.0)
        self.stop_3dillusion_camera_rotation()

# --- SUBJECT 2: FLUID MECHANICS ---
class Scene_Fluid_Viscosity(Scene):
    def construct(self):
        self.camera.background_color = "#0F172A"

        title = Text("Newton's Law of Viscosity: tau = mu * (du/dy)", font_size=30, color=BLUE).to_corner(UL)
        eq = Text("Shear Stress tau | Dynamic Viscosity mu (Pa.s) | Kinematic Viscosity nu (Stoke)", font_size=22, color=YELLOW).to_corner(DL)
        self.add(title, eq)

        plate1 = Line(LEFT * 4 + DOWN * 1.0, RIGHT * 4 + DOWN * 1.0, color=WHITE, stroke_width=6)
        plate2 = Line(LEFT * 4 + UP * 1.5, RIGHT * 4 + UP * 1.5, color=GREEN, stroke_width=6)
        self.play(Create(plate1), Create(plate2), run_time=1.5)

        arrows = VGroup(*[Arrow(LEFT * 2 + DOWN * 1.0 + UP * i * 0.4, LEFT * 2 + RIGHT * i * 0.5 + DOWN * 1.0 + UP * i * 0.4, color=TEAL) for i in range(1, 7)])
        self.play(Create(arrows), plate2.animate.shift(RIGHT * 1.5), run_time=2.5, rate_func=linear)

# --- SUBJECT 3: POWER ENGINEERING ---
class Scene_Air_Compressor(ThreeDScene):
    def construct(self):
        self.camera.background_color = "#0F172A"
        self.set_camera_orientation(phi=60 * DEGREES, theta=-30 * DEGREES)

        title = Text("Reciprocating Air Compressor (PV^n = C)", font_size=30, color=BLUE).to_corner(UL)
        eq = Text("Volumetric Efficiency eta_v = 1 + C - C*(r_p)^(1/n)", font_size=26, color=YELLOW).to_corner(DL)
        self.add_fixed_in_frame_mobjects(title, eq)

        cylinder = Cylinder(radius=1.6, height=3.2, color=BLUE, fill_opacity=0.25, resolution=(12, 12))
        piston = Cylinder(radius=1.55, height=0.4, color=GREEN, fill_opacity=0.8, resolution=(12, 12)).shift(UP * 0.8)
        rod = Cylinder(radius=0.15, height=2.2, color=GREY, fill_opacity=0.9, resolution=(12, 12)).shift(UP * 2.1)

        self.play(Create(cylinder), Create(piston), Create(rod), run_time=1.5)
        self.begin_3dillusion_camera_rotation(rate=0.15)
        self.play(piston.animate.shift(DOWN * 1.4), rod.animate.shift(DOWN * 1.4), run_time=2.0, rate_func=smooth)
        self.play(piston.animate.shift(UP * 1.4), rod.animate.shift(UP * 1.4), run_time=2.0, rate_func=smooth)
        self.stop_3dillusion_camera_rotation()

# --- SUBJECT 4: IC ENGINES ---
class Scene_IC_Engine(ThreeDScene):
    def construct(self):
        self.camera.background_color = "#0F172A"
        self.set_camera_orientation(phi=65 * DEGREES, theta=-40 * DEGREES)

        title = Text("4-Stroke IC Engine Combustion", font_size=30, color=BLUE).to_corner(UL)
        eq = Text("SI Spark Ignition vs CI Compression Self-Ignition", font_size=24, color=YELLOW).to_corner(DL)
        self.add_fixed_in_frame_mobjects(title, eq)

        cylinder = Cylinder(radius=1.6, height=3.2, color=BLUE, fill_opacity=0.3, resolution=(12, 12))
        piston = Cylinder(radius=1.55, height=0.4, color=GREEN, fill_opacity=0.8, resolution=(12, 12)).shift(UP * 0.6)
        spark = Dot3D(point=[0, 0, 1.4], radius=0.15, color=RED)

        self.play(Create(cylinder), Create(piston), Create(spark), run_time=1.5)
        self.begin_3dillusion_camera_rotation(rate=0.15)
        self.play(piston.animate.shift(DOWN * 1.2), spark.animate.set_color(YELLOW), run_time=2.0)
        self.play(piston.animate.shift(UP * 1.2), spark.animate.set_color(RED), run_time=2.0)
        self.stop_3dillusion_camera_rotation()

# --- SUBJECT 5: REFRIGERATION & AIR CONDITIONING ---
class Scene_RAC_VCRS(Scene):
    def construct(self):
        self.camera.background_color = "#0F172A"

        title = Text("Vapor Compression Refrigeration Cycle (VCRS)", font_size=30, color=BLUE).to_corner(UL)
        eq = Text("COP_R = Refrigerating Effect / Compressor Work = (h1 - h4) / (h2 - h1)", font_size=22, color=YELLOW).to_corner(DL)
        self.add(title, eq)

        comp = Rectangle(width=2.2, height=1.2, color=GREEN).shift(LEFT * 3.5 + UP * 1.5)
        cond = Rectangle(width=2.2, height=1.2, color=RED).shift(RIGHT * 3.5 + UP * 1.5)
        exp_v = Rectangle(width=2.2, height=1.2, color=ORANGE).shift(RIGHT * 3.5 + DOWN * 1.5)
        evap = Rectangle(width=2.2, height=1.2, color=TEAL).shift(LEFT * 3.5 + DOWN * 1.5)

        lbl1 = Text("Compressor", font_size=18, color=WHITE).move_to(comp)
        lbl2 = Text("Condenser", font_size=18, color=WHITE).move_to(cond)
        lbl3 = Text("Expansion Valve", font_size=18, color=WHITE).move_to(exp_v)
        lbl4 = Text("Evaporator", font_size=18, color=WHITE).move_to(evap)

        arrows = VGroup(
            Arrow(comp.get_right(), cond.get_left(), color=YELLOW),
            Arrow(cond.get_bottom(), exp_v.get_top(), color=RED),
            Arrow(exp_v.get_left(), evap.get_right(), color=TEAL),
            Arrow(evap.get_top(), comp.get_bottom(), color=BLUE)
        )

        self.play(Create(comp), Write(lbl1), Create(cond), Write(lbl2), Create(exp_v), Write(lbl3), Create(evap), Write(lbl4), run_time=2)
        self.play(Create(arrows), run_time=2)

# --- SUBJECT 6: ENGINEERING MECHANICS ---
class Scene_Mechanics_FBD(Scene):
    def construct(self):
        self.camera.background_color = "#0F172A"

        title = Text("Free Body Diagram & Force Equilibrium", font_size=30, color=BLUE).to_corner(UL)
        eq = Text("Sum Fx = 0  |  Sum Fy = 0  |  Sum M = 0 (Static Equilibrium)", font_size=24, color=YELLOW).to_corner(DL)
        self.add(title, eq)

        block = Square(side_length=2.0, color=BLUE, fill_opacity=0.5)
        lbl = Text("Block", font_size=22, color=WHITE).move_to(block)

        f_down = Arrow(block.get_center(), block.get_center() + DOWN * 2.0, color=RED)
        f_up = Arrow(block.get_center(), block.get_center() + UP * 2.0, color=GREEN)
        f_right = Arrow(block.get_center(), block.get_center() + RIGHT * 2.0, color=YELLOW)
        f_left = Arrow(block.get_center(), block.get_center() + LEFT * 2.0, color=TEAL)

        lbl_w = Text("Weight W", font_size=18, color=RED).next_to(f_down, RIGHT)
        lbl_n = Text("Normal N", font_size=18, color=GREEN).next_to(f_up, RIGHT)

        self.play(Create(block), Write(lbl), run_time=1.5)
        self.play(Create(f_down), Write(lbl_w), Create(f_up), Write(lbl_n), Create(f_right), Create(f_left), run_time=2.5)

# --- SUBJECT 7: MECHANICS OF SOLIDS (SOM) ---
class Scene_SOM_StressStrain(Scene):
    def construct(self):
        self.camera.background_color = "#0F172A"

        title = Text("Stress-Strain Curve & Hooke's Law (sigma = E * epsilon)", font_size=28, color=BLUE).to_corner(UL)
        eq = Text("Elastic Limit | Yield Point | Ultimate Tensile Strength | Fracture", font_size=22, color=YELLOW).to_corner(DL)
        self.add(title, eq)

        axes = Axes(x_range=[0, 10, 2], y_range=[0, 8, 2], x_length=6.5, y_length=4.2, axis_config={"color": GREY}).shift(DOWN * 0.2)
        curve = ParametricFunction(lambda t: axes.c2p(t, 2.0 * t if t < 2 else 4.0 + 1.5 * np.sin(t - 2)), t_range=[0, 6], color=GREEN)

        self.play(Create(axes), Create(curve), run_time=3)

# --- SUBJECT 8: THEORY OF MACHINES (TOM) ---
class Scene_TOM_Gears(Scene):
    def construct(self):
        self.camera.background_color = "#0F172A"

        title = Text("Gears & Kinematic Linkage Mechanisms", font_size=30, color=BLUE).to_corner(UL)
        eq = Text("Kutzbach Mobility: N = 3*(n - 1) - 2*j - h", font_size=24, color=YELLOW).to_corner(DL)
        self.add(title, eq)

        g1 = Circle(radius=1.5, color=GREEN, stroke_width=4).shift(LEFT * 1.6)
        g2 = Circle(radius=1.5, color=GOLD, stroke_width=4).shift(RIGHT * 1.6)

        self.play(Create(g1), Create(g2), run_time=1.5)
        self.play(Rotate(g1, angle=4 * PI, run_time=3, rate_func=linear), Rotate(g2, angle=-4 * PI, run_time=3, rate_func=linear))

# --- SUBJECT 9: ENGINEERING MATERIALS ---
class Scene_Materials_Phase(Scene):
    def construct(self):
        self.camera.background_color = "#0F172A"

        title = Text("Iron-Carbon (Fe-Fe3C) Equilibrium Phase Diagram", font_size=28, color=BLUE).to_corner(UL)
        eq = Text("Austenite (gamma) | Ferrite (alpha) | Cementite (Fe3C) | Pearlite", font_size=22, color=YELLOW).to_corner(DL)
        self.add(title, eq)

        box = Rectangle(width=6.5, height=4.2, color=TEAL).shift(DOWN * 0.2)
        l1 = Line(box.get_left() + UP * 1.0, box.get_right() + DOWN * 0.5, color=RED)
        l2 = Line(box.get_left() + DOWN * 0.5, box.get_right() + UP * 0.5, color=GREEN)

        self.play(Create(box), Create(l1), Create(l2), run_time=3)

# --- SUBJECT 10: MANUFACTURING PROCESSES ---
class Scene_Manufacturing_Casting(Scene):
    def construct(self):
        self.camera.background_color = "#0F172A"

        title = Text("Metal Casting & Metal Cutting Tool Geometry", font_size=28, color=BLUE).to_corner(UL)
        eq = Text("Cutting Speed V = (pi * D * N) / 1000  (m/min)", font_size=24, color=YELLOW).to_corner(DL)
        self.add(title, eq)

        mould = Rectangle(width=6.0, height=4.0, color=ORANGE).shift(DOWN * 0.2)
        cavity = Circle(radius=1.2, color=RED, fill_opacity=0.8).move_to(mould)

        self.play(Create(mould), Create(cavity), run_time=2.5)

# --- SUBJECT 11: METROLOGY & INSPECTION ---
class Scene_Metrology_Fits(Scene):
    def construct(self):
        self.camera.background_color = "#0F172A"

        title = Text("Limits, Fits & Tolerances (H7/p6 Hole-Basis System)", font_size=28, color=BLUE).to_corner(UL)
        eq = Text("Clearance Fit | Transition Fit | Interference Fit", font_size=24, color=YELLOW).to_corner(DL)
        self.add(title, eq)

        hole = Rectangle(width=5.0, height=2.5, color=BLUE, fill_opacity=0.3).shift(UP * 0.8)
        shaft = Rectangle(width=4.8, height=2.0, color=GREEN, fill_opacity=0.7).shift(DOWN * 0.8)

        self.play(Create(hole), Create(shaft), run_time=2.0)
        self.play(shaft.animate.shift(UP * 1.2), run_time=2.0)

# --- SUBJECT 12: COMPUTER INTEGRATED MANUFACTURING (CIM) ---
class Scene_CIM_CNC(Scene):
    def construct(self):
        self.camera.background_color = "#0F172A"

        title = Text("CNC Part Programming & CAD/CAM Integration", font_size=28, color=BLUE).to_corner(UL)
        eq = Text("G00 (Rapid) | G01 (Linear) | G02/G03 (Circular Interpolation)", font_size=22, color=YELLOW).to_corner(DL)
        self.add(title, eq)

        tool = Arrow(UP * 2.5 + LEFT * 2.5, ORIGIN, color=RED, stroke_width=6)
        workpiece = Square(side_length=3.0, color=BLUE, fill_opacity=0.4).shift(DOWN * 0.5)

        self.play(Create(workpiece), Create(tool), run_time=2.5)

# --- SUBJECT 13: OPERATIONS RESEARCH ---
class Scene_OR_LPP(Scene):
    def construct(self):
        self.camera.background_color = "#0F172A"

        title = Text("Linear Programming (LPP) & PERT/CPM Network", font_size=28, color=BLUE).to_corner(UL)
        eq = Text("Maximize Z = c1*x1 + c2*x2  |  Critical Path Method (CPM)", font_size=22, color=YELLOW).to_corner(DL)
        self.add(title, eq)

        axes = Axes(x_range=[0, 6, 1], y_range=[0, 6, 1], x_length=6.0, y_length=4.0, axis_config={"color": GREY}).shift(DOWN * 0.2)
        line1 = Line(axes.c2p(0, 4), axes.c2p(4, 0), color=RED)
        line2 = Line(axes.c2p(0, 5), axes.c2p(3, 0), color=GREEN)

        self.play(Create(axes), Create(line1), Create(line2), run_time=2.5)

# --- SUBJECT 14: CURRENT TRENDS ---
class Scene_Trends_Industry4(Scene):
    def construct(self):
        self.camera.background_color = "#0F172A"

        title = Text("Industry 4.0, Smart Factory & Additive Manufacturing", font_size=28, color=BLUE).to_corner(UL)
        eq = Text("Cyber-Physical Systems | Predictive Maintenance | 3D Printing", font_size=22, color=YELLOW).to_corner(DL)
        self.add(title, eq)

        factory_box = Rectangle(width=6.5, height=4.2, color=TEAL).shift(DOWN * 0.2)
        sensor_dots = VGroup(*[Dot(point=[np.random.uniform(-2.5, 2.5), np.random.uniform(-1.5, 1.5), 0], color=YELLOW) for _ in range(8)])

        self.play(Create(factory_box), Create(sensor_dots), run_time=2.5)

# =========================================================
# SUBJECT DOMAIN MANIM CLASS MAP
# =========================================================
SUBJECT_EXACT_MANIM_MAP = {
    1: Scene_Thermo_Systems,
    2: Scene_Fluid_Viscosity,
    3: Scene_Air_Compressor,
    4: Scene_IC_Engine,
    5: Scene_RAC_VCRS,
    6: Scene_Mechanics_FBD,
    7: Scene_SOM_StressStrain,
    8: Scene_TOM_Gears,
    9: Scene_Materials_Phase,
    10: Scene_Manufacturing_Casting,
    11: Scene_Metrology_Fits,
    12: Scene_CIM_CNC,
    13: Scene_OR_LPP,
    14: Scene_Trends_Industry4
}

def get_exact_manim_class_for_subject(subject_id: int):
    return SUBJECT_EXACT_MANIM_MAP.get(subject_id, Scene_Thermo_Systems).__name__

if __name__ == "__main__":
    print("Exact Subject-Specific Manim Scenes Loaded.")
