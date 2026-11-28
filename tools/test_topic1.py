"""
Topic 001: Thermodynamic Systems & Control Volume
Subject: Thermodynamics
Video ID: VID-MOD01-TOPIC001-V01

To Render High-Quality 1080p Video:
    manim -pqh tools/test_topic1.py Topic001_ThermoSystems
"""

from manim import *

class Topic001_ThermoSystems(Scene):
    def construct(self):
        # Set Dark Background for Engineering Classroom aesthetic
        self.camera.background_color = "#1E1E1E"

        # 1. Title
        title = Text("1. Thermodynamic Systems & Control Volume", font_size=36, color=BLUE).to_edge(UP)
        self.play(Write(title), run_time=1.5)
        self.wait(1)

        # 2. Draw System
        system_box = RoundedRectangle(corner_radius=0.5, height=3, width=4, color=GREEN, fill_opacity=0.2)
        system_text = Text("System", font_size=32, color=WHITE).move_to(system_box.get_center())

        self.play(Create(system_box))
        self.play(Write(system_text))
        self.wait(1)

        # 3. Draw Boundary (Dashed Line)
        boundary = DashedVMobject(RoundedRectangle(corner_radius=0.5, height=3, width=4, color=YELLOW))
        boundary_text = Text("Boundary (Real or Imaginary)", font_size=24, color=YELLOW).next_to(boundary, RIGHT)

        self.play(Create(boundary))
        self.play(Write(boundary_text))
        self.wait(1)

        # 4. Draw Surroundings
        surroundings_text = Text("Surroundings", font_size=32, color=GREY).to_edge(DL).shift(UP * 1 + RIGHT * 1)
        universe_text = MathTex(r"\text{System} + \text{Surroundings} = \text{Universe}", font_size=36, color=ORANGE).to_edge(DOWN)

        self.play(Write(surroundings_text))
        self.play(Write(universe_text))
        self.wait(2)

        # 5. Clear screen and show Types of Systems
        self.play(
            FadeOut(system_box),
            FadeOut(system_text),
            FadeOut(boundary),
            FadeOut(boundary_text),
            FadeOut(surroundings_text),
            FadeOut(universe_text)
        )

        types_title = Text("Types of Systems", font_size=32, color=BLUE).shift(UP * 2)
        open_sys = Text("1. Open System (Mass ✔, Energy ✔)", font_size=28)
        closed_sys = Text("2. Closed System / Control Mass (Mass ✖, Energy ✔)", font_size=28)
        iso_sys = Text("3. Isolated System (Mass ✖, Energy ✖)", font_size=28)

        sys_group = VGroup(open_sys, closed_sys, iso_sys).arrange(DOWN, aligned_edge=LEFT, buff=0.5).next_to(types_title, DOWN, buff=0.8)

        self.play(Write(types_title))
        self.play(Write(open_sys))
        self.wait(0.5)
        self.play(Write(closed_sys))
        self.wait(0.5)
        self.play(Write(iso_sys))
        self.wait(3)
