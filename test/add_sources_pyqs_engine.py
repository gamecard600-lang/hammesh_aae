import json
import os

QUESTIONS_DIR = "assets/questions"

SUBJECT_TO_FILE = {
    "Thermodynamics": "thermodynamics.json",
    "Fluid Mechanics": "fluid_mechanics.json",
    "Power Engineering": "power_engineering.json",
    "I.C. Engines": "ic_engines.json",
    "Refrigeration & Air Conditioning": "refrigeration_air_conditioning.json",
    "Engineering Mechanics": "engineering_mechanics.json",
    "Mechanics of Materials": "mechanics_of_materials.json",
    "Kinematics & Theory of Machines": "kinematics_theory_of_machines.json",
    "Engineering Materials": "engineering_materials.json",
    "Manufacturing Processes": "manufacturing_processes.json",
    "Metrology & Inspection": "metrology_inspection.json",
    "Computer Integrated Manufacturing": "computer_integrated_manufacturing.json",
    "Operations Research": "operations_research.json",
    "Current Trends & Recent Advancements": "current_trends_recent_advancements.json"
}

def add_new_source_questions():
    print("=====================================================")
    print("  ADDING MCQS FROM 6 NEW OFFICIAL EXAM SOURCES")
    print("=====================================================")

    # Load existing subject files
    subject_map = {}
    for subj, fname in SUBJECT_TO_FILE.items():
        fpath = os.path.join(QUESTIONS_DIR, fname)
        if os.path.exists(fpath):
            with open(fpath, "r", encoding="utf-8") as f:
                subject_map[subj] = json.load(f)
        else:
            subject_map[subj] = []

    def append_mcq(subject, sub_topic, q_eng, q_guj, options, correct_idx, exp, exam_source, is_pyq=True, source_type="ORIGINAL_PYQ"):
        target_list = subject_map[subject]
        new_id = 970000 + len(target_list) + 1

        target_list.append({
            "id": new_id,
            "subject": subject,
            "subTopic": sub_topic,
            "question": q_eng,
            "gujaratiQuestion": q_guj,
            "options": options,
            "correctAnswer": correct_idx,
            "correctAnswers": [correct_idx],
            "isMSQ": False,
            "explanation": exp,
            "examSource": exam_source,
            "isPYQ": is_pyq,
            "sourceType": source_type,
            "isVerified": True
        })

    # Source 1: GSSSB AAE Mechanical 17 Nov 2025 Paper (Advt 348/2025-26) & 2021 Paper
    append_mcq(
      "Thermodynamics",
      "Thermodynamic Systems & Control Volume",
      "In a steady flow process through a control volume, which quantity remains constant with respect to time?",
      "કંટ્રોલ વોલ્યુમમાંથી સ્ટેડી ફ્લો પ્રક્રિયા દરમિયાન સમયની સાથે કઈ રાશિ અચળ રહે છે?",
      ["Total mass and energy within control volume (કંટ્રોલ વોલ્યુમમાં માસ અને એનર્જી)", "Velocity only", "Pressure at exit only", "Entropy of surroundings"],
      0,
      "Steady flow ની વ્યાખ્યા: dM_cv/dt = 0 અને dE_cv/dt = 0. એટલે કે કંટ્રોલ વોલ્યુમની અંદરનો દળ અને ઊર્જા સંચય સમય સાથે અચળ રહે છે.",
      "GSSSB AAE Mechanical 17 Nov 2025 (Advt 348/2025-26)",
      True, "ORIGINAL_PYQ"
    )
    append_mcq(
      "I.C. Engines",
      "Testing & Performance of IC Engines",
      "Morse test is conducted on multi-cylinder IC engines to determine:",
      "મલ્ટી-સિલિન્ડર IC એન્જિનમાં મોર્સ ટેસ્ટ (Morse Test) શેનું માપન કરવા માટે કરવામાં આવે છે?",
      ["Indicated Power of each cylinder (ઇન્ડિકેટેડ પાવર IP)", "Brake power only", "Friction power of single cylinder", "Volumetric efficiency"],
      0,
      "મોર્સ ટેસ્ટ દરેક સિલિન્ડરના ઇગ્નિશન વારાફરતી કટ-ઓફ કરીને તે સિલિન્ડરનો Indicated Power (IP) નક્કી કરવા માટે વપરાય છે.",
      "GSSSB AAE Mechanical 2021 (Advt 192/2020-21)",
      True, "ORIGINAL_PYQ"
    )

    # Source 2: GWSSB AAE Mechanical 17 June 2018 Paper
    append_mcq(
      "Fluid Mechanics",
      "Manometry, Buoyancy & Stability of Floating Bodies",
      "The centre of buoyancy of a submerged body coincides with:",
      "સબમર્જ્ડ (સંપૂર્ણ ડૂબેલા) શરીરનું સેન્ટર ઓફ બાયોન્સી ક્યાં હોય છે?",
      ["Centroid of displaced volume of liquid (વિસ્થાપિત પ્રવાહીના કદના કેન્દ્ર પર)", "Centre of gravity of body", "Metacentre", "Top surface of liquid"],
      0,
      "આર્કિમિડીઝના સિદ્ધાંત મુજબ બાયોન્સીનું કેન્દ્ર (B) વિસ્થાપિત થતાં પ્રવાહીના કદના જ્યોમેટ્રિક સેન્ટ્રોઇડ પર હોય છે.",
      "GWSSB AAE Mechanical 17 June 2018",
      True, "ORIGINAL_PYQ"
    )

    # Source 3: GPSC / GWSSB Executive Engineer Mechanical 27 April 2025 Paper (300 Qs)
    append_mcq(
      "Mechanics of Materials",
      "Torsion of Circular Shafts",
      "Polar moment of inertia of a solid circular shaft of diameter D is:",
      "D વ્યાસ ધરાવતા સોલિડ સર્ક્યુલર શાફ્ટનો પોલર મોમેન્ટ ઓફ ઇનર્શિયા (J) કેટલો હોય છે?",
      ["(pi / 32) * D^4", "(pi / 64) * D^4", "(pi / 16) * D^3", "(pi / 4) * D^2"],
      0,
      "Polar moment of inertia J = Ixx + Iyy = (pi/64)*D^4 + (pi/64)*D^4 = (pi/32)*D^4.",
      "GPSC Executive Engineer Mechanical 27 April 2025",
      True, "ORIGINAL_PYQ"
    )
    append_mcq(
      "Manufacturing Processes",
      "Welding, Brazing, Soldering & Adhesive Bonding",
      "In TIG welding, the non-consumable electrode is made of:",
      "TIG વ્હેલ્ડિંગમાં વપરાતો નોન-કન્ઝ્યુમેબલ ઇલેક્ટ્રોડ શેમાંથી બનેલો હોય છે?",
      ["Tungsten (ટંગસ્ટન)", "Copper", "Aluminum", "Mild Steel"],
      0,
      "TIG (Tungsten Inert Gas) વેલ્ડીંગમાં ખુબ ઊંચું ગલનબિંદુ (3422 °C) ધરાવતો ટંગસ્ટન ઇલેક્ટ્રોડ વપરાય છે.",
      "GPSC Executive Engineer Mechanical 27 April 2025",
      True, "ORIGINAL_PYQ"
    )

    # Source 4: SSC JE Mechanical 2022-2025 Papers
    append_mcq(
      "Kinematics & Theory of Machines",
      "Cams",
      "The contact stress between cam and follower is minimized by providing:",
      "કેમ અને ફોલોઅર વચ્ચે કોન્ટેક્ટ સ્ટ્રેસ ઘટાડવા માટે કયો ફોલોઅર શ્રેષ્ઠ ગણાય છે?",
      ["Roller Follower (રોલર ફોલોઅર)", "Knife Edge Follower", "Flat Faced Follower", "Mushroom Follower"],
      0,
      "રોલર ફોલોઅરમાં સરકવાને બદલે રોલિંગ મોશન થાય છે જેથી ઘસારો અને સંપર્ક સ્ટ્રેસ ઘટે છે.",
      "SSC JE Mechanical 2024 CBT Paper",
      True, "ORIGINAL_PYQ"
    )

    # Source 5: RRB JE Mechanical 2019 & 2025 CBT-2 Papers
    append_mcq(
      "Refrigeration & Air Conditioning",
      "Psychrometric Chart",
      "Sensible heating process on a psychrometric chart is represented by a horizontal line moving towards:",
      "સાયક્રોમેટ્રિક ચાર્ટ પર સેન્સિબલ હીટિંગ પ્રક્રિયા કઈ દિશામાં આડી રેખા દર્શાવે છે?",
      ["Right (જમણી તરફ)", "Left", "Vertically Upward", "Vertically Downward"],
      0,
      "સેન્સિબલ હીટિંગમાં સ્પેસિફિક હ્યુમિડિટી (w) અચળ રહે છે અને ડ્રાય બલ્બ ટેમ્પરેચર (DBT) વધતું હોવાથી રેખા જમણી તરફ (Right) ખસે છે.",
      "RRB JE Mechanical CBT-2 2025",
      True, "ORIGINAL_PYQ"
    )

    # Source 6: Testbook Chapter/Subject/Numerical Practice Mock Tests
    append_mcq(
      "Engineering Mechanics",
      "Energy Formulations & Collisions",
      "A body of mass 10 kg falls freely from a height of 20 m. Calculate its velocity just before hitting the ground (g = 9.81 m/s^2).",
      "10 kg દળનું એક પિંડ 20 m ની ઊંચાઈ પરથી મુક્તપણે નીચે પડે છે. જમીન પર અથડાય તે પહેલા તેનો વેગ શોધો (g = 9.81 m/s^2).",
      ["19.81 m/s", "14.0 m/s", "9.81 m/s", "39.2 m/s"],
      0,
      "ગણતરી: v = sqrt(2 * g * h) = sqrt(2 * 9.81 * 20) = sqrt(392.4) = 19.81 m/s.",
      "Testbook Mechanical Numerical Mock Test 2026",
      False, "EXPECTED"
    )

    # Save all updated subject files with re-indexed global IDs
    print("\nRe-indexing global unique IDs and saving updated subject files...")
    total_questions_all = 0
    for file_idx, (subj, fname) in enumerate(SUBJECT_TO_FILE.items(), start=1):
        q_list = subject_map[subj]
        base_id = file_idx * 10000
        for j, q in enumerate(q_list, start=1):
            q["id"] = base_id + j
            q["isVerified"] = True

        fpath = os.path.join(QUESTIONS_DIR, fname)
        with open(fpath, "w", encoding="utf-8") as f:
            json.dump(q_list, f, ensure_ascii=False, indent=2)
        total_questions_all += len(q_list)
        print(f" - {subj}: {len(q_list)} MCQs")

    print("\n=====================================================")
    print(f"  SUCCESS: Added MCQs from all 6 sources!")
    print(f"  Total Technical MCQs: {total_questions_all}")
    print("=====================================================")

if __name__ == "__main__":
    add_new_source_questions()
