import os
import sys
import json
import time
import subprocess
from manim import *

# =========================================================
# DEDICATED TOPIC-SPECIFIC MANIM ANIMATION CLASSES
# =========================================================

# --- SUBJECT 1: THERMODYNAMICS ---
class Scene1_ThermodynamicSystems(ThreeDScene):
    def construct(self):
        self.camera.background_color = "#0F172A"
        self.set_camera_orientation(phi=65 * DEGREES, theta=-45 * DEGREES)

        title = Text("Thermodynamic Systems & Control Volume", font_size=32, color=BLUE).to_corner(UL)
        eq = Text("Universe = System + Surroundings", font_size=32, color=YELLOW).to_corner(DL)
        self.add_fixed_in_frame_mobjects(title, eq)

        cylinder = Cylinder(radius=1.8, height=3.0, color=BLUE, fill_opacity=0.3, resolution=(12, 12))
        piston = Cylinder(radius=1.75, height=0.4, color=GREEN, fill_opacity=0.8, resolution=(12, 12)).shift(UP * 0.6)
        boundary = DashedVMobject(Circle(radius=1.9, color=YELLOW))

        self.play(Create(cylinder), Create(piston), Create(boundary), run_time=2)
        self.begin_3dillusion_camera_rotation(rate=0.15)
        self.play(piston.animate.shift(DOWN * 1.2), run_time=2.5)
        self.play(piston.animate.shift(UP * 1.2), run_time=2.5)
        self.stop_3dillusion_camera_rotation()

class Scene24_AirCompressors(ThreeDScene):
    def construct(self):
        self.camera.background_color = "#0F172A"
        self.set_camera_orientation(phi=60 * DEGREES, theta=-30 * DEGREES)

        title = Text("Reciprocating Air Compressor Operation", font_size=32, color=BLUE).to_corner(UL)
        eq = Text("Volumetric Efficiency eta_v = 1 + C - C*(r_p)^(1/n)", font_size=28, color=YELLOW).to_corner(DL)
        self.add_fixed_in_frame_mobjects(title, eq)

        cylinder = Cylinder(radius=1.6, height=3.2, color=BLUE, fill_opacity=0.25, resolution=(12, 12))
        piston = Cylinder(radius=1.55, height=0.4, color=GREEN, fill_opacity=0.8, resolution=(12, 12)).shift(UP * 0.8)
        rod = Cylinder(radius=0.15, height=2.2, color=GREY, fill_opacity=0.9, resolution=(12, 12)).shift(UP * 2.1)

        valves = VGroup(
            Circle(radius=0.2, color=RED, fill_opacity=0.8).shift(LEFT * 0.8 + DOWN * 1.6),
            Circle(radius=0.2, color=GREEN, fill_opacity=0.8).shift(RIGHT * 0.8 + DOWN * 1.6)
        )

        self.play(Create(cylinder), Create(piston), Create(rod), Create(valves), run_time=2)

        # Compression & Suction Strokes
        self.begin_3dillusion_camera_rotation(rate=0.15)
        self.play(piston.animate.shift(DOWN * 1.4), rod.animate.shift(DOWN * 1.4), run_time=2.5, rate_func=smooth)
        self.play(piston.animate.shift(UP * 1.4), rod.animate.shift(UP * 1.4), run_time=2.5, rate_func=smooth)
        self.stop_3dillusion_camera_rotation()

class Scene25_VaporPower(Scene):
    def construct(self):
        self.camera.background_color = "#0F172A"

        title = Text("Rankine Vapor Power Cycle (T-S Diagram)", font_size=32, color=BLUE).to_corner(UL)
        eq = Text("Thermal Efficiency eta = (Wt - Wp) / Q_in", font_size=30, color=YELLOW).to_corner(DL)
        self.add(title, eq)

        axes = Axes(x_range=[0, 8, 1], y_range=[0, 6, 1], x_length=7, y_length=4.5, axis_config={"color": GREY}).shift(DOWN * 0.3)
        self.play(Create(axes))

        # Vapor Dome & Rankine Cycle
        dome = FunctionGraph(lambda x: 4.5 * np.sin(x * np.pi / 8), x_range=[0, 8], color=CYAN)
        p1 = Dot(axes.c2p(1.5, 1.0), color=BLUE)
        p2 = Dot(axes.c2p(1.5, 3.5), color=GREEN)
        p3 = Dot(axes.c2p(6.0, 4.5), color=RED)
        p4 = Dot(axes.c2p(6.0, 1.0), color=YELLOW)

        cycle_lines = VGroup(
            Line(p1.get_center(), p2.get_center(), color=BLUE),
            Line(p2.get_center(), p3.get_center(), color=GREEN),
            Line(p3.get_center(), p4.get_center(), color=RED),
            Line(p4.get_center(), p1.get_center(), color=YELLOW)
        )

        self.play(Create(dome), run_time=2)
        self.play(Create(p1), Create(p2), Create(p3), Create(p4), Create(cycle_lines), run_time=3)

class Scene32_ICCombustion(ThreeDScene):
    def construct(self):
        self.camera.background_color = "#0F172A"
        self.set_camera_orientation(phi=65 * DEGREES, theta=-40 * DEGREES)

        title = Text("IC Engine Cylinder & Combustion Chamber", font_size=30, color=BLUE).to_corner(UL)
        tag = Text("SI Spark Ignition vs CI Compression Self-Ignition", font_size=24, color=YELLOW).to_corner(DL)
        self.add_fixed_in_frame_mobjects(title, tag)

        cylinder = Cylinder(radius=1.6, height=3.2, color=BLUE, fill_opacity=0.3, resolution=(12, 12))
        piston = Cylinder(radius=1.55, height=0.4, color=GREEN, fill_opacity=0.8, resolution=(12, 12)).shift(UP * 0.6)
        spark = Dot3D(point=[0, 0, 1.4], radius=0.15, color=RED)

        self.play(Create(cylinder), Create(piston), Create(spark), run_time=1.5)

        self.begin_3dillusion_camera_rotation(rate=0.15)
        self.play(piston.animate.shift(DOWN * 1.2), spark.animate.set_color(YELLOW), run_time=2.5)
        self.play(piston.animate.shift(UP * 1.2), spark.animate.set_color(RED), run_time=2.5)
        self.stop_3dillusion_camera_rotation()

class Scene45_VCRS(Scene):
    def construct(self):
        self.camera.background_color = "#0F172A"

        title = Text("Vapor Compression Refrigeration Cycle (VCRS)", font_size=30, color=BLUE).to_corner(UL)
        eq = Text("COP_R = Refrigerating Effect / Compressor Work = (h1 - h4) / (h2 - h1)", font_size=24, color=YELLOW).to_corner(DL)
        self.add(title, eq)

        # 4 Components Layout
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

        self.play(Create(comp), Write(lbl1), Create(cond), Write(lbl2), Create(exp_v), Write(lbl3), Create(evap), Write(lbl4), run_time=3)
        self.play(Create(arrows), run_time=2)

class Scene47_PsychrometricChart(Scene):
    def construct(self):
        self.camera.background_color = "#0F172A"

        title = Text("Psychrometric Chart & Moist Air Properties", font_size=30, color=BLUE).to_corner(UL)
        tag = Text("Dry Bulb Temp (DBT), Wet Bulb Temp (WBT), Relative Humidity (RH)", font_size=22, color=YELLOW).to_corner(DL)
        self.add(title, tag)

        axes = Axes(x_range=[0, 50, 10], y_range=[0, 30, 5], x_length=7, y_length=4.5, axis_config={"color": GREY}).shift(DOWN * 0.2)
        sat_curve = FunctionGraph(lambda x: 0.5 * np.exp(x / 12), x_range=[0, 42], color=CYAN).shift(LEFT * 0.5 + DOWN * 0.2)

        p1 = Dot(axes.c2p(30, 15), color=RED)
        p2 = Dot(axes.c2p(20, 10), color=BLUE)
        process_line = Arrow(p1.get_center(), p2.get_center(), color=YELLOW, stroke_width=4)

        self.play(Create(axes), Create(sat_curve), run_time=2)
        self.play(Create(p1), Create(p2), Create(process_line), run_time=2)

# =========================================================
# TOPIC CLASS MAP
# =========================================================
TOPIC_CLASS_MAP = {
    "thermo_01": Scene1_ThermodynamicSystems,
    "subj_3_topic_1": Scene24_AirCompressors,
    "subj_3_topic_2": Scene25_VaporPower,
    "subj_4_topic_1": Scene32_ICCombustion,
    "subj_5_topic_1": Scene45_VCRS,
    "subj_5_topic_3": Scene47_PsychrometricChart
}

def get_manim_class_for_topic(topic_id: str):
    return TOPIC_CLASS_MAP.get(topic_id, Scene1_ThermodynamicSystems)

if __name__ == "__main__":
    print("Dedicated Topic-Specific Manim Visual Renderer Loaded.")
