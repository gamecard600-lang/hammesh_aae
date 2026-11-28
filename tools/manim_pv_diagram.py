"""
Manim P-V Diagram (Pressure-Volume Diagram) Animation for Engineering & Physics Concepts.
Visualizes Isothermal Expansion (Process 1 -> 2) and highlights Work Done (Area under the curve).

To render:
    manim -pql tools/manim_pv_diagram.py PVDiagram    (Low quality preview)
    manim -pqh tools/manim_pv_diagram.py PVDiagram    (High quality 1080p60 output)
"""

from manim import *

class PVDiagram(Scene):
    def construct(self):
        # Set Dark Background for Engineering Blackboard aesthetic
        self.camera.background_color = "#1E1E1E"

        # 1. Create Graph Axes (X = Volume V, Y = Pressure P)
        axes = Axes(
            x_range=[0, 10, 1],
            y_range=[0, 10, 1],
            x_length=7,
            y_length=5,
            axis_config={"include_tip": True}
        )

        # Axis Labels (P and V)
        axes_labels = axes.get_axis_labels(x_label="Volume (V)", y_label="Pressure (P)")

        # Animation 1: Draw Graph Axes & Labels
        self.play(Create(axes), Write(axes_labels), run_time=2)

        # 2. Draw Isothermal Curve (P = c / V, c = 12, V from 1.5 to 8)
        curve = axes.plot(lambda x: 12 / x, x_range=[1.5, 8], color=RED)

        # State 1 and State 2 Points & Labels
        dot1 = Dot(axes.coords_to_point(1.5, 12 / 1.5), color=YELLOW)
        dot2 = Dot(axes.coords_to_point(8, 12 / 8), color=YELLOW)

        label1 = MathTex(r"1 (P_1, V_1)").next_to(dot1, UP)
        label2 = MathTex(r"2 (P_2, V_2)").next_to(dot2, RIGHT)

        # Animation 2: Draw Curve and State Points
        self.play(Create(curve), run_time=2)
        self.play(Create(dot1), Write(label1))
        self.play(Create(dot2), Write(label2))

        # 3. Highlight Work Done (Area under the curve)
        area = axes.get_area(curve, x_range=[1.5, 8], color=BLUE, opacity=0.3)

        # Work Done Formula
        work_formula = MathTex(r"W = \int_{V_1}^{V_2} P \, dV", font_size=36, color=WHITE).move_to(area.get_center())

        # Animation 3: Shade Area & Write Formula
        self.play(FadeIn(area), run_time=1.5)
        self.play(Write(work_formula))

        # Pause to allow student comprehension
        self.wait(3)
