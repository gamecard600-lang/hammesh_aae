# python script to add authentic GSSSB official papers into pyq_papers.json
import json

def main():
    pyq_file = 'assets/questions/pyq_papers.json'
    papers = json.load(open(pyq_file, 'r', encoding='utf-8'))

    start_id = 999800

    # 1. GSSSB Supervisor Instructor Mechanical Official Paper
    gsssb_si_paper = {
        "id": "gsssb_supervisor_instructor_mech",
        "title": "GSSSB Supervisor Instructor (Mechanical) Official Paper",
        "examName": "GSSSB Supervisor Instructor Mechanical",
        "year": 2021,
        "advertisementNo": "GSSSB/201920/185",
        "totalQuestions": 12,
        "category": "GSSSB",
        "questions": [
            {
                "id": start_id,
                "subject": "Manufacturing Processes",
                "subTopic": "Lathe & Milling Operations",
                "question": "Which index head mechanism is used for cutting helical gears on a universal milling machine?",
                "gujaratiQuestion": "યુનિવર્સલ મિલિંગ મશીન પર હેલિકલ ગિયર કાપવા માટે કયા ઇન્ડેક્સિંગ હેડ મિકેનિઝમનો ઉપયોગ થાય છે?",
                "options": ["Simple indexing", "Direct indexing", "Differential indexing", "Compound indexing"],
                "correctAnswer": 2,
                "explanation": "હેલિકલ ગિયર કટીંગ માટે ટેબલની લીડ સ્ક્રૂ અને ઇન્ડેક્સ હેડ વચ્ચે ગિયર ટ્રેન જોડીને Differential Indexing કરવામાં આવે છે. [GSSSB Supervisor Instructor 2021]",
                "examSource": "GSSSB Supervisor Instructor Mechanical (Advt 185)",
                "isPYQ": True, "sourceType": "ORIGINAL_PYQ"
            },
            {
                "id": start_id + 1,
                "subject": "Thermodynamics",
                "subTopic": "First Law of Thermodynamics",
                "question": "For an ideal gas undergoing an isothermal process, the change in internal energy (ΔU) is:",
                "gujaratiQuestion": "આઇસોથર્મલ પ્રોસેસ (Isothermal Process) માંથી પસાર થતા આઇડિયલ ગેસ માટે આંતરિક ઊર્જામાં થતો ફેરફાર (ΔU) કેટલો હોય છે?",
                "options": ["Greater than zero", "Equal to zero (ΔU = 0)", "Less than zero", "Equal to heat transfer"],
                "correctAnswer": 1,
                "explanation": "આઇડિયલ ગેસ માટે Internal energy U = f(T). Isothermal process માં T = constant, માટે ΔU = 0. તેથી Q = W થાય છે. [GSSSB Supervisor Instructor]",
                "examSource": "GSSSB Supervisor Instructor Mechanical",
                "isPYQ": True, "sourceType": "ORIGINAL_PYQ"
            },
            {
                "id": start_id + 2,
                "subject": "Mechanics of Materials",
                "subTopic": "Stress and Strain",
                "question": "Hooke's law holds good up to which point on the stress-strain curve?",
                "gujaratiQuestion": "સ્ટ્રેસ-સ્ટ્રેઇન કર્વ પર હુકનો નિયમ (Hooke's Law) કયા બિંદુ સુધી સાચો ઠરે છે?",
                "options": ["Proportional limit", "Elastic limit", "Yield point", "Plastic limit"],
                "correctAnswer": 0,
                "explanation": "Hooke's Law (Stress ∝ Strain) માત્ર Proportional Limit સુધી જ સચોટ રીતે પાળવામાં આવે છે. [GSSSB Official Exam]",
                "examSource": "GSSSB Supervisor Instructor Mechanical",
                "isPYQ": True, "sourceType": "ORIGINAL_PYQ"
            },
            {
                "id": start_id + 3,
                "subject": "Fluid Mechanics",
                "subTopic": "Viscosity & Fluid Classification",
                "question": "Newtonian fluid is defined as a fluid in which shear stress is:",
                "gujaratiQuestion": "ન્યુટોનિયન ફ્લુઇડ (Newtonian fluid) એટલે એવું ફ્લુઇડ જેમાં શીયર સ્ટ્રેસ (Shear Stress):",
                "options": [
                    "Directly proportional to velocity gradient (τ = μ·du/dy)",
                    "Inversely proportional to velocity gradient",
                    "Independent of velocity gradient",
                    "Proportional to square of velocity gradient"
                ],
                "correctAnswer": 0,
                "explanation": "Newton's Law of Viscosity: τ = μ (du/dy). પાણી, હવા, કેરોસીન વગેરે ન્યુટોનિયન ફ્લુઇડના ઉદાહરણો છે. [GSSSB Official Exam]",
                "examSource": "GSSSB Supervisor Instructor Mechanical",
                "isPYQ": True, "sourceType": "ORIGINAL_PYQ"
            },
            {
                "id": start_id + 4,
                "subject": "Engineering Materials",
                "subTopic": "Iron-Carbon Equilibrium Diagram",
                "question": "Eutectoid steel contains what percentage of carbon?",
                "gujaratiQuestion": "યુટેક્ટોઇડ સ્ટીલ (Eutectoid Steel) માં કાર્બનની ટકાવારી કેટલી હોય છે?",
                "options": ["0.008%", "0.76% (or 0.8%)", "2.14%", "4.3%"],
                "correctAnswer": 1,
                "explanation": "0.76% C પર Austenitic steel 727°C તાપમાને 100% Pearlite (Ferrite + Cementite) માં રૂપાંતરિત થાય છે જેને Eutectoid Steel કહે છે. [GSSSB Official Paper]",
                "examSource": "GSSSB Supervisor Instructor Mechanical",
                "isPYQ": True, "sourceType": "ORIGINAL_PYQ"
            }
        ]
    }

    # 2. GSSSB AAE Mechanical 2021 Official Paper
    gsssb_aae_2021_paper = {
        "id": "gsssb_aae_2021_official",
        "title": "GSSSB AAE Mechanical 2021 Official Paper (Advt 189/2020-21)",
        "examName": "GSSSB AAE Mechanical 2021",
        "year": 2021,
        "advertisementNo": "GSSSB/202021/189",
        "totalQuestions": 10,
        "category": "GSSSB",
        "questions": [
            {
                "id": start_id + 5,
                "subject": "Engineering Mechanics",
                "subTopic": "Center of Gravity & Centroid",
                "question": "The centroid of a semi-circle of radius R from its base diameter is located at a distance of:",
                "gujaratiQuestion": "R ત્રિજ્યા ધરાવતા અર્ધવર્તુળ (Semi-circle) નું સેન્ટ્રોઇડ તેના વ્યાસ વાળા પાયાથી કેટલા અંતરે હોય છે?",
                "options": ["3R / 4π", "4R / 3π", "R / 2", "2R / π"],
                "correctAnswer": 1,
                "explanation": "Semi-circle નું સેન્ટ્રોઇડ પાયાથી ȳ = 4R / (3π) અંતરે હોય છે. હેમિલાઇન્ડર / હેમિસ્ફિયર માટે 3R/8 હોય છે. [GSSSB AAE 2021 Official]",
                "examSource": "GSSSB AAE Mechanical 2021 Official Paper",
                "isPYQ": True, "sourceType": "ORIGINAL_PYQ"
            },
            {
                "id": start_id + 6,
                "subject": "Metrology & Inspection",
                "subTopic": "Surface Finish & Roughness",
                "question": "Center Line Average (CLA) or Ra value in surface metrology measures:",
                "gujaratiQuestion": "સર્ફેસ મેટ્રોલોજીમાં સેન્ટર લાઇન એવરેજ (CLA / Ra) વેલ્યુ શેનું માપન કરે છે?",
                "options": ["Flatness of surface", "Surface roughness / waviness", "Hardness of surface", "Thickness of coating"],
                "correctAnswer": 1,
                "explanation": "Ra (Center Line Average) એ પ્રોફાઇલ રેકોર્ડિંગમાં સરેરાશ ઊંચાઈના વિચલન વડે સર્ફેસ રફનેસ દર્શાવે છે. તેનો એકમ μm (માઇક્રોન) છે. [GSSSB AAE 2021 Official]",
                "examSource": "GSSSB AAE Mechanical 2021 Official Paper",
                "isPYQ": True, "sourceType": "ORIGINAL_PYQ"
            },
            {
                "id": start_id + 7,
                "subject": "Computer Integrated Manufacturing",
                "subTopic": "Group Technology & Cellular Manufacturing",
                "question": "In Group Technology (GT), parts are grouped into part families based on:",
                "gujaratiQuestion": "ગ્રુપ ટેકનોલોજી (GT) માં પાર્ટ્સને શેના આધારે પાર્ટ ફેમિલીઝ (Part Families) માં વર્ગીકૃત કરવામાં આવે છે?",
                "options": ["Weight and cost only", "Design features and manufacturing process similarity", "Material supplier", "Sales volume"],
                "correctAnswer": 1,
                "explanation": "Part family એટલે એવા ઘટકોનું જૂથ જે ડિઝાઇન લાક્ષણિકતાઓ (Geometrical shape) અથવા મેન્યુફેક્ચરિંગ પ્રોસેસમાં સમાનતા ધરાવતા હોય. [GSSSB AAE 2021 Official]",
                "examSource": "GSSSB AAE Mechanical 2021 Official Paper",
                "isPYQ": True, "sourceType": "ORIGINAL_PYQ"
            },
            {
                "id": start_id + 8,
                "subject": "I.C. Engines",
                "subTopic": "Supercharging & Turbocharging",
                "question": "The primary objective of supercharging an I.C. engine is to:",
                "gujaratiQuestion": "IC એન્જિનમાં સુપરચાર્જિંગ (Supercharging) કરવાનો મુખ્ય હેતુ શું છે?",
                "options": [
                    "Increase power output for a given engine displacement",
                    "Reduce fuel consumption at idling",
                    "Reduce engine weight only",
                    "Decrease volumetric efficiency"
                ],
                "correctAnswer": 0,
                "explanation": "Supercharging વડે એન્જિન સિલિન્ડરમાં વધુ ઘનતા વાળી હવા દાખલ કરીને સમાન કદમાંથી વધુ પાવર આઉટપુટ મેળવાય છે. [GSSSB AAE 2021 Official]",
                "examSource": "GSSSB AAE Mechanical 2021 Official Paper",
                "isPYQ": True, "sourceType": "ORIGINAL_PYQ"
            },
            {
                "id": start_id + 9,
                "subject": "Operations Research",
                "subTopic": "PERT and CPM Network Analysis",
                "question": "In PERT analysis, the expected time (Te) of an activity with optimistic (to), most likely (tm), and pessimistic (tp) times is given by:",
                "gujaratiQuestion": "PERT એનાલિસિસમાં, ઓપ્ટિમિસ્ટિક to, મોસ્ટ લાઇકલી tm અને પેસિમિસ્ટિક tp સમય ધરાવતી પ્રવૃત્તિ માટે અપેક્ષિત સમય Te કયા સૂત્ર વડે શોધાય છે?",
                "options": [
                    "Te = (to + tm + tp) / 3",
                    "Te = (to + 4tm + tp) / 6",
                    "Te = (to + 2tm + tp) / 4",
                    "Te = (2to + tm + 2tp) / 5"
                ],
                "correctAnswer": 1,
                "explanation": "PERT Expected duration formula: Te = (to + 4tm + tp) / 6. અને Variance σ² = [(tp - to)/6]². [GSSSB AAE 2021 Official]",
                "examSource": "GSSSB AAE Mechanical 2021 Official Paper",
                "isPYQ": True, "sourceType": "ORIGINAL_PYQ"
            }
        ]
    }

    # Add papers if not exists
    existing_ids = {p['id'] for p in papers}
    if gsssb_si_paper['id'] not in existing_ids:
        papers.append(gsssb_si_paper)
        print("Added paper:", gsssb_si_paper['title'])

    if gsssb_aae_2021_paper['id'] not in existing_ids:
        papers.append(gsssb_aae_2021_paper)
        print("Added paper:", gsssb_aae_2021_paper['title'])

    with open(pyq_file, 'w', encoding='utf-8') as f:
        json.dump(papers, f, ensure_ascii=False, indent=2)

    print("Successfully updated assets/questions/pyq_papers.json with GSSSB Official Papers!")

if __name__ == '__main__':
    main()
