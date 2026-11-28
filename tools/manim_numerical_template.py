"""
Manim Numerical Animation Template for GSSSB AAE Engineering Concepts & Numericals.
To run this file using Manim:
    manim -pql tools/manim_numerical_template.py NumericalProblem     (Low Quality Preview)
    manim -pqh tools/manim_numerical_template.py NumericalProblem     (High Quality 1080p60)
"""

from manim import *

class NumericalProblem(Scene):
    def construct(self):
        # Set Dark Background for High Contrast Engineering Chalkboard Look
        self.camera.background_color = "#1E1E1E"

        # 1. Given Data Section
        title = Text("Given Data:", font_size=36, color=BLUE).to_edge(UP)
        data_text = MathTex(r"P = 100 \text{ bar}, \quad V = 2 \text{ m}^3", font_size=40).next_to(title, DOWN, buff=0.3)

        self.play(Write(title))
        self.play(Write(data_text))
        self.wait(1)

        # 2. Formula Section
        formula_label = Text("Formula:", font_size=32, color=YELLOW).next_to(data_text, DOWN, buff=0.5)
        formula = MathTex(r"W = P \times \Delta V", font_size=44, color=YELLOW).next_to(formula_label, DOWN, buff=0.2)

        self.play(FadeIn(formula_label), Write(formula))
        self.wait(1.5)

        # 3. Calculation & Final Answer in Highlighted Box
        answer = MathTex(r"W = 200 \text{ kJ}", font_size=48, color=GREEN).next_to(formula_label, DOWN, buff=0.2)
        box = SurroundingRectangle(answer, color=GREEN, buff=0.25, corner_radius=0.1)

        # Transform formula into final answer with green bounding box
        self.play(Transform(formula, answer))
        self.play(Create(box))
        self.wait(3)
