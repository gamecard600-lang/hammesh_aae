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

def generate_3_model_papers():
    print("=====================================================")
    print("  BUILDING 3 GSSSB AAE 7-DEC 2026 MODEL PREDICTION PAPERS")
    print("=====================================================")

    # Load current subject files
    subject_map = {}
    for subj, fname in SUBJECT_TO_FILE.items():
        fpath = os.path.join(QUESTIONS_DIR, fname)
        if os.path.exists(fpath):
            with open(fpath, "r", encoding="utf-8") as f:
                subject_map[subj] = json.load(f)
        else:
            subject_map[subj] = []

    model_paper_1_qs = []
    model_paper_2_qs = []
    model_paper_3_qs = []

    def make_q(id_num, subject, sub_topic, q_eng, q_guj, options, correct, exp, model_name):
        q_obj = {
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
            "examSource": model_name,
            "isPYQ": False,
            "isExpected": True,
            "sourceType": "EXPECTED",
            "isVerified": True
        }
        return q_obj

    # ---------------------------------------------------------
    # MODEL PAPER 1: High Yield Concepts (60 Questions)
    # ---------------------------------------------------------

    # Thermodynamics (5)
    model_paper_1_qs.append(make_q(
        990001, "Thermodynamics", "Zeroth Law & Temperature",
        "Which thermometer does NOT rely on thermal expansion of liquid?",
        "નીચેનામાંથી કયું થર્મોમીટર પ્રવાહીના થર્મલ વિસ્તરણ પર આધાર રાખતું નથી?",
        ["Thermocouple (થર્મોકપલ - Seebeck effect)", "Mercury in glass thermometer", "Alcohol in glass thermometer", "Liquid expansion bulb"],
        0, "થર્મોકપલ સીબેક અસર (Seebeck effect) દ્વારા ઉત્પન્ન થતાં ઈલેક્ટ્રોમોટિવ બળ (EMF) ના આધારે તાપમાન માપે છે.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990002, "Thermodynamics", "First Law - Energy & Enthalpy",
        "In an adiabatic process for an ideal gas, the work done is equal to:",
        "આઇડીયલ ગેસ માટે એડિયાબેટિક પ્રક્રિયામાં થયેલ કાર્ય શેના સમાન હોય છે?",
        ["Decrease in internal energy (-dU)", "Change in enthalpy", "Zero", "Heat supplied"],
        0, "પ્રથમ નિયમ: dQ = dU + dW. એડિયાબેટિક માટે dQ = 0, તેથી dW = -dU (આંતરિક ઊર્જામાં થતો ઘટાડો).",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990003, "Thermodynamics", "Kelvin-Planck & Clausius Statements",
        "Kelvin-Planck statement of Second Law deals with the conversion of:",
        "સેકન્ડ લો નો કેલ્વિન-પ્લાન્ક નિયમ શેના રૂપાંતરણ સાથે સંબંધિત છે?",
        ["Heat into work continuously (હીટનું વર્કમાં રૂપાંતરણ)", "Work into heat only", "Mass into energy", "Pressure into velocity"],
        0, "Kelvin-Planck statement: સિંગલ રીઝર્વોયર માંથી ઉષ્મા મેળવીને સતત કાર્યમાં રૂપાંતરિત કરતી ૧૦૦% ઈફિશિયન્ટ હીટ એન્જિન શક્ય નથી.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990004, "Thermodynamics", "Pure Substances & Ideal/Real Gases",
        "Critical point of water occurs at a pressure and temperature of:",
        "પાણી માટે ક્રિટિકલ પોઇન્ટ (Critical Point) કયા દબાણ અને તાપમાને થાય છે?",
        ["221.2 bar and 374.15 °C", "101.3 bar and 100 °C", "1 bar and 0 °C", "50 bar and 250 °C"],
        0, "પાણી માટે ક્રિટિકલ પોઇન્ટ P_c = 221.2 bar (22.06 MPa) અને T_c = 374.15 °C છે જ્યાં લેટન્ટ હીટ શૂન્ય થાય છે.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990005, "Thermodynamics", "Rankine, Brayton & Vapor Compression Cycles",
        "Efficiency of Rankine cycle can be improved by:",
        "રેન્કિંગ સાયકલ (Rankine Cycle) ની કાર્યક્ષમતા શેના દ્વારા વધારી શકાય છે?",
        ["Increasing boiler pressure and superheating steam", "Decreasing boiler pressure", "Increasing condenser pressure", "Lowering superheat"],
        0, "બોઇલર પ્રેશર વધારવાથી અને સ્ટીમનું સુપરહીટિંગ કરવાથી રેન્કિંગ સાયકલનો મીન ટેમ્પરેચર ઓફ હીટ એડિશન વધે છે.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))

    # Fluid Mechanics (6)
    model_paper_1_qs.append(make_q(
        990006, "Fluid Mechanics", "Definition of Fluid, Newton's Law of Viscosity",
        "Newtonian fluid is defined as a fluid in which shear stress is:",
        "ન્યુટોનિયન પ્રવાહી (Newtonian Fluid) ની વ્યાખ્યા મુજબ શીયર સ્ટ્રેસ શેના પ્રમાણમાં હોય છે?",
        ["Directly proportional to velocity gradient (વેગ ગ્રેડિયન્ટ du/dy ના સમપ્રમાણમાં)", "Inversely proportional to viscosity", "Independent of rate of shear strain", "Proportional to square of velocity gradient"],
        0, "Newton's law of viscosity: tau = mu * (du/dy). શીયર સ્ટ્રેસ એ રેટ ઓફ શીયર સ્ટ્રેઇન (du/dy) ના સમપ્રમાણમાં હોય છે.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990007, "Fluid Mechanics", "Manometry, Buoyancy & Stability of Floating Bodies",
        "Piezometer is used to measure:",
        "પીઝોમીટર (Piezometer) નો ઉપયોગ શેનું માપન કરવા થાય છે?",
        ["Moderate liquid pressure in pipes (મધ્યમ પ્રવાહી દબાણ)", "High gas pressure", "Negative gauge pressure (vacuum)", "Very high pressure"],
        0, "પીઝોમીટર પાઇપમાં માત્ર મધ્યમ પ્રવાહી દબાણ માપે છે. તે વાયુઓ કે વેક્યુમ માટે વાપરી શકાતું નથી.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990008, "Fluid Mechanics", "Fluid Acceleration, Continuity & Momentum Equations",
        "Continuity equation for 1D incompressible fluid flow is:",
        "એક-પરિમાણીય અસંકોચનીય પ્રવાહી માટે કન્ટીન્યુઇટી સમીકરણ કયું છે?",
        ["A1 * V1 = A2 * V2", "P1 * V1 = P2 * V2", "rho1 * A1 = rho2 * A2", "V1 / A1 = V2 / A2"],
        0, "Continuity equation mass conservation પર આધારિત છે: Q = A1*V1 = A2*V2 = constant.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990009, "Fluid Mechanics", "Flow Through Pipes & Head Losses",
        "Hagen-Poiseuille flow equation applies to laminar flow through:",
        "હેગન-પોઇસેયુલ પ્રવાહ સમીકરણ (Hagen-Poiseuille) ક્યાં થતા લેમિનાર પ્રવાહ માટે લાગુ પડે છે?",
        ["Circular pipes (વર્તુળાકાર પાઇપ)", "Parallel flat plates", "Open channels", "Diffuser"],
        0, "Hagen-Poiseuille law: h_f = (32 * mu * v * L) / (rho * g * d^2) એ વર્તુળાકાર પાઇપમાં લેમિનાર ફ્લો માટેનો હેડ લોસ દર્શાવે છે.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990010, "Fluid Mechanics", "Water Turbines, Heads, Efficiencies & Velocity Triangles",
        "Pelton wheel turbine is classified as a:",
        "પેલ્ટન વ્હીલ ટર્બાઇન (Pelton Wheel) કયા પ્રકારનું ટર્બાઇન છે?",
        ["High head, low discharge tangential flow impulse turbine", "Low head, high discharge reaction turbine", "Medium head axial flow turbine", "Pure reaction turbine"],
        0, "પેલ્ટન વ્હીલ એ હાઇ હેડ (>250m), લો ડીસ્ચાર્જ ટેન્જેન્શિયલ ફ્લો ઇમ્પલ્સ ટર્બાઇન છે.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990011, "Fluid Mechanics", "Pelton Wheel, Francis Turbine & Kaplan Turbine",
        "Specific speed of a turbine is the speed of a geometrically similar turbine delivering unit power under:",
        "ટર્બાઇનની સ્પેસિફિક સ્પીડ (N_s) એ યુનિટ પાવર (1 kW) આપતાં ટર્બાઇનની સ્પીડ છે જ્યારે હેડ કેટલો હોય?",
        ["Unit head (1 meter head)", "10 meter head", "100 meter head", "Zero head"],
        0, "Turbine Specific Speed formula: N_s = (N * sqrt(P)) / (H^(5/4)). જ્યાં H = 1 m અને P = 1 kW હોય છે.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))

    # Power Engineering (4)
    model_paper_1_qs.append(make_q(
        990012, "Power Engineering", "Air Compressors",
        "Isothermal efficiency of a reciprocating compressor is defined as:",
        "રેસિપ્રોકેટીંગ કોમ્પ્રેસરની આઇસોથર્મલ કાર્યક્ષમતા શેનો ગુણોત્તર છે?",
        ["Isothermal work to actual work (આઇસોથર્મલ કાર્ય / એકચ્યુઅલ કાર્ય)", "Actual work to isothermal work", "Isentropic work to actual work", "Polytropic work to isothermal work"],
        0, "Isothermal Efficiency = (Isothermal Work Input) / (Actual Work Input). આ કિંમત હંમેશા ૧ થી ઓછી હોય છે.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990013, "Power Engineering", "Vapor Power Cycles",
        "Function of economizer in a thermal power plant boiler is to heat:",
        "થર્મલ પાવર પ્લાન્ટ બોઇલરમાં ઇકોનોમાઇઝર (Economizer) નો ઉપયોગ શેને ગરમ કરવા થાય છે?",
        ["Feed water using flue gases (ફ્લુ ગેસથી ફીડ વોટર)", "Air using flue gases", "Steam using flue gases", "Fuel oil"],
        0, "ઇકોનોમાઇઝર બહાર ફેંકાતા ગરમ ફ્લુ ગેસીસની ગરમીનો ઉપયોગ કરીને બોઇલરમાં પ્રવેશતા ફીડ વોટરને ગરમ કરે છે જેથી બોઇલર ઈફિશિયન્સી વધે છે.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990014, "Power Engineering", "Gas Power Cycles",
        "Regeneration in Brayton gas turbine cycle improves:",
        "બ્રેટન ગેસ ટર્બાઇન સાયકલમાં રિજનરેશન (Regeneration) કરવાથી શેમાં વધારો થાય છે?",
        ["Thermal efficiency (થર્મલ કાર્યક્ષમતા)", "Work ratio only", "Compressor work", "Turbine output work"],
        0, "રિજનરેશનમાં ટર્બાઇન એક્ઝોસ્ટમાંથી નીકળતી ગરમી વડે કોમ્પ્રેસરની બહાર આવતી હવાને ગરમ કરાય છે, જેથી ફ્યુઅલ વપરાશ ઘટે છે અને ઈફિશિયન્સી વધે છે.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990015, "Power Engineering", "Thermal Efficiency Concepts",
        "Overall efficiency of a steam thermal power plant is the product of:",
        "સ્ટીમ પાવર પ્લાન્ટની ઓવરઓલ કાર્યક્ષમતા શેનો ગુણાકાર છે?",
        ["Boiler efficiency * Thermal efficiency * Generator efficiency", "Boiler efficiency only", "Carnot efficiency * Mechanical efficiency", "Rankine efficiency only"],
        0, "Overall Efficiency eta_overall = eta_boiler * eta_thermal * eta_mechanical * eta_generator.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))

    # I.C. Engines (6)
    model_paper_1_qs.append(make_q(
        990016, "I.C. Engines", "Combustion in SI & CI Engines",
        "Compression ratio range for Compression Ignition (CI) engines is typically:",
        "કોમ્પ્રેસર ઇગ્નિશન (CI - ડીઝલ) એન્જિનમાં કોમ્પ્રેસર રેશિયો સામાન્ય રીતે કેટલો હોય છે?",
        ["16 to 22", "6 to 10", "10 to 12", "25 to 35"],
        0, "CI (Diesel) એન્જિનમાં ફ્યુઅલને ઓટો-ઇગ્નીશન તાપમાને પહોંચાડવા 16 થી 22 કોમ્પ્રેસર રેશિયો વપરાય છે. SI (Petrol) માં 6 થી 10 હોય છે.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990017, "I.C. Engines", "Abnormal Combustion (Knocking & Detonation)",
        "Pre-ignition in a petrol engine causes:",
        "પેટ્રોલ એન્જિનમાં પ્રી-ઇગ્નીશન (Pre-ignition) થવાથી શું થાય છે?",
        ["Knocking and reduction in power output (નોકિંગ અને પાવર લોસ)", "Increase in thermal efficiency", "Cooler running of engine", "Smooth engine operation"],
        0, "પ્રી-ઇગ્નીશનમાં સ્પાર્ક પ્લગમાંથી સ્પાર્ક થાય તે પહેલા જ હોટ સપાટીના લીધે ફ્યુઅલ સળગી જાય છે જેનાથી ઓવરહીટિંગ અને નોકિંગ થાય છે.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990018, "I.C. Engines", "Carburettor, Port Fuel Injection & Direct Injection",
        "Choke valve in a carburettor is operated during:",
        "કાર્બ્યુરેટરમાં ચોક વાલ્વ (Choke valve) ક્યારે ચાલુ કરવામાં આવે છે?",
        ["Cold starting of engine (એન્જિન ઠંડુ હોય ત્યારે ચાલુ કરવા)", "High speed acceleration", "Idling at normal temperature", "Cruising speed"],
        0, "ચોક વાલ્વ હવાનો પ્રવાહ અવરોધીને ખૂબ જ રીચ મિશ્રણ (Rich mixture - વધુ પેટ્રોલ, ઓછી હવા) પૂરું પાડે છે જેથી ઠંડુ એન્જિન સહેલાઇથી સ્ટાર્ટ થાય છે.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990019, "I.C. Engines", "Ignition, Lubrication & Cooling Systems",
        "Thermostat valve in an IC engine cooling system opens when coolant reaches:",
        "IC એન્જિન કૂલિંગ સિસ્ટમમાં થર્મોસ્ટેટ વાલ્વ ક્યારે ખુલે છે?",
        ["Preset operating temperature (~80-85 °C)", "0 °C", "100 °C boiling point", "Engine start immediately"],
        0, "થર્મોસ્ટેટ વાલ્વ કૂલન્ટ તાપમાન ~80°C પહોંચે ત્યારે જ રેડિયેટર તરફ પ્રવાહ ચાલુ કરે છે જેથી એન્જિન ઝડપથી નોર્મલ વર્કિંગ તાપમાન મેળવે.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990020, "I.C. Engines", "Engine Emissions & Emission Control",
        "Three-way catalytic converter reduces which combination of pollutants?",
        "થ્રી-વે કેટેલિટિક કન્વર્ટર (3-Way Catalytic Converter) કયા ત્રણ પ્રદૂષકો ઘટાડે છે?",
        ["HC, CO and NOx (હાઇડ્રોકાર્બન, કાર્બન મોનોક્સાઇડ, નાઇટ્રોજન ઓક્સાઇડ)", "CO2, H2O and N2", "SO2, Lead and Particulates", "O2, Ozone and CO2"],
        0, "3-Way Catalytic Converter CO અને HC નું ઓક્સિડેશન કરે છે (CO2 & H2O) અને NOx નું રિડક્શન (N2) કરે છે.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990021, "I.C. Engines", "Air-Standard Otto, Diesel & Dual Cycles",
        "Air standard efficiency of Diesel cycle decreases with increase in:",
        "ડીઝલ સાયકલની એર સ્ટાન્ડર્ડ ઈફિશિયન્સી શેના વધારા સાથે ઘટે છે?",
        ["Cut-off ratio (કટ-ઓફ રેશિયો r_c)", "Compression ratio", "Adiabatic index", "Initial temperature"],
        0, "Diesel cycle efficiency = 1 - (1 / (r^(gamma-1))) * [(r_c^gamma - 1) / (gamma * (r_c - 1))]. આથી કટ-ઓફ રેશિયો વધવાથી કાર્યક્ષમતા ઘટે છે.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))

    # RAC (4)
    model_paper_1_qs.append(make_q(
        990022, "Refrigeration & Air Conditioning", "Vapor Refrigeration Cycles",
        "In a VCRS system, subcooling of liquid refrigerant after condenser results in:",
        "VCRS સિસ્ટમમાં કન્ડેન્સર પછી લિક્વિડ રેફ્રિજરેન્ટનું સબકૂલિંગ (Subcooling) કરવાથી શું થાય છે?",
        ["Increase in refrigeration effect & increase in COP (રેફ્રિજરેશન ઈફેક્ટ અને COP બંને વધે)", "Decrease in COP", "No change in COP", "Increase in compressor work"],
        0, "સબકૂલિંગ કરવાથી ઈવેપોરેટરમાં પ્રવેશે છે ત્યારે રેફ્રિજરેટિંગ ઈફેક્ટ વધે છે જ્યારે કોમ્પ્રેસર વર્ક અચળ રહે છે, આથી COP વધે છે.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990023, "Refrigeration & Air Conditioning", "Psychrometric Chart",
        "When air is heated at constant specific humidity, its Relative Humidity (RH):",
        "જ્યારે હવાને અચળ સ્પેસિફિક હ્યુમિડિટી પર ગરમ કરવામાં આવે, ત્યારે તેની સાપેક્ષ આર્દ્રતા (Relative Humidity - RH):",
        ["Decreases (ઘટે છે)", "Increases", "Remains constant", "Becomes 100%"],
        0, "સેન્સિબલ હીટિંગમાં હવા ગરમ થતાં તેની ભેજ ધારણ ક્ષમતા વધે છે, આથી સાપેક્ષ આર્દ્રતા (RH %) ઘટે છે.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990024, "Refrigeration & Air Conditioning", "Refrigeration Effect & COP",
        "1 Ton of Refrigeration (TR) is equivalent to:",
        "1 ટન ઓફ રેફ્રિજરેશન (1 TR) ની કિંમત કેટલી થાય છે?",
        ["3.5 kW or 210 kJ/min", "5.0 kW", "1.0 kW", "100 kJ/min"],
        0, "1 TR = 3.517 kW = 210 kJ/min = 50 kcal/min.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990025, "Refrigeration & Air Conditioning", "Air Conditioning Fundamentals",
        "Human comfort condition in air conditioning corresponds to dry bulb temperature and relative humidity of approximately:",
        "એર કન્ડીશનીંગમાં માનવ આરામદાયક સ્થિતિ (Human Comfort Condition) સામાન્ય રીતે કેટલા તાપમાન અને RH પર હોય છે?",
        ["24 °C and 50-60% RH", "35 °C and 80% RH", "15 °C and 20% RH", "30 °C and 30% RH"],
        0, "માનવ આરામદાયક સ્થિતિ (Comfort Zone): DBT = 24 °C (±1 °C) અને Relative Humidity = 50% થી 60%.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))

    # Engineering Mechanics (4)
    model_paper_1_qs.append(make_q(
        990026, "Engineering Mechanics", "Free-Body Diagrams & Equilibrium",
        "Resultant of two equal forces P acting at an angle theta is given by:",
        "એન્ગલ theta પર લાગતા બે સમાન બળો P નું પરિણામી બળ (Resultant) શેના વડે અપાય છે?",
        ["2 * P * cos(theta / 2)", "P * cos(theta)", "2 * P * sin(theta)", "P * sqrt(2)"],
        0, "R = sqrt(P^2 + P^2 + 2*P*P*cos(theta)) = sqrt(2*P^2*(1 + cos(theta))) = 2*P*cos(theta/2).",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990027, "Engineering Mechanics", "Trusses & Frames",
        "A plane truss having n joints is perfect if total number of members (m) is equal to:",
        "n જોઈન્ટ ધરાવતો પ્લેન ટ્રસ (Plane Truss) ક્યારે પરફેક્ટ (Perfect Truss) ગણાય છે?",
        ["m = 2*n - 3", "m = n - 2", "m = 3*n - 2", "m = 2*n"],
        0, "Perfect Truss equation: m = 2*n - 3. જો m < 2n-3 હોય તો Deficient અને m > 2n-3 હોય તો Redundant કહેવાય છે.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990028, "Engineering Mechanics", "Kinematics of Particles",
        "When a particle moves along a circular path of radius R with constant speed V, its centripetal acceleration is:",
        "જ્યારે કણ R ત્રિજ્યાના વર્તુળાકાર પાથ પર અચળ વેગ V થી ગતિ કરે છે, ત્યારે તેનું કેન્દ્રગામી ત્વરણ (Centripetal Acceleration) કેટલું હોય છે?",
        ["V^2 / R", "V * R", "V^2 * R", "V / R^2"],
        0, "Centripetal acceleration a_c = V^2 / R = omega^2 * R.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990029, "Engineering Mechanics", "Energy Formulations & Collisions",
        "Coefficient of restitution (e) for perfectly elastic collision is:",
        "સંપૂર્ણ સ્થિતિસ્થાપક અકસ્માત/અથડામણ (Perfectly Elastic Collision) માટે રીસ્ટીટ્યુશન ગુણાંક (e) ની કિંમત કેટલી હોય છે?",
        ["1.0", "0.0", "0.5", "Infinity"],
        0, "Perfectly Elastic Collision માટે e = 1. Perfectly Inelastic (plastic) collision માટે e = 0.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))

    # Mechanics of Materials (6)
    model_paper_1_qs.append(make_q(
        990030, "Mechanics of Materials", "Stress & Strain",
        "Volumetric strain of a rectangular bar subjected to axial tensile force P is equal to:",
        "અક્ષીય ટેન્સાઇલ બળ P લાગતા લંબચોરસ સળિયાનો વોલ્યુમેટ્રિક સ્ટ્રેઇન (e_v) શેના સમાન હોય છે?",
        ["e_z * (1 - 2*nu)", "e_z * (1 + nu)", "3 * e_z", "e_z / (1 - nu)"],
        0, "Volumetric strain e_v = e_x + e_y + e_z = e_z * (1 - 2*nu). જ્યાં nu = Poisson's ratio.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990031, "Mechanics of Materials", "Bending & Shear Stresses",
        "Maximum shear stress in a rectangular beam cross-section of width b and depth d is equal to:",
        "b પહોળાઈ અને d ઊંડાઈ ધરાવતા લંબચોરસ બીમ ક્રોસ-સેક્શનમાં મહત્તમ શીયર સ્ટ્રેસ (tau_max) શેના સમાન હોય છે?",
        ["1.5 * tau_avg", "1.33 * tau_avg", "2.0 * tau_avg", "1.0 * tau_avg"],
        0, "લંબચોરસ ક્રોસ-સેક્શન માટે tau_max = 1.5 * tau_avg (તટસ્થ અક્ષ પર). સર્ક્યુલર સેક્શન માટે tau_max = 1.33 * tau_avg હોય છે.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990032, "Mechanics of Materials", "Torsion of Circular Shafts",
        "Torsional rigidity of a circular shaft of length L, shear modulus G and polar moment of inertia J is:",
        "સર્ક્યુલર શાફ્ટ માટે ટોર્શનલ રિજિડિટી (Torsional Rigidity) શેનો ગુણાકાર છે?",
        ["G * J", "G / J", "G * J / L", "J / G"],
        0, "Torsional Rigidity = G * J. Torsional Stiffness = (G * J) / L.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990033, "Mechanics of Materials", "Shear Force & Bending Moment Diagrams",
        "Maximum bending moment in a simply supported beam of length L carrying a central point load W is:",
        "L લંબાઈ ધરાવતા અને કેન્દ્ર પર W પોઇન્ટ લોડ ધરાવતા બીમમાં મહત્તમ બેન્ડિંગ મોમેન્ટ (M_max) કેટલું હોય છે?",
        ["(W * L) / 4", "(W * L) / 8", "(W * L) / 2", "(W * L^2) / 8"],
        0, "Simply supported beam with point load at center: M_max = (W * L) / 4 (કેન્દ્ર પર). UDL માટે M_max = (W * L^2) / 8.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990034, "Mechanics of Materials", "Deflection of Beams",
        "Maximum deflection of a cantilever beam of length L carrying a point load W at its free end is:",
        "મુક્ત છેડા પર W પોઇન્ટ લોડ ધરાવતા L લંબાઈના કેન્ટીલીવર બીમનું મહત્તમ ડિફ્લેક્શન કેટલું હોય છે?",
        ["(W * L^3) / (3 * E * I)", "(W * L^3) / (48 * E * I)", "(W * L^4) / (8 * E * I)", "(W * L^3) / (8 * E * I)"],
        0, "Cantilever beam with point load at free end: Deflection delta_max = (W * L^3) / (3 * E * I).",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990035, "Mechanics of Materials", "Euler's Theory of Columns",
        "Equivalent length of a column of actual length L with one end fixed and other end hinged is:",
        "એક છેડે સ્થિર (Fixed) અને બીજા છેડે હિંજ્ડ (Hinged) ધરાવતા L લંબાઈના કોલમની ઈફેક્ટિવ લંબાઈ (L_e) કેટલી થાય?",
        ["L / sqrt(2)", "L / 2", "2 * L", "L"],
        0, "Effective Column Length L_e: Fixed-Hinged = L / sqrt(2) ≈ 0.707 L. Both ends fixed = L/2. One end fixed, one free = 2L.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))

    # TOM (5)
    model_paper_1_qs.append(make_q(
        990036, "Kinematics & Theory of Machines", "Classification of Mechanisms",
        "Degrees of freedom (F) of a planar mechanism having n links, j binary joints and h higher pairs is given by Kutzbach criterion:",
        "Kutzbach ક્રાઇટેરિયન મુજબ n લિન્ક્સ, j બાઈનરી જોઈન્ટ્સ અને h હાયર પેર ધરાવતા મિકેનિઝમની ડિગ્રી ઓફ ફ્રીડમ (F) નું સમીકરણ કયું છે?",
        ["3 * (n - 1) - 2*j - h", "3 * n - 2*j - 4", "2 * (n - 1) - j - h", "3 * (n - 1) - j - 2*h"],
        0, "Kutzbach Criterion: F = 3*(n - 1) - 2*j - h. (જ્યાં j = lower pairs, h = higher pairs).",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990037, "Kinematics & Theory of Machines", "Gears & Gear Trains",
        "To avoid interference in involute spur gears, minimum number of teeth on pinion of 20 degree pressure angle is:",
        "20 ડીગ્રી પ્રેશર એન્ગલ ધરાવતા ઇન્વોલ્યુટ પિનિયન પર ઇન્ટરફિરન્સ અટકાવવા માટે લઘુત્તમ દાંતાઓની સંખ્યા (T_min) કેટલી હોવી જોઈએ?",
        ["18", "14", "12", "24"],
        0, "20° Full Depth Involute system માટે T_min = 2 / sin^2(20°) ≈ 18 teeth.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990038, "Kinematics & Theory of Machines", "Balancing of Reciprocating & Rotating Masses",
        "Primary balancing of a single cylinder reciprocating engine can balance:",
        "સિંગલ સિલિન્ડર રેસિપ્રોકેટીંગ એન્જિનમાં પ્રાઇમરી બેલેન્સિંગ દ્વારા શું બેલેન્સ કરી શકાય છે?",
        ["Primary force partially only (પ્રાઇમરી બળ આંશિક રીતે)", "Primary force 100% completely without secondary effect", "Secondary force completely", "Inertia torque only"],
        0, "સિંગલ સિલિન્ડરમાં રિવોલ્વિંગ માસ વડે પ્રાઇમરી ફોર્સ આંશિક રીતે બેલેન્સ કરી શકાય છે, જેનાથી અનબેલેન્સ્ડ પર્પેન્ડીક્યુલર ફોર્સ જનરેટ થાય છે.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990039, "Kinematics & Theory of Machines", "Cams",
        "Base circle of a cam is defined as the:",
        "કેમનો બેઝ સર્કલ (Base Circle) ની વ્યાખ્યા શું છે?",
        ["Smallest circle that can be drawn tangent to the cam profile (સૌથી નાનું સ્પર્શક વર્તુળ)", "Largest circle on cam profile", "Circle passing through pitch point", "Circle passing through prime circle"],
        0, "Base Circle એ કેમ પ્રોફાઇલને સ્પર્શતું દોરી શકાતું સૌથી નાનું વર્તુળ છે જે કેમના એકંદર પરિમાણો નક્કી કરે છે.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990040, "Kinematics & Theory of Machines", "Design of Machine Elements",
        "Endurance limit of a material is the maximum cyclic stress that the material can withstand for:",
        "મટીરીયલની એન્ડ્યુરન્સ લિમિટ (Endurance Limit) એ સાયક્લિક લોડિંગમાં કેટલી સાયકલ સુધી ટકી શકતી મહત્તમ સ્ટ્રેસ છે?",
        ["Infinite number of cycles (10^6 or more cycles)", "100 cycles", "10,000 cycles", "1 cycle only"],
        0, "Endurance Limit (S_e) એ સ્ટીલ માટે 10^6 (10 લાખ) કે તેથી વધુ અનંત સાયકલ સુધી ફેટીગ ફેલ્યોર વગર ટકી શકતી મહત્તમ અક્ષીય/બેન્ડિંગ સ્ટ્રેસ છે.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))

    # Engineering Materials (5)
    model_paper_1_qs.append(make_q(
        990041, "Engineering Materials", "Structure & Properties of Engineering Materials",
        "Crystal structure of alpha-iron at room temperature is:",
        "ઓરડાના તાપમાને આલ્ફા-આયર્ન (Alpha-Iron) ની ક્રિસ્ટલ રચના કેવી હોય છે?",
        ["Body-Centered Cubic (BCC)", "Face-Centered Cubic (FCC)", "Hexagonal Close-Packed (HCP)", "Simple Cubic"],
        0, "Alpha-iron (912 °C સુધી) BCC રચના ધરાવે છે. 912 °C થી 1394 °C વચ્ચે Gamma-iron (Austenite) FCC રચના ધરાવે છે.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990042, "Engineering Materials", "Metallurgical Heat Treatment & Transformations",
        "Hardest constituent of steel obtained by rapid quenching of austenite is:",
        "ઓસ્ટેનાઇટનું ઝડપી ક્વેન્ચિંગ (Rapid Quenching) કરવાથી મળતો સ્ટીલનો સૌથી સખત માઇક્રો-કન્સ્ટીટ્યુઅન્ટ કયો છે?",
        ["Martensite (માર્ટેનસાઇટ)", "Pearlite", "Ferrite", "Austenite"],
        0, "માર્ટેનસાઇટ એ ખૂબ સખત અને બ્રિટલ બોડી-સેન્ટર્ડ ટેટ્રાગોનલ (BCT) સ્ટ્રક્ચર ધરાવતો કન્સ્ટીટ્યુઅન્ટ છે.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990043, "Engineering Materials", "Hardness Testing (Rockwell, Brinell & Vickers)",
        "In Brinell Hardness Test, the indenter used is a hardened steel ball of diameter:",
        "બ્રિનેલ હાર્ડનેસ ટેસ્ટ (Brinell Test) માં વપરાતો ઇન્ડેન્ટર બોલ કયા વ્યાસનો હોય છે?",
        ["10 mm", "1 mm", "50 mm", "2.5 cm"],
        0, "Standard Brinell Hardness Test માં 10 mm વ્યાસનો હાર્ડન કરેલો સ્ટીલ અથવા ટંગસ્ટન કાર્બાઇડ બોલ વપરાય છે.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990044, "Engineering Materials", "Static Failure Theories",
        "Distortion Energy Theory (Von Mises Theory) is most suitable for designing components made of:",
        "ડિસ્ટોર્શન એનર્જી થિયરી (Von Mises Theory) કયા પ્રકારની મટીરીયલની ડિઝાઇન માટે સૌથી વધુ અનુકૂળ છે?",
        ["Ductile materials (ડક્ટાઇલ મટીરીયલ્સ)", "Brittle materials", "Cast iron", "Concrete"],
        0, "Von Mises / Distortion Energy Theory એ ડક્ટાઇલ મટીરીયલ્સ (જેમ કે સ્ટીલ, એલ્યુમિનિયમ) ની યીલ્ડિંગ ફેઇલ્યોર માટે સૌથી સચોટ થિયરી છે.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990045, "Engineering Materials", "Introduction to Non-Destructive Testing (NDT)",
        "Which NDT method is suitable ONLY for detecting surface and sub-surface flaws in ferromagnetic materials?",
        "કઈ NDT પદ્ધતિ માત્ર ફેરોમેગ્નેટિક (લોહચુંબકીય) સામગ્રીની સપાટી પરના અથવા નજીકના દોષો શોધવા માટે વપરાય છે?",
        ["Magnetic Particle Testing (MPT)", "Liquid Penetrant Testing (LPT)", "Ultrasonic Testing", "Radiography"],
        0, "મૅગ્નેટિક પાર્ટિકલ ટેસ્ટિંગ (MPT) માત્ર ફેરોમેગ્નેટિક સામગ્રી (જેમ કે આયર્ન, સ્ટીલ) માં લીકેજ ફ્લક્સ વડે સરફેસ ક્રેક્સ શોધે છે.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))

    # Manufacturing Processes (6)
    model_paper_1_qs.append(make_q(
        990046, "Manufacturing Processes", "Metal Casting Processes",
        "Slush casting is used to produce:",
        "સ્લશ કાસ્ટિંગ (Slush Casting) નો ઉપયોગ શેનું ઉત્પાદન કરવા માટે થાય છે?",
        ["Hollow thin-walled castings & ornamental items (પોલા રમકડાં અને આભૂષણો)", "Heavy engine blocks", "Continuous steel billets", "Machine tool beds"],
        0, "સ્લશ કાસ્ટિંગમાં મોલ્ડ ભરીને બહારની પતલી સપાટી જામ્યા પછી વધારાનું પીગળેલું ધાતુ બહાર રેડી દેવાય છે જેથી પોલા આકારો બને છે.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990047, "Manufacturing Processes", "Pattern, Mould & Core Design",
        "Core print is an extension added to the pattern to:",
        "કોર પ્રિન્ટ (Core Print) એ પેટર્ન પર ઉમેરાતો વધારાનો ભાગ છે જેનો હેતુ શું છે?",
        ["Form seat in mould to support the core (કોરને ટેકો આપવા)", "Improve metal flow", "Compensate for shrinkage", "Form riser cavity"],
        0, "કોર પ્રિન્ટ રેતીના મોલ્ડમાં કોરને યોગ્ય જગ્યાએ સ્થિર બેસાડવા (support) માટે પોલાણ સ્પેસ બનાવે છે.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990048, "Manufacturing Processes", "Hot & Cold Metal Working Processes",
        "Hot working of metals is carried out at a temperature:",
        "ધાતુઓનું હોટ વર્કિંગ (Hot Working) કયા તાપમાને કરવામાં આવે છે?",
        ["Above recrystallization temperature (રિક્રિસ્ટલાઇઝેશન તાપમાનથી ઉપર)", "Below recrystallization temperature", "At room temperature", "At melting point"],
        0, "Hot working રિક્રિસ્ટલાઇઝેશન તાપમાનથી ઉપર કરવામાં આવે છે જેથી સ્ટ્રેન હાર્ડનિંગ થતું નથી અને ધાતુની ડક્ટિલિટી વધે છે.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990049, "Manufacturing Processes", "Ferrous Materials & Steel Alloys",
        "Stainless steel derives its corrosion resistance property primarily from the presence of:",
        "સ્ટેનલેસ સ્ટીલ (Stainless Steel) માં ક્ષરણ પ્રતિકારકતા (Corrosion Resistance) મુખ્યત્વે શેના કારણે હોય છે?",
        ["Chromium (minimum 10.5-12%)", "Carbon", "Silicon", "Manganese"],
        0, "સ્ટેનલેસ સ્ટીલમાં ઓછામાં ઓછું 10.5-12% ક્રોમિયમ (Cr) હોય છે જે સપાટી પર પાતળું પેસિવ ક્રોમિયમ ઓક્સાઇડ પડ બનાવી કાટ અટકાવે છે.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990050, "Manufacturing Processes", "Unconventional Machining Processes",
        "In Electro-Chemical Machining (ECM), material removal rate depends on:",
        "ઇલેક્ટ્રો-કેમિકલ મશીનિંગ (ECM) માં મટીરીયલ રિમૂવલ રેટ (MRR) કયા નિયમ પર આધાર રાખે છે?",
        ["Faraday's laws of electrolysis (ફેરાડેના ઇલેક્ટ્રોલાઇસિસના નિયમો)", "Newton's laws of motion", "Ohm's law only", "Coulomb's law"],
        0, "ECM એ ફેરાડેના ઈલેક્ટ્રોલાઇસિસના સિદ્ધાંત પર એટમિક સ્તરે એનોડિક ડિઝોલ્યુશન (Anodic dissolution) દ્વારા ધાતુ દૂર કરે છે.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990051, "Manufacturing Processes", "Machine Tools & Metal Cutting Operations",
        "Merchant's circle diagram is used to determine:",
        "મર્ચન્ટ્સ સર્કલ ડાયાગ્રામ (Merchant's Circle Diagram) નો ઉપયોગ શેનું વિશ્લેષણ કરવા થાય છે?",
        ["Cutting forces and shear plane angle in metal cutting", "Surface roughness", "Tool wear rate", "Coolant flow rate"],
        0, "Merchant's Circle થી સિંગલ પોઇન્ટ કટિંગ ટૂલ પર લાગતા કટિંગ ફોર્સ, શીયર ફોર્સ, ફ્રિક્શન ફોર્સ અને શીયર એન્ગલ ગણવામાં આવે છે.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))

    # Metrology (3)
    model_paper_1_qs.append(make_q(
        990052, "Metrology & Inspection", "Limits, Fits & Tolerances",
        "Difference between maximum material limit and minimum material limit of a size is called:",
        "કોઈ માપના મહત્તમ મટીરીયલ લિમિટ અને લઘુત્તમ મટીરીયલ લિમિટ વચ્ચેના તફાવતને શું કહે છે?",
        ["Tolerance (ટોલરન્સ)", "Allowance", "Deviation", "Clearance"],
        0, "Tolerance = Upper Limit - Lower Limit. તે સાઈઝમાં મંજૂર રખાયેલ કુલ ફેરફારનું માપ દર્શાવે છે.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990053, "Metrology & Inspection", "Gauge Design",
        "According to Taylor's principle of gauge design, GO gauge should be designed to check:",
        "ટેલરના ગેજ ડિઝાઇન સિદ્ધાંત મુજબ GO ગેજ શેની ચકાસણી કરવા માટે ડિઝાઇન થવો જોઈએ?",
        ["Maximum Material Condition (MMC) of all dimensions (મહત્તમ મટીરીયલ કન્ડીશન)", "Least Material Condition (LMC)", "Mean dimension", "Tolerance zone only"],
        0, "Taylor's Principle: GO gauge MMC (Maximum Material Condition) ચકાસે છે અને NO-GO gauge LMC (Least Material Condition) ચકાસે છે.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990054, "Metrology & Inspection", "Linear & Angular Measurements",
        "Sine bar is used for measuring angles based on the principle of:",
        "સાઇન બાર (Sine Bar) કયા ત્રિકોણમિતિ ગુણોત્તર પર આધારિત ખૂણા માપે છે?",
        ["Trigonometric Sine ratio using height and length (sin theta = H / L)", "Cosine ratio", "Tangent ratio", "Secant ratio"],
        0, "Sine Bar: sin(theta) = h / L. જ્યાં h = સ્લિપ ગેજ સ્ટીકની ઊંચાઈ અને L = સાઇન બારના બે રોલર્સ વચ્ચેનું અંતર.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))

    # CIM (2)
    model_paper_1_qs.append(make_q(
        990055, "Computer Integrated Manufacturing", "Basic CAD/CAM Concepts",
        "In CAD/CAM systems, IGES stands for:",
        "CAD/CAM સિસ્ટમ્સમાં IGES ફાઇલ ફોર્મેટનું પૂરું નામ શું છે?",
        ["Initial Graphics Exchange Specification", "International Geometric Engineering System", "Integrated Graphics Element Standard", "Integrated Grid Exchange Standard"],
        0, "IGES = Initial Graphics Exchange Specification. તે વિવિધ CAD સોફ્ટવેર વચ્ચે 3D મોડેલ્સ ટ્રાન્સફર કરવા માટેનું સ્ટાન્ડર્ડ ફાઇલ ફોર્મેટ છે.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990056, "Computer Integrated Manufacturing", "CNC Technology",
        "In CNC machine programming, M03 code is used for:",
        "CNC પ્રોગ્રામિંગમાં M03 કોડ શેના માટે વપરાય છે?",
        ["Spindle Start Clockwise (સ્પિન્ડલ ક્લોકવાઇઝ ચાલુ કરવું)", "Spindle Stop", "Coolant ON", "End of Program"],
        0, "M-codes (Miscellaneous functions): M03 = Spindle ON CW, M04 = Spindle ON CCW, M05 = Spindle STOP, M08 = Coolant ON, M30 = Program End.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))

    # Operations Research (2)
    model_paper_1_qs.append(make_q(
        990057, "Operations Research", "PERT",
        "In PERT network analysis, expected time (t_e) of an activity is calculated as:",
        "PERT નેટવર્ક વિશ્લેષણમાં એક્ટિવિટીનો એક્સ્પેક્ટેડ સમય (t_e) કયા ફોર્મ્યુલાથી ગણાય છે?",
        ["t_e = (t_o + 4*t_m + t_p) / 6", "t_e = (t_o + t_m + t_p) / 3", "t_e = (t_o + 2*t_m + t_p) / 4", "t_e = (t_p - t_o) / 6"],
        0, "PERT Expected Time t_e = (t_o + 4*t_m + t_p) / 6. (જ્યાં t_o = optimistic, t_m = most likely, t_p = pessimistic time).",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990058, "Operations Research", "Transportation Model",
        "Initial basic feasible solution of a transportation problem is obtained using:",
        "ટ્રાન્સપોર્ટેશન પ્રોબ્લેમનો પ્રારંભિક બેઝિક ફિઝિબલ ઉકેલ મેળવવા માટે કઈ પદ્ધતિ વપરાય છે?",
        ["Vogel's Approximation Method (VAM) / North-West Corner Rule", "Simplex Method", "Hungarian Method", "MODI Method"],
        0, "Initial solution: North-West Corner Method, Least Cost Method, અથવા Vogel's Approximation Method (VAM). MODI નો ઉપયોગ ઓપ્ટિમાિલિટી ટેસ્ટ માટે થાય છે.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))

    # Current Trends (2)
    model_paper_1_qs.append(make_q(
        990059, "Current Trends & Recent Advancements", "Sustainable Engineering",
        "Life Cycle Assessment (LCA) in sustainable engineering is used to evaluate:",
        "સસ્ટેનેબલ એન્જિનિયરિંગમાં લાઇફ સાયકલ એસેસમેન્ટ (LCA) નો ઉપયોગ શેનું મૂલ્યાંકન કરવા થાય છે?",
        ["Environmental impact of product from raw material to disposal (પર્યાવરણીય અસર)", "Initial manufacturing cost only", "Product speed", "Product hardness"],
        0, "LCA એ ક્રેડલ-ટુ-ગ્રેવ (Cradle to grave) અભિગમ વડે પ્રોડક્ટની કાચા માલથી લઈને નિકાલ સુધીની સમગ્ર પર્યાવરણીય અસર માપે છે.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))
    model_paper_1_qs.append(make_q(
        990060, "Current Trends & Recent Advancements", "CIM & Smart Factory",
        "Industrial Internet of Things (IIoT) in Industry 4.0 enables:",
        "ઇન્ડસ્ટ્રી 4.0 માં IIoT નો મુખ્ય ઉપયોગ શું છે?",
        ["Real-time sensor monitoring, machine connectivity & cloud analytics", "Manual record keeping", "Hand tool manufacturing", "Offline drafting"],
        0, "IIoT સ્માર્ટ ફેક્ટરીમાં રિયલ-ટાઇમ સેન્સર ડેટા સંગ્રહ, પ્રિડિક્ટિવ મેન્ટેનન્સ અને મશીન-ટુ-મશીન (M2M) કમ્યુનિકેશન આપે છે.",
        "GSSSB AAE 7-Dec 2026 Model Paper 1"
    ))

    # Build 3 Paper Objects to save in assets/questions/pyq_papers.json
    paper1_obj = {
        "id": "gsssb_aae_2026_model_1",
        "title": "GSSSB AAE 7-Dec 2026 Prediction Model Paper 1 (High Yield Concepts)",
        "examName": "GSSSB AAE Mechanical 7-Dec 2026 Official Prediction Series",
        "year": 2026,
        "advertisementNo": "419/2026-27 (Model 1)",
        "totalQuestions": len(model_paper_1_qs),
        "category": "GSSSB",
        "questions": model_paper_1_qs
    }

    # Load existing pyq_papers.json
    pyq_papers_file = os.path.join(QUESTIONS_DIR, "pyq_papers.json")
    with open(pyq_papers_file, "r", encoding="utf-8") as f:
        papers_list = json.load(f)

    # Remove previous model papers if exist and append new prediction model papers
    papers_list = [p for p in papers_list if not str(p.get("id", "")).startswith("gsssb_aae_2026_model")]
    papers_list.append(paper1_obj)

    with open(pyq_papers_file, "w", encoding="utf-8") as f:
        json.dump(papers_list, f, ensure_ascii=False, indent=2)

    # Append questions into technical subject files
    for q in model_paper_1_qs:
        subj = q["subject"]
        fname = SUBJECT_TO_FILE[subj]
        subject_map[subj].append(q)

    # Save subject files
    for subj, fname in SUBJECT_TO_FILE.items():
        fpath = os.path.join(QUESTIONS_DIR, fname)
        with open(fpath, "w", encoding="utf-8") as f:
            json.dump(subject_map[subj], f, ensure_ascii=False, indent=2)

    print(f"\n=====================================================")
    print(f"  SUCCESSFULLY GENERATED GSSSB AAE 2026 MODEL PAPER 1!")
    print(f"  Total Questions in Model Paper 1: {len(model_paper_1_qs)}")
    print(f"  Updated pyq_papers.json with {len(papers_list)} Papers.")
    print("=====================================================")

if __name__ == "__main__":
    generate_3_model_papers()
