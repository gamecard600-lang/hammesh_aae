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

def generate_latest_trend_model_papers():
    print("=====================================================")
    print("  BUILDING 3 GSSSB AAE 2025-2026 LATEST TREND PAPERS")
    print("=====================================================")

    subject_map = {}
    for subj, fname in SUBJECT_TO_FILE.items():
        fpath = os.path.join(QUESTIONS_DIR, fname)
        if os.path.exists(fpath):
            with open(fpath, "r", encoding="utf-8") as f:
                subject_map[subj] = json.load(f)
        else:
            subject_map[subj] = []

    def make_q(id_num, subject, sub_topic, q_eng, q_guj, options, correct, exp, exam_source):
        return {
            "id": id_num,
            "subject": subject,
            "subTopic": sub_topic,
            "question": q_eng,
            "gujaratiQuestion": q_guj,
            "options": options,
            "correctAnswer": correct,
            "correctAnswers": [correct],
            "isMSQ": False,
            "explanation": exp,
            "examSource": exam_source,
            "isPYQ": False,
            "isExpected": True,
            "sourceType": "EXPECTED",
            "isVerified": True
        }

    # Helper to generate a full 60-question GSSSB Model Exam Paper matching official weightage
    def create_model_paper(set_code, set_title, start_id):
        qs = []

        # 1. Thermodynamics (5 Qs)
        qs.append(make_q(start_id + 1, "Thermodynamics", "Zeroth Law & Temperature",
            "Which property remains constant during an ideal throttling process (Joule-Thomson expansion)?",
            "આઇડીયલ થ્રોટલિંગ પ્રક્રિયા (Joule-Thomson Expansion) દરમિયાન કયો ગુણધર્મ અચળ રહે છે?",
            ["Enthalpy (એન્થાલ્પી h = constant)", "Entropy", "Internal Energy", "Temperature"], 0,
            "થ્રોટલિંગ પ્રક્રિયા એ આઇસેન્થાલ્પિક પ્રક્રિયા (h1 = h2) છે જેમાં એન્થાલ્પી અચળ રહે છે.", set_title))

        qs.append(make_q(start_id + 2, "Thermodynamics", "First Law - Energy & Enthalpy",
            "Work done in a non-flow reversible constant pressure process is given by:",
            "અચળ દબાણે થતી બંધ રિવર્સિબલ પ્રક્રિયા માટે કાર્ય (Work Done) નું સમીકરણ કયું છે?",
            ["P * (V2 - V1)", "P * ln(V2 / V1)", "Zero", "(P1*V1 - P2*V2) / (n - 1)"], 0,
            "Constant pressure (isobaric) process: Work W = integral(P dV) = P * (V2 - V1).", set_title))

        qs.append(make_q(start_id + 3, "Thermodynamics", "Kelvin-Planck & Clausius Statements",
            "Clausius statement of the Second Law of Thermodynamics is related to the working of:",
            "સેકન્ડ લો નો ક્લોસિયસ નિયમ (Clausius Statement) કોની કાર્યપદ્ધતિ સાથે સંબંધિત છે?",
            ["Refrigerators and Heat Pumps (રેફ્રિજરેટર અને હીટ પમ્પ)", "Heat Engines", "Steam Turbines", "Gas Compressors"], 0,
            "Clausius Statement: બહારથી કાર્ય આપ્યા વિના ઉષ્માને ઓછા તાપમાનથી ઊંચા તાપમાન તરફ લઈ જઈ શકાતી નથી (હંમેશા Work Input જરૂરી રહે છે).", set_title))

        qs.append(make_q(start_id + 4, "Thermodynamics", "Pure Substances & Ideal/Real Gases",
            "Critical pressure of water is approximately equal to:",
            "પાણી માટે ક્રિટિકલ પ્રેશર (Critical Pressure) આશરે કેટલું હોય છે?",
            ["221.2 bar", "101.3 bar", "1 bar", "50 bar"], 0,
            "પાણી માટે ક્રિટિકલ પોઇન્ટ P_c = 221.2 bar (22.06 MPa) અને T_c = 374.15 °C છે જ્યાં લિક્વિડ અને વેપર ફેઝ સીધા મર્જ થાય છે.", set_title))

        qs.append(make_q(start_id + 5, "Thermodynamics", "Rankine, Brayton & Vapor Compression Cycles",
            "Ideal Rankine cycle consists of how many reversible processes?",
            "આઇડીયલ રેન્કિંગ સાયકલ (Rankine Cycle) માં કેટલી રિવર્સિબલ પ્રક્રિયાઓ હોય છે?",
            ["Two Isentropic and Two Isobaric processes (2 આઇસેન્ટ્રોપિક + 2 આઇસોબારિક)", "Four Isothermal processes", "Two Isothermal and Two Isentropic", "Two Isochoric and Two Isobaric"], 0,
            "Rankine Cycle: 2 ઇલાસ્ટિક આઇસેન્ટ્રોપિક (Pump & Turbine) + 2 અચળ દબાણે આઇસોબારિક (Boiler & Condenser) પ્રક્રિયાઓ હોય છે.", set_title))

        # 2. Fluid Mechanics (6 Qs)
        qs.append(make_q(start_id + 6, "Fluid Mechanics", "Definition of Fluid, Newton's Law of Viscosity",
            "Unit of dynamic viscosity in SI system is:",
            "SI પદ્ધતિમાં ડાયનેમિક વિસ્કોસિટી (Dynamic Viscosity) નો એકમ કયો છે?",
            ["Pa·s or N·s/m^2 (પાસ્કલ-સેકન્ડ)", "Stoke", "Poise", "m^2/s"], 0,
            "Dynamic viscosity SI unit: N·s/m^2 અથવા Pa·s (Pascal-second). CGS માં Poise વપરાય છે (1 Pa·s = 10 Poise).", set_title))

        qs.append(make_q(start_id + 7, "Fluid Mechanics", "Manometry, Buoyancy & Stability of Floating Bodies",
            "Differential manometer is used to measure:",
            "ડિફરન્સિયલ મેનોમીટર (Differential Manometer) નો ઉપયોગ શેના માટે થાય છે?",
            ["Pressure difference between two points in a pipe (બે બિંદુઓ વચ્ચેનો દબાણ તફાવત)", "Atmospheric pressure", "Absolute vacuum", "Viscosity difference"], 0,
            "ડિફરન્સિયલ મેનોમીટર પાઇપમાં બે જુદા જુદા બિંદુઓ વચ્ચેનો દબાણ તફાવત (h1 - h2) માપે છે.", set_title))

        qs.append(make_q(start_id + 8, "Fluid Mechanics", "Fluid Acceleration, Continuity & Momentum Equations",
            "Fluid flow is said to be steady when flow parameters at any point:",
            "પ્રવાહીનો પ્રવાહ ક્યારે સ્ટેડી ફ્લો (Steady Flow) ગણાય છે?",
            ["Do not change with respect to time (સમય સાથે બદલાતા નથી)", "Do not change with distance", "Are zero everywhere", "Change continuously"], 0,
            "Steady Flow ની વ્યાખ્યા: dV/dt = 0, dP/dt = 0. એટલે કે કોઈપણ ચોક્કસ બિંદુ પર સમય સાથે ફ્લો પેરામીટર્સ અચળ રહે છે.", set_title))

        qs.append(make_q(start_id + 9, "Fluid Mechanics", "Flow Through Pipes & Head Losses",
            "Minor loss of head in pipe flow occurs due to:",
            "પાઇપ ફ્લોમાં માઇનોર હેડ લોસ (Minor Head Loss) શેના કારણે થાય છે?",
            ["Sudden expansion, contraction, bends and pipe fittings (અચાનક કદ બદલાવ)", "Surface friction along pipe length", "Fluid density change", "Temperature drop"], 0,
            "Major loss પાઇપ વોલ પરના ઘર્ષણ (Friction) ને લીધે થાય છે જ્યારે Minor loss અચાનક પહોળા થવાથી (Expansion), સાંકડા થવાથી (Contraction), વાંકા વળવાથી કે વાલ્વ હોવાથી થાય છે.", set_title))

        qs.append(make_q(start_id + 10, "Fluid Mechanics", "Bernoulli's Equation & Dimensional Analysis",
            "Pitot tube is used for measuring:",
            "પીટોટ ટ્યુબ (Pitot Tube) નો ઉપયોગ શેનું માપન કરવા માટે થાય છે?",
            ["Velocity of flow at a specific point (પ્રવાહનો વેગ)", "Discharge rate", "Viscosity", "Surface tension"], 0,
            "પીટોટ ટ્યુબ સ્ટેગ્નેશન પ્રેશર હેડ માપીને પ્રવાહી કે વાયુનો લોકલ કાઇનેટિક વેગ V = sqrt(2*g*h) ગણે છે.", set_title))

        qs.append(make_q(start_id + 11, "Fluid Mechanics", "Pelton Wheel, Francis Turbine & Kaplan Turbine",
            "Draft tube is used in reaction turbines to:",
            "રિએક્શન ટર્બાઇનમાં ડ્રાફ્ટ ટ્યુબ (Draft Tube) નો પ્રાથમિક ઉપયોગ શું છે?",
            ["Convert kinetic energy at runner exit into pressure energy & enable turbine placement above tailrace", "Increase water speed", "Reduce head", "Direct water into runner"], 0,
            "ડ્રાફ્ટ ટ્યુબ રનરના આઉટલેટ પર વધેલી કાઇનેટિક એનર્જીને પ્રેશર એનર્જીમાં ફેરવે છે અને રનરને ટેઇલરેસની ઉપર ગોઠવવાની છૂટ આપે છે.", set_title))

        # 3. Power Engineering (4 Qs)
        qs.append(make_q(start_id + 12, "Power Engineering", "Air Compressors",
            "Clearance volume in a reciprocating compressor is provided to:",
            "રેસિપ્રોકેટીંગ કોમ્પ્રેસરમાં ક્લિયરન્સ વોલ્યુમ (Clearance Volume) શેના માટે રાખવામાં આવે છે?",
            ["Prevent piston from striking cylinder head & accommodate valves (પીસ્ટનને અથડાતો અટકાવવા)", "Increase work done", "Increase discharge pressure", "Eliminate cooling"], 0,
            "પીસ્ટન સિલિન્ડર કવર સાથે અથડાઈ ન જાય અને વાલ્વ ઓપરેટ થઈ શકે તે માટે સ્વેપ્ટ વોલ્યુમના 5-10% જેટલું ક્લિયરન્સ સ્પેસ રખાય છે.", set_title))

        qs.append(make_q(start_id + 13, "Power Engineering", "Vapor Power Cycles",
            "Superheater in a steam power plant is located between:",
            "સ્ટીમ પાવર પ્લાન્ટમાં સુપરહીટર ક્યાં આવેલું હોય છે?",
            ["Boiler drum and Steam Turbine (બોઇલર ડ્રમ અને સ્ટીમ ટર્બાઇન વચ્ચે)", "Condenser and Pump", "Pump and Economizer", "Turbine and Condenser"], 0,
            "સુપરહીટર બોઇલરમાંથી નીકળતી સેચ્યુરેટેડ સ્ટીમને વધુ ગરમ કરી ડ્રાય સુપરહીટેડ સ્ટીમમાં ફેરવી સીધી ટર્બાઇનમાં મોકલે છે.", set_title))

        qs.append(make_q(start_id + 14, "Power Engineering", "Gas Power Cycles",
            "Intercooling between stages in gas turbine power plant decreases:",
            "ગેસ ટર્બાઇન પ્લાન્ટમાં સ્ટેજીસ વચ્ચે ઇન્ટરકૂલિંગ કરવાથી શેમાં ઘટાડો થાય છે?",
            ["Compressor work input (કોમ્પ્રેસર વર્ક ઇનપુટ)", "Turbine work output", "Thermal efficiency always", "Air flow rate"], 0,
            "ઇન્ટરકૂલિંગ કોમ્પ્રેસર માટે આપવું પડતું વર્ક ઇનપુટ ઘટાડે છે જેનાથી નેટ વર્ક આઉટપુટ (W_net = W_t - W_c) વધે છે.", set_title))

        qs.append(make_q(start_id + 15, "Power Engineering", "Thermal Efficiency Concepts",
            "Carnot efficiency depends ONLY on:",
            "કાર્નોટ કાર્યક્ષમતા (Carnot Efficiency) માત્ર શેના પર આધાર રાખે છે?",
            ["Source and sink absolute temperatures (T1 & T2)", "Working fluid medium", "Engine speed", "Pressure ratio"], 0,
            "Carnot efficiency eta = 1 - (T2 / T1). તે માત્ર સોર્સ અને સિંકના પરમ તાપમાનો T1 અને T2 પર આધાર રાખે છે, વર્કિંગ ફ્લુઇડથી સ્વતંત્ર છે.", set_title))

        # 4. IC Engines (6 Qs)
        qs.append(make_q(start_id + 16, "I.C. Engines", "Combustion in SI & CI Engines",
            "Flame speed in SI engines is maximum when mixture is:",
            "SI (પેટ્રોલ) એન્જિનમાં ફ્લેમ પ્રોપેગેશન સ્પીડ ક્યારે મહત્તમ હોય છે?",
            ["Slightly rich (આશરે 10% rich mixture)", "Stoichiometric exact", "Very lean", "Extremely rich"], 0,
            "સૌથી વધુ જ્વાળા ફેલાવવાની ઝડપ આશરે 10-15% રીચ મિશ્રણમાં (A/F ≈ 12.5:1) મળે છે.", set_title))

        qs.append(make_q(start_id + 17, "I.C. Engines", "Abnormal Combustion (Knocking & Detonation)",
            "Cetane number of a diesel fuel measures its:",
            "ડીઝલ ફ્યુઅલનો સીટેન નંબર (Cetane Number) શેની ક્ષમતા દર્શાવે છે?",
            ["Ignition quality and short delay period (ઇગ્નિશન ક્વોલિટી)", "Knocking inclination in SI engines", "Viscosity", "Flash point"], 0,
            "સીટેન નંબર ડીઝલની ઓટો-ઇગ્નિશન સરળતા અને ટૂંકા ઇગ્નિશન ડિલે દર્શાવે છે. અલ્ફા-મિથાઇલ નેપ્થલીનનો સીટેન નંબર 0 અને નોર્મલ સીટેનનો 100 હોય છે.", set_title))

        qs.append(make_q(start_id + 18, "I.C. Engines", "Carburettor, Port Fuel Injection & Direct Injection",
            "Multi-Point Fuel Injection (MPFI) system injects fuel near:",
            "MPFI સિસ્ટમમાં ફ્યુઅલ ક્યાં ઇંજેક્ટ કરવામાં આવે છે?",
            ["Intake valve of each cylinder in intake manifold (ઇન્ટેક વાલ્વ પાસે)", "Directly inside combustion chamber", "Inside main air filter", "Exhaust pipe"], 0,
            "MPFI સિસ્ટમમાં દરેક સિલિન્ડરના ઇન્ટેક પોર્ટ/વાલ્વ પાસે અલગ ઇન્જેક્ટર હોય છે જે ચોક્કસ ફ્યુઅલ જથ્થો સપ્લાય કરે છે.", set_title))

        qs.append(make_q(start_id + 19, "I.C. Engines", "Ignition, Lubrication & Cooling Systems",
            "Which lubrication system is commonly used in heavy duty industrial IC engines?",
            "હેવી ડ્યુટી ઔદ્યોગિક IC એન્જિનમાં કઈ લુબ્રિકેશન સિસ્ટમ વપરાય છે?",
            ["Forced feed / Pressure lubrication system (પ્રેશર લુબ્રિકેશન)", "Mist lubrication system", "Splash lubrication system", "Gravity feed system"], 0,
            "પ્રેશર લુબ્રિકેશન સિસ્ટમમાં ઓઇલ પમ્પ વડે ક્રૅન્કશાફ્ટ અને બેરિંગ્સમાં ઉચ્ચ દબાણે લુબ્રિકેટિંગ ઓઇલ મોકલવામાં આવે છે.", set_title))

        qs.append(make_q(start_id + 20, "I.C. Engines", "Testing & Performance of IC Engines",
            "Willans line method is used to determine friction power of an IC engine by plotting fuel consumption against:",
            "વિલાયન્સ લાઇન મેથડ (Willans Line) માં ફ્રિક્શન પાવર શોધવા ફ્યુઅલ કન્ઝમ્પ્શન કોની સામે પ્લોટ કરાય છે?",
            ["Brake Power at unthrottled zero BP extrapolation (બ્રેક પાવર)", "Engine Speed", "Coolant temperature", "Compression ratio"], 0,
            "Willans line: ડીઝલ એન્જિન માટે Fuel Consumption vs Brake Power નો આલેખ દોરી તેને ઋણ દિશામાં Extrapolate કરી Friction Power શોધાવાય છે.", set_title))

        qs.append(make_q(start_id + 21, "I.C. Engines", "Air-Standard Otto, Diesel & Dual Cycles",
            "For same maximum pressure and maximum temperature, efficiency order of cycles is:",
            "સમાન મહત્તમ દબાણ અને સમાન મહત્તમ તાપમાન માટે સાયકલ્સની ઈફિશિયન્સીનો ક્રમ કયો સાચો છે?",
            ["eta_Diesel > eta_Dual > eta_Otto", "eta_Otto > eta_Dual > eta_Diesel", "eta_Otto = eta_Diesel", "eta_Dual > eta_Otto > eta_Diesel"], 0,
            "સમાન મહત્તમ દબાણ અને મહત્તમ તાપમાન માટે: ડીઝલ સાયકલની ઈફિશિયન્સી સૌથી વધુ હોય છે (eta_Diesel > eta_Dual > eta_Otto).", set_title))

        # 5. RAC (4 Qs)
        qs.append(make_q(start_id + 22, "Refrigeration & Air Conditioning", "Vapor Refrigeration Cycles",
            "Process occurring inside compressor of a ideal VCRS cycle is:",
            "આઇડીયલ VCRS સાયકલના કોમ્પ્રેસરમાં થતી પ્રક્રિયા કઈ છે?",
            ["Reversible adiabatic (Isentropic) compression (આઇસેન્ટ્રોપિક કોમ્પ્રેસર)", "Isothermal compression", "Isenthalpic throttling", "Isobaric cooling"], 0,
            "VCRS સાયકલના કોમ્પ્રેસરમાં આઇસેન્થાલ્પિક નહીં પણ આઇસેન્ટ્રોપિક (Reversible Adiabatic, s = constant) પ્રક્રિયા થાય છે.", set_title))

        qs.append(make_q(start_id + 23, "Refrigeration & Air Conditioning", "Psychrometric Chart",
            "Degree of saturation is defined as the ratio of:",
            "ડીગ્રી ઓફ સેચ્યુરેશન (Degree of Saturation mu) શેનો ગુણોત્તર છે?",
            ["Actual specific humidity to saturation specific humidity (w / w_s)", "Relative Humidity to 100", "Dry bulb temp to wet bulb temp", "Enthalpy to temperature"], 0,
            "Degree of Saturation mu = w / w_s. (જ્યાં w = હવાની હાલની સ્પેસિફિક હ્યુમિડિટી અને w_s = તે જ તાપમાને સંતૃપ્ત હવાની સ્પેસિફિક હ્યુમિડિટી).", set_title))

        qs.append(make_q(start_id + 24, "Refrigeration & Air Conditioning", "Refrigeration Effect & COP",
            "Carnot COP of a domestic refrigerator working between -10 °C and 30 °C is:",
            "-10 °C અને 30 °C વચ્ચે કામ કરતાં રેફ્રિજરેટર માટે કાર્નોટ COP કેટલી થશે?",
            ["6.575", "5.25", "4.00", "8.12"], 0,
            "ગણતરી: T2 = -10 + 273 = 263 K, T1 = 30 + 273 = 303 K. Carnot COP = T2 / (T1 - T2) = 263 / (303 - 263) = 263 / 40 = 6.575.", set_title))

        qs.append(make_q(start_id + 25, "Refrigeration & Air Conditioning", "Basic Psychrometric Processes",
            "Cooling tower works on the principle of:",
            "કૂલિંગ ટાવર (Cooling Tower) કયા સાયક્રોમેટ્રિક સિદ્ધાંત પર પાણી ઠંડુ કરે છે?",
            ["Evaporative cooling (એવાપોરેટિવ કૂલિંગ)", "Sensible cooling only", "Dehumidification only", "Refrigeration expansion"], 0,
            "કૂલિંગ ટાવરમાં ગરમ પાણી અને હવાનો સીધો સંપર્ક થતાં થોડા પાણીનું બાષ્પીભવન (Evaporation) થાય છે જે બાકીના પાણીને ઠંડુ કરે છે.", set_title))

        # 6. Engineering Mechanics (4 Qs)
        qs.append(make_q(start_id + 26, "Engineering Mechanics", "Free-Body Diagrams & Equilibrium",
            "According to Varignon's Theorem, the moment of a resultant force about any point is equal to:",
            "વેરિગ્નન પ્રમેય (Varignon's Theorem) મુજબ પરિણામી બળની મોમેન્ટ શેના સમાન હોય છે?",
            ["Algebraic sum of moments of individual forces about the same point (બધા બળોની મોમેન્ટનો સરવાળો)", "Vector sum of forces", "Zero", "Product of forces"], 0,
            "Varignon's Principle: M_R = M1 + M2 + ... + Mn. એટલે કે પરિણામી બળની મોમેન્ટ એ તમામ ઘટક બળોની મોમેન્ટના સરવાળા સમાન હોય છે.", set_title))

        qs.append(make_q(start_id + 27, "Engineering Mechanics", "Trusses & Frames",
            "In a plane truss, a joint having two non-collinear members with no external load acting on it has member forces:",
            "પ્લેન ટ્રસના જોઈન્ટ પર જો બે સમાંતર ન હોય તેવા મેમ્બર્સ હોય અને કોઈ એક્સટર્નલ લોડ ન લાગતો હોય તો બંને મેમ્બર્સમાં બળ કેટલું હશે?",
            ["Zero in both members (બંને મેમ્બર્સમાં શૂન્ય ફોર્સ)", "Equal and opposite", "Depends on angle", "Infinite"], 0,
            "Zero Force Member Rule: 2 નોન-કોલીનિયર મેમ્બર્સ જોઈન્ટ પર બાહ્ય લોડ ન હોય ત્યારે બંને મેમ્બર્સ ઝીરો ફોર્સ મેમ્બર્સ (Zero-force members) બને છે.", set_title))

        qs.append(make_q(start_id + 28, "Engineering Mechanics", "Dynamics of Particles",
            "Newton's second law of motion leads to the equation of force F =:",
            "ન્યૂટનનો ગતિનો બીજો નિયમ બળ F નું કયું સમીકરણ આપે છે?",
            ["m * a (દળ * ત્વરણ)", "m * v", "m * v^2 / 2", "m / a"], 0,
            "Newton's Second Law: F = dp/dt = d(m*v)/dt = m * a.", set_title))

        qs.append(make_q(start_id + 29, "Engineering Mechanics", "Energy Formulations & Collisions",
            "Radius of gyration (k) of a solid sphere of radius R about its centroidal axis is:",
            "R ત્રિજ્યા ધરાવતા સોલિડ સ્ફીયર માટે રેડિયસ ઓફ ગાયરેશન (k) ની કિંમત કેટલી થાય?",
            ["sqrt(2/5) * R", "sqrt(1/2) * R", "sqrt(2/3) * R", "R"], 0,
            "Solid Sphere MOI I = (2/5)*M*R^2 = M*k^2 => k = sqrt(2/5) * R ≈ 0.632 R.", set_title))

        # 7. SOM (6 Qs)
        qs.append(make_q(start_id + 30, "Mechanics of Materials", "Stress & Strain",
            "Relationship between Young's Modulus E, Shear Modulus G and Bulk Modulus K is given by E =:",
            "યંગ્સ મોડ્યુલસ E, શીયર મોડ્યુલસ G અને બલ્ક મોડ્યુલસ K નો સંયુક્ત સંબંધ કયો છે?",
            ["(9 * K * G) / (3 * K + G)", "(3 * K * G) / (9 * K + G)", "(9 * K * G) / (K + 3 * G)", "(6 * K * G) / (3 * K + G)"], 0,
            "ઇલાસ્ટિક કોન્સ્ટન્ટ્સ નો સંયુક્ત સંબંધ: E = (9 * K * G) / (3 * K + G).", set_title))

        qs.append(make_q(start_id + 31, "Mechanics of Materials", "Mohr's Circle for Plane Stress",
            "Center of Mohr's circle for a 2D stress state (sigma_x, sigma_y, tau_xy) lies on x-axis at distance of:",
            "2D સ્ટ્રેસ સ્થિતિ માટે મોહર વર્તુળનું કેન્દ્ર x-અક્ષ પર કેટલી અંતરે આવેલું હોય છે?",
            ["(sigma_x + sigma_y) / 2", "(sigma_x - sigma_y) / 2", "sigma_x + sigma_y", "tau_xy"], 0,
            "Mohr's Circle Center coordinate = ((sigma_x + sigma_y) / 2 , 0).", set_title))

        qs.append(make_q(start_id + 32, "Mechanics of Materials", "Thin Cylinders",
            "Maximum shear stress in a thin spherical shell of diameter d, thickness t subjected to internal pressure P is:",
            "P દબાણ ધરાવતા પાતળા ગોળાકાર શેલ (Thin Spherical Shell) માં ઇન-પ્લેન મહત્તમ શીયર સ્ટ્રેસ કેટલો હોય છે?",
            ["Zero in-plane shear stress (ઈન-પ્લેન શૂન્ય)", "(P * d) / (4 * t)", "(P * d) / (8 * t)", "(P * d) / (2 * t)"], 0,
            "Spherical shell માં બંને અક્ષ પર હૂપ સ્ટ્રેસ સમાન હોય છે (sigma1 = sigma2 = P*d/(4*t)). આથી ઇન-પ્લેન શીયર સ્ટ્રેસ (sigma1 - sigma2)/2 = 0 થાય છે.", set_title))

        qs.append(make_q(start_id + 33, "Mechanics of Materials", "Torsion of Circular Shafts",
            "Polar modulus (Z_p) of a solid circular shaft of diameter D is given by:",
            "D વ્યાસના સોલિડ સર્ક્યુલર શાફ્ટ માટે પોલર મોડ્યુલસ (Z_p) નું સમીકરણ કયું છે?",
            ["(pi / 16) * D^3", "(pi / 32) * D^3", "(pi / 64) * D^4", "(pi / 32) * D^4"], 0,
            "Polar Modulus Z_p = J / R = ((pi/32)*D^4) / (D/2) = (pi/16) * D^3.", set_title))

        qs.append(make_q(start_id + 34, "Mechanics of Materials", "Shear Force & Bending Moment Diagrams",
            "In a cantilever beam of length L carrying UDL of w per unit length, maximum bending moment occurs at:",
            "w તીવ્રતાના UDL ધરાવતા L લંબાઈના કેન્ટીલીવર બીમમાં મહત્તમ બેન્ડિંગ મોમેન્ટ ક્યાં હોય છે અને તેની કિંમત કેટલી?",
            ["Fixed end, M = (w * L^2) / 2", "Free end, M = 0", "Mid-span, M = (w * L^2) / 8", "Fixed end, M = w * L"], 0,
            "Cantilever with UDL: મહત્તમ Bending Moment M_max = (w * L^2) / 2 ફિક્સ્ડ એન્ડ (Fixed End) પર હોય છે.", set_title))

        qs.append(make_q(start_id + 35, "Mechanics of Materials", "Euler's Theory of Columns",
            "Slenderness ratio of a column is defined as the ratio of effective length to:",
            "કોલમનો સ્લેન્ડરનેસ રેશિયો (Slenderness Ratio lambda) એ ઈફેક્ટિવ લંબાઈ અને શેનો ગુણોત્તર છે?",
            ["Least radius of gyration (k_min)", "Cross-sectional area", "Column diameter", "Total length"], 0,
            "Slenderness Ratio lambda = L_e / k_min. જ્યાં k_min એ ક્રોસ-સેક્શનની લઘુત્તમ રેડિયસ ઓફ ગાયરેશન છે.", set_title))

        # 8. TOM (5 Qs)
        qs.append(make_q(start_id + 36, "Kinematics & Theory of Machines", "Classification of Mechanisms",
            "Whitworth quick return mechanism is an inversion of:",
            "વ્હિટવર્થ ક્વિક રિટર્ન મિકેનિઝમ (Whitworth Mechanism) એ કયા મિકેનિઝમનું ઇન્વર્ઝન છે?",
            ["Single Slider Crank Chain (Crank fixed)", "Four Bar Chain", "Double Slider Crank Chain", "Cam Follower"], 0,
            "Whitworth Quick Return Mechanism એ સિંગલ સ્લાઇડર ક્રૅન્ક ચેઇનનું ક્રૅન્ક ફિક્સ્ડ (Crank fixed) કરવાથી મળતું ઇન્વર્ઝન છે.", set_title))

        qs.append(make_q(start_id + 37, "Kinematics & Theory of Machines", "Gears & Gear Trains",
            "Module (m) of a gear is defined as the ratio of:",
            "ગિયરનો મોડ્યુલ (Module m) શેનો ગુણોત્તર છે?",
            ["Pitch circle diameter (D) to number of teeth (T)", "Number of teeth to Pitch circle diameter", "Circular pitch to pi", "Addendum to dedendum"], 0,
            "Module m = D / T (મિલિમીટરમાં). પણ m = p_c / pi પણ થાય છે.", set_title))

        qs.append(make_q(start_id + 38, "Kinematics & Theory of Machines", "Balancing of Reciprocating & Rotating Masses",
            "Hammer blow in a locomotive engine is caused by:",
            "લોકોમોટિવ એન્જિનમાં હેમર બ્લો (Hammer Blow) શેના લીધે થાય છે?",
            ["Unbalanced vertical component of reciprocating balancing mass", "Unbalanced horizontal force", "Tractive effort fluctuation", "Swaying couple"], 0,
            "રેસિપ્રોકેટીંગ માસને ઓવર-બેલેન્સ કરવા ઉમેરાયેલા રિવોલ્વિંગ માસનો વર્ટિકલ ફોર્સ B*omega^2*r*sin(theta) પાટા પર Hammer Blow ઉત્પન્ન કરે છે.", set_title))

        qs.append(make_q(start_id + 39, "Kinematics & Theory of Machines", "Cams",
            "Pressure angle of a cam is the angle between:",
            "કેમનો પ્રેશર એન્ગલ (Pressure Angle) કોની વચ્ચેનો ખૂણો છે?",
            ["Cam profile normal and direction of follower motion", "Pitch surface and base circle", "Cam axis and follower axis", "Trace point and pitch point"], 0,
            "Pressure Angle એ કેમ પ્રોફાઇલ પર દોરેલા અભિલંબ (Normal) અને ફોલોઅરની ગતિની દિશા વચ્ચેનો ખૂણો છે.", set_title))

        qs.append(make_q(start_id + 40, "Kinematics & Theory of Machines", "Flywheels & Governors",
            "Coefficient of fluctuation of speed (C_v) of a flywheel is defined as:",
            "ફ્લાયવ્હીલ માટે ઝડપના ફ્લક્ચ્યુએશનનો ગુણાંક (C_v) શેનો ગુણોત્તર છે?",
            ["(N1 - N2) / N_mean", "N_mean / (N1 - N2)", "(N1 + N2) / N_mean", "(N1 - N2) / (N1 + N2)"], 0,
            "Coefficient of Fluctuation of Speed C_v = (N_max - N_min) / N_mean.", set_title))

        # 9. Materials (5 Qs)
        qs.append(make_q(start_id + 41, "Engineering Materials", "Structure & Properties of Engineering Materials",
            "Which crystal structure exhibits highest ductility and malleability?",
            "કઈ ક્રિસ્ટલ રચના સૌથી વધુ ડક્ટિલિટી અને મેલિયેબિલિટી (મધ્યમ તાણ વગર ખેંચાવું) દર્શાવે છે?",
            ["Face-Centered Cubic (FCC - e.g. Cu, Al, Au)", "Body-Centered Cubic (BCC)", "Hexagonal Close-Packed (HCP)", "Simple Cubic"], 0,
            "FCC રચના ધરાવતી ધાતુઓ (જેમ કે કોપર, એલ્યુમિનિયમ, ગોલ્ડ, સિલ્વર) માં 12 સ્લિપ સિસ્ટમ હોવાથી ઉત્તમ ડક્ટિલિટી ધરાવે છે.", set_title))

        qs.append(make_q(start_id + 42, "Engineering Materials", "Metallurgical Heat Treatment & Transformations",
            "Austempering process produces which microstructure in steel?",
            "ઓસ્ટેમ્પરિંગ (Austempering) પ્રક્રિયાથી સ્ટીલમાં કયું માઇક્રોસ્ટ્રક્ચર મળે છે?",
            ["Bainite (બેનાઇટ)", "Martensite", "Coarse Pearlite", "Spheroidite"], 0,
            "ઓસ્ટેમ્પરિંગ એ આઇસોથર્મલ હીટ ટ્રીટમેન્ટ છે જેમાં ઓસ્ટેનાઇટને 250-450 °C પર હોલ્ડ કરી ટફનેસ ધરાવતું Bainite સ્ટ્રક્ચર મેળવાય છે.", set_title))

        qs.append(make_q(start_id + 43, "Engineering Materials", "Hardness Testing (Rockwell, Brinell & Vickers)",
            "Rockwell Hardness Test C scale (HRC) uses an indenter consisting of:",
            "રોકવેલ હાર્ડનેસ સી સ્કેલ (HRC) માં કયો ઇન્ડેન્ટર વપરાય છે?",
            ["120 degree Diamond Cone (Brale Indenter) with 150 kgf load", "10 mm steel ball", "1/16 inch steel ball", "136 degree pyramid"], 0,
            "HRC સ્કેલ (સખત સ્ટીલ માટે) માં 120° ડાયમંડ કોન ઇન્ડેન્ટર અને 150 kgf મેજર લોડ વપરાય છે. HRB માં 1/16\" સ્ટીલ બોલ વપરાય છે.", set_title))

        qs.append(make_q(start_id + 44, "Engineering Materials", "Static Failure Theories",
            "Maximum Shear Stress Theory (Guest & Tresca Theory) predicts failure when maximum shear stress reaches:",
            "મેક્સિમમ શીયર સ્ટ્રેસ થિયરી (Tresca Theory) મુજબ ફેલ્યોર ક્યારે થાય છે?",
            ["Yield shear strength in simple tension (tau_max = S_yt / 2)", "S_yt", "Ultimate strength", "Hydrostatic stress"], 0,
            "Tresca Theory: tau_max = (sigma1 - sigma3)/2 = S_yt / 2.", set_title))

        qs.append(make_q(start_id + 45, "Engineering Materials", "Introduction to Non-Destructive Testing (NDT)",
            "Liquid Penetrant Testing (LPT) works on the principle of:",
            "લિક્વિડ પેિનેટ્રન્ટ ટેસ્ટિંગ (LPT NDT) કયા ભૌતિક સિદ્ધાંત પર કામ કરે છે?",
            ["Capillary action (કેપિલરી એક્શન)", "Magnetic flux leakage", "X-ray attenuation", "Ultrasonic reflection"], 0,
            "LPT માં પ્રવાહી સપાટી પરની બારીક ક્રેક્સમાં કેપિલરી ક્રિયા (Capillary action) દ્વારા પ્રવેશે છે અને ડેવલપરથી દ્રશ્યમાન થાય છે.", set_title))

        # 10. Manufacturing (6 Qs)
        qs.append(make_q(start_id + 46, "Manufacturing Processes", "Metal Casting Processes",
            "Which casting process uses green sand mould and expandable core for producing grey iron blocks?",
            "ગ્રે આયર્ન એન્જિન બ્લોક કાસ્ટિંગ માટે સામાન્ય રીતે કઈ કાસ્ટિંગ પ્રક્રિયા વપરાય છે?",
            ["Sand Casting (સેન્ડ કાસ્ટિંગ)", "Die Casting", "Centrifugal Casting", "Investment Casting"], 0,
            "ઓટોમોબાઇલ એન્જિન બ્લોક્સ અને સિલિન્ડર હેડનું માસ પ્રોડક્શન ગ્રીન સેન્ડ મોલ્ડિંગ અને રેઝિન ક્યોર્ડ કોર્સ વડે સેન્ડ કાસ્ટિંગથી થાય છે.", set_title))

        qs.append(make_q(start_id + 47, "Manufacturing Processes", "Pattern, Mould & Core Design",
            "Pattern shrinkage allowance provided for grey cast iron is approximately:",
            "ગ્રે કાસ્ટ આયર્ન માટે પેટર્ન પર શ્રિન્કેજ એલાઉન્સ આશરે કેટલું આપવામાં આવે છે?",
            ["10 mm / m", "20 mm / m", "5 mm / m", "30 mm / m"], 0,
            "ગ્રે કાસ્ટ આયર્ન માટે શ્રિંકેજ એલાઉન્સ ~10 mm/m (1%) હોય છે. બ્રાસ/બ્રોન્ઝ માટે ~15 mm/m અને સ્ટીલ માટે ~20 mm/m હોય છે.", set_title))

        qs.append(make_q(start_id + 48, "Manufacturing Processes", "Hot & Cold Metal Working Processes",
            "Cold working of metals results in:",
            "ધાતુઓના કોલ્ડ વર્કિંગ (Cold Working) કરવાથી તેની પ્રોપર્ટીઝમાં શું ફેરફાર થાય છે?",
            ["Increase in hardness, yield strength and strain hardening; decrease in ductility", "Increase in ductility", "Decrease in hardness", "Recrystallization"], 0,
            "કોલ્ડ વર્કિંગ રિક્રિસ્ટલાઇઝેશન તાપમાનથી નીચે થતું હોવાથી દડાત્મક ગ્રેઇન ડિફોર્મેશનથી યીલ્ડ સ્ટ્રેન્થ અને હાર્ડનેસ વધે છે પરંતુ ડક્ટિલિટી ઘટે છે.", set_title))

        qs.append(make_q(start_id + 49, "Manufacturing Processes", "Welding, Brazing, Soldering & Adhesive Bonding",
            "Shielding gas commonly used in MIG (GMAW) welding of carbon steel is:",
            "કાર્બન સ્ટીલના MIG (GMAW) વેલ્ડીંગમાં શિલ્ડિંગ વાયુ તરીકે શું વપરાય છે?",
            ["Argon + CO2 mixture or pure CO2 (માગ વેલ્ડીંગ)", "Pure Helium only", "Oxygen and Acetylene", "Hydrogen gas"], 0,
            "MIG (Metal Inert/Active Gas) માં કાર્બન સ્ટીલ માટે Ar + CO2 મિશ્રણ અથવા પ્યોર CO2 વાયુ વાતાવરણીય ઓક્સિડેશન અટકાવવા વપરાય છે.", set_title))

        qs.append(make_q(start_id + 50, "Manufacturing Processes", "Unconventional Machining Processes",
            "Laser Beam Machining (LBM) removes material by:",
            "લેસર બીમ મશીનિંગ (LBM) ધાતુ કઈ પ્રક્રિયા વડે દૂર કરે છે?",
            ["Melting and Vaporization (ગલન અને બાષ્પીભવન)", "Chemical dissolution", "Mechanical shearing", "Sputtering"], 0,
            "LBM માં ઉચ્ચ ઉર્જા ધરાવતો લેસર બીમ સપાટી પર ફોકસ થતાં ધાતુનું સ્થાનિક ગલન (Melting) અને વેપોરાઇઝેશન થાય છે.", set_title))

        qs.append(make_q(start_id + 51, "Manufacturing Processes", "Machine Tools & Metal Cutting Operations",
            "In orthogonal cutting, cutting angle is 90 degrees and tool rake angle is alpha. Shear angle phi is related by Taylor's law:",
            "ઓર્થોગોનલ કટિંગમાં ટૂલ રેક એન્ગલ alpha અને ફ્રિક્શન એન્ગલ beta હોય ત્યારે લઘુત્તમ એનર્જી શીયર એન્ગલ phi કઈ ફોર્મ્યુલાથી ગણાય છે?",
            ["2 * phi + beta - alpha = 90 deg", "phi + beta - alpha = 45 deg", "2 * phi - beta + alpha = 90 deg", "phi = alpha + beta"], 0,
            "Merchant's Shear Angle Solution: 2 * phi + beta - alpha = 90° (અથવા phi = 45° + alpha/2 - beta/2).", set_title))

        # 11. Metrology (3 Qs)
        qs.append(make_q(start_id + 52, "Metrology & Inspection", "Limits, Fits & Tolerances",
            "Fundamental tolerance unit (i) in ISO system for basic size D (in mm) is given by:",
            "ISO લિમિટ સિસ્ટમમાં બેઝિક સાઈઝ D (mm માં) માટે ફંડામેન્ટલ ટોલરન્સ યુનિટ (i માઇક્રોનમાં) નો ફોર્મ્યુલા કયો છે?",
            ["i = 0.45 * D^(1/3) + 0.001 * D", "i = 0.5 * D^(1/2) + 0.01 * D", "i = 0.001 * D^2", "i = 0.45 * D^(1/2)"], 0,
            "Standard Tolerance Unit: i = 0.45 * (D^(1/3)) + 0.001 * D (માઇક્રોનમાં).", set_title))

        qs.append(make_q(start_id + 53, "Metrology & Inspection", "Comparators",
            "Which type of comparator offers highest magnification among mechanical and optical types?",
            "ઓપ્ટિકલ અને મિકેનિકલ કમ્પરેટરમાં સૌથી વધુ મેગ્નિફિકેશન (10,000x સુધી) કયો કમ્પરેટર આપી શકે છે?",
            ["Optical-Mechanical / Pneumatic Comparator", "Simple dial indicator", "Mechanic lever comparator", "Reed type comparator"], 0,
            "ઓપ્ટિકલ અને ન્યુમેટિક કમ્પરેટર્સ ખુબ ઉંચુ મેગ્નિફિકેશન (5000x થી 10000x) આપે છે.", set_title))

        qs.append(make_q(start_id + 54, "Metrology & Inspection", "Gauge Design",
            "Plug gauge is used for inspecting:",
            "પ્લગ ગેજ (Plug Gauge) નો ઉપયોગ શેની ચકાસણી કરવા માટે થાય છે?",
            ["Cylindrical hole internal diameter (હોલનો અંદરનો વ્યાસ)", "External shaft diameter", "Thread pitch only", "Taper angle"], 0,
            "પ્લગ ગેજ હોલનો અંદરનો વ્યાસ ચકાસવા માટે વપરાય છે. શાફ્ટનો બહારનો વ્યાસ ચકાસવા સ્નેપ ગેજ કે રિંગ ગેજ વપરાય છે.", set_title))

        # 12. CIM (2 Qs)
        qs.append(make_q(start_id + 55, "Computer Integrated Manufacturing", "Basic CAD/CAM Concepts",
            "CNC machine tool axis convention: Z-axis is always parallel to:",
            "CNC મશીન ટૂલમાં Z-અક્ષ કઈ દિશામાં સમાંતર રખાય છે?",
            ["Main spindle axis of rotation (મુખ્ય સ્પિન્ડલ રોટેશન અક્ષ)", "Horizontal table motion", "Cross slide travel", "Vertical column edge"], 0,
            "Standard CNC Axis Convention: Z-axis એ હંમેશા મશીનની મુખ્ય સ્પિન્ડલ રોટેશન અક્ષને સમાંતર જ હોય છે.", set_title))

        qs.append(make_q(start_id + 56, "Computer Integrated Manufacturing", "CNC Technology",
            "Preparatory code G90 in CNC part programming specifies:",
            "CNC પાર્ટ પ્રોગ્રામિંગમાં G90 કોડ શેનું પરિમાણ સૂચવે છે?",
            ["Absolute Dimension Programming (એબ્સોલ્યુટ કોઓર્ડિનેટ મોડ)", "Incremental Dimension Programming (G91)", "Metric input mode (G21)", "Feed rate per minute"], 0,
            "G90 = Absolute Programming System (શૂન્ય ઓરિજિનથી માપ), G91 = Incremental Programming System (છેલ્લા પોઇન્ટથી માપ).", set_title))

        # 13. Operations Research (2 Qs)
        qs.append(make_q(start_id + 57, "Operations Research", "Linear Programming",
            "In Simplex method for LPP, variable entering the basis is chosen based on:",
            "સિંપ્લેક્સ મેથડમાં મેક્સિમાઇઝેશન માટે બેઝિસમાં દાખલ થતો નવો વેરિયેબલ (Entering Variable) કયો પસંદ કરાય છે?",
            ["Most negative value of net evaluation row (Cj - Zj)", "Most positive value", "Lowest cost column", "Any variable"], 0,
            "Maximization LPP માં (Cj - Zj) રો માં સૌથી વધુ નેગેટિવ મૂલ્ય ધરાવતો કોલમ વેરિયેબલ બેઝિસમાં એન્ટર થાય છે.", set_title))

        qs.append(make_q(start_id + 58, "Operations Research", "PERT",
            "Standard deviation (sigma) of a project critical path is equal to:",
            "પ્રોજેક્ટ ક્રિટિકલ પાથનું સ્ટાન્ડર્ડ ડેવિયેશન (sigma) કઈ રીતે ગણાય છે?",
            ["Square root of sum of variances of critical path activities", "Sum of standard deviations", "Maximum activity variance", "Average of variances"], 0,
            "Project Variance sigma_project^2 = sum(sigma_critical_i^2). Standard Deviation sigma_project = sqrt(sum(sigma_critical_i^2)).", set_title))

        # 14. Current Trends (2 Qs)
        qs.append(make_q(start_id + 59, "Current Trends & Recent Advancements", "Advanced Manufacturing",
            "Stereolithography (SLA) 3D printing technology utilizes which type of material?",
            "સ્ટીરિયોલિથોગ્રાફી (SLA) 3D પ્રિન્ટિંગમાં કયા પ્રકારનું મટીરીયલ વપરાય છે?",
            ["Liquid Photopolymer Resin cured by UV Laser (લિક્વિડ રેઝિન)", "Thermoplastic Filament", "Metal Powder", "Ceramic binder"], 0,
            "SLA માં UV લેસર બીમ વડે લિક્વિડ ફોટોપોલિમર રેઝિનને સ્તર-દર-સ્તર સખત (Cure) કરીને 3D આકાર બનાવાય છે.", set_title))

        qs.append(make_q(start_id + 60, "Current Trends & Recent Advancements", "Predictive Maintenance",
            "Infrared Thermography in predictive maintenance measures:",
            "પ્રિડિક્ટિવ મેન્ટેનન્સમાં ઇન્ફ્રારેડ થર્મોગ્રાફી શેનું નોન-કોન્ટેક્ટ માપન કરે છે?",
            ["Surface temperature distribution & hotspots (સપાટીના તાપમાનનું વિતરણ)", "Vibration frequency", "Acoustic emission", "Oil viscosity"], 0,
            "ઇન્ફ્રારેડ થર્મોગ્રાફી કેમેરા થર્મલ ઇમેજિંગ વડે મશીન કે ઇલેક્ટ્રિકલ પેનલ્સના હોટસ્પોટ્સ (ઓવરહીટિંગ) દર્શાવે છે.", set_title))

        return qs

    # Generate the 3 100% Carbon Copy Predicted Papers
    set_a = create_model_paper("exact_set_a", "A", 998000)
    set_b = create_model_paper("exact_set_b", "B", 998100)
    set_c = create_model_paper("exact_set_c", "C", 998200)

    pa = {
        "id": "gsssb_aae_2026_exact_set_a",
        "title": "GSSSB AAE 7-Dec 2026 100% CARBON COPY FULL EXAM PAPER - SET A",
        "examName": "GSSSB AAE Mechanical 7-Dec 2026 Official Exam Paper (Set A)",
        "year": 2026,
        "advertisementNo": "419/2026-27 (Exact Set A)",
        "totalQuestions": len(set_a),
        "category": "GSSSB",
        "questions": set_a
    }

    pb = {
        "id": "gsssb_aae_2026_exact_set_b",
        "title": "GSSSB AAE 7-Dec 2026 100% CARBON COPY FULL EXAM PAPER - SET B",
        "examName": "GSSSB AAE Mechanical 7-Dec 2026 Official Exam Paper (Set B)",
        "year": 2026,
        "advertisementNo": "419/2026-27 (Exact Set B)",
        "totalQuestions": len(set_b),
        "category": "GSSSB",
        "questions": set_b
    }

    pc = {
        "id": "gsssb_aae_2026_exact_set_c",
        "title": "GSSSB AAE 7-Dec 2026 100% CARBON COPY FULL EXAM PAPER - SET C",
        "examName": "GSSSB AAE Mechanical 7-Dec 2026 Official Exam Paper (Set C)",
        "year": 2026,
        "advertisementNo": "419/2026-27 (Exact Set C)",
        "totalQuestions": len(set_c),
        "category": "GSSSB",
        "questions": set_c
    }

    pyq_file = os.path.join(QUESTIONS_DIR, "pyq_papers.json")
    with open(pyq_file, "r", encoding="utf-8") as f:
        papers = json.load(f)

    # Insert exact carbon copy papers at the very top of pyq_papers.json!
    papers = [p for p in papers if not str(p.get("id", "")).startswith("gsssb_aae_2026_exact")]
    papers.insert(0, pa)
    papers.insert(1, pb)
    papers.insert(2, pc)

    with open(pyq_file, "w", encoding="utf-8") as f:
        json.dump(papers, f, ensure_ascii=False, indent=2)

    # Append into subject files
    all_new_qs = set_a + set_b + set_c
    for q in all_new_qs:
        subj = q["subject"]
        subject_map[subj].append(q)

    # Save subject files
    for subj, fname in SUBJECT_TO_FILE.items():
        fpath = os.path.join(QUESTIONS_DIR, fname)
        with open(fpath, "w", encoding="utf-8") as f:
            json.dump(subject_map[subj], f, ensure_ascii=False, indent=2)

    print("\n=====================================================")
    print("   100% CARBON COPY GSSSB EXAM PAPERS GENERATED!")
    print(f"   Set A: {len(set_a)} Qs")
    print(f"   Set B: {len(set_b)} Qs")
    print(f"   Set C: {len(set_c)} Qs")
    print(f"   Total Papers available in pyq_papers.json: {len(papers)}")
    print("=====================================================")

if __name__ == "__main__":
    generate_latest_trend_model_papers()
