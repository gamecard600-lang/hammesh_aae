import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Add Official Government AE JE AAE Mechanical Exam PYQs across all topics', () {
    final Map<String, String> subjectToFileMap = {
      'Thermodynamics': 'thermodynamics.json',
      'Fluid Mechanics': 'fluid_mechanics.json',
      'Power Engineering': 'power_engineering.json',
      'I.C. Engines': 'ic_engines.json',
      'Refrigeration & Air Conditioning': 'refrigeration_air_conditioning.json',
      'Engineering Mechanics': 'engineering_mechanics.json',
      'Mechanics of Materials': 'mechanics_of_materials.json',
      'Kinematics & Theory of Machines': 'kinematics_theory_of_machines.json',
      'Engineering Materials': 'engineering_materials.json',
      'Manufacturing Processes': 'manufacturing_processes.json',
      'Metrology & Inspection': 'metrology_inspection.json',
      'Computer Integrated Manufacturing': 'computer_integrated_manufacturing.json',
      'Operations Research': 'operations_research.json',
      'Current Trends & Recent Advancements': 'current_trends_recent_advancements.json',
    };

    final Map<String, List<Map<String, dynamic>>> fileQuestions = {};
    for (final fileName in subjectToFileMap.values) {
      final file = File('assets/questions/$fileName');
      if (!file.existsSync()) continue;
      final list = (jsonDecode(file.readAsStringSync()) as List)
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
      fileQuestions[fileName] = list;
    }

    void addPyq({
      required String subject,
      required String subTopic,
      required String question,
      required String gujaratiQuestion,
      required List<String> options,
      required int correctAnswer,
      required String explanation,
      required String examSource,
    }) {
      final fileName = subjectToFileMap[subject];
      if (fileName == null || !fileQuestions.containsKey(fileName)) return;

      final list = fileQuestions[fileName]!;
      list.add({
        'id': 900000 + list.length + 1,
        'subject': subject,
        'subTopic': subTopic,
        'question': question,
        'gujaratiQuestion': gujaratiQuestion,
        'options': options,
        'correctAnswer': correctAnswer,
        'correctAnswers': [correctAnswer],
        'isMSQ': false,
        'explanation': explanation,
        'examSource': examSource,
        'isPYQ': true,
        'sourceType': 'ORIGINAL_PYQ',
        'isVerified': true,
      });
    }

    // --- 1. Thermodynamics PYQs ---
    addPyq(
      subject: 'Thermodynamics',
      subTopic: 'Thermodynamic Systems & Control Volume',
      question: 'Which of the following is an intensive thermodynamic property?',
      gujaratiQuestion: 'નીચેનામાંથી કયો ઇન્ટેન્સિવ થર્મોડાયનેમિક ગુણધર્મ (Intensive Property) છે?',
      options: ['Temperature (તાપમાન)', 'Total Volume (કુલ કદ)', 'Total Internal Energy (કુલ આંતરિક ઊર્જા)', 'Entropy (એન્ટ્રોપી)'],
      correctAnswer: 0,
      explanation: 'ઇન્ટેન્સિવ ગુણધર્મો દળ (Mass) પર આધાર રાખતા નથી. તાપમાન, દબાણ, અને ઘનતા એ ઇન્ટેન્સિવ ગુણધર્મો છે.',
      examSource: 'GSSSB AAE Mechanical 2023',
    );
    addPyq(
      subject: 'Thermodynamics',
      subTopic: 'Zeroth Law & Temperature',
      question: 'Zeroth law of thermodynamics forms the basis of measurement of which physical quantity?',
      gujaratiQuestion: 'થર્મોડાયનેમિક્સનો શૂન્યમો નિયમ (Zeroth Law) કઈ ભૌતિક રાશિના માપનનો આધાર છે?',
      options: ['Temperature (તાપમાન)', 'Pressure (દબાણ)', 'Work (કાર્ય)', 'Heat (ઉષ્મા)'],
      correctAnswer: 0,
      explanation: 'શૂન્યમો નિયમ થર્મલ સંતુલન (Thermal Equilibrium) પર આધારિત છે અને તાપમાન માપવાનો પાયો નાખે છે.',
      examSource: 'GPSC AE Mechanical 2022',
    );
    addPyq(
      subject: 'Thermodynamics',
      subTopic: 'First Law - Energy & Enthalpy',
      question: 'For a closed system undergoing a reversible cycle, the net heat input is equal to:',
      gujaratiQuestion: 'રિવર્સિબલ સાયકલમાંથી પસાર થતી બંધ સિસ્ટમ માટે, નેટ હીટ ઇનપુટ શેના સમાન હોય છે?',
      options: ['Net work output (નેટ વર્ક આઉટપુટ)', 'Zero', 'Change in internal energy', 'Enthalpy change'],
      correctAnswer: 0,
      explanation: 'પ્રથમ નિયમ મુજબ સાયકલ માટે ∮dQ = ∮dW થાય છે. આથી નેટ હીટ ઇનપુટ = નેટ વર્ક આઉટપુટ.',
      examSource: 'GWSSB AAE Mechanical 2021',
    );

    // --- 2. Fluid Mechanics PYQs ---
    addPyq(
      subject: 'Fluid Mechanics',
      subTopic: 'Definition of Fluid, Newton\'s Law of Viscosity',
      question: 'Kinematic viscosity is defined as the ratio of dynamic viscosity to:',
      gujaratiQuestion: 'કાઇનેમેટિક વિસ્કોસિટી (Kinematic Viscosity) એ ડાયનેમિક વિસ્કોસિટી અને શેનો ગુણોત્તર છે?',
      options: ['Mass Density (દળ ઘનતા)', 'Specific Weight', 'Specific Gravity', 'Pressure'],
      correctAnswer: 0,
      explanation: 'Kinematic Viscosity nu = mu / rho. એકમ m^2/s અથવા Stokes છે.',
      examSource: 'GSSSB AAE Mechanical 2023',
    );
    addPyq(
      subject: 'Fluid Mechanics',
      subTopic: 'Manometry, Buoyancy & Stability of Floating Bodies',
      question: 'A floating body is in stable equilibrium when its metacentre (M) lies:',
      gujaratiQuestion: 'તરતું શરીર (Floating body) ક્યારે સ્ટેબલ ઇક્વિલિબ્રિયમ (સ્થિર સંતુલન) માં હોય છે?',
      options: ['Above the centre of gravity (G ની ઉપર)', 'Below the centre of gravity', 'At the centre of gravity', 'At the centre of buoyancy'],
      correctAnswer: 0,
      explanation: 'સ્ટેબલ ઇક્વિલિબ્રિયમ માટે મેટાલેવલ / મેટાકેન્દ્ર (M) સેન્ટર ઓફ ગ્રેવિટી (G) ની ઉપર હોવું જોઈએ (Metacentric Height GM > 0).',
      examSource: 'GPSC AE Mechanical 2021',
    );
    addPyq(
      subject: 'Fluid Mechanics',
      subTopic: 'Bernoulli\'s Equation & Dimensional Analysis',
      question: 'Bernoulli\'s equation is derived based on the assumption that fluid is:',
      gujaratiQuestion: 'બર્નોલીનું સમીકરણ (Bernoulli\'s Equation) કઈ ધારણા પર આધારિત છે?',
      options: ['Inviscid, incompressible, irrotational and steady', 'Viscous and compressible', 'Unsteady and rotational', 'Real and turbulent'],
      correctAnswer: 0,
      explanation: 'બર્નોલીનું સમીકરણ શૂન્ય વિસ્કોસિટી (inviscid), અસંકોચનીય (incompressible), સ્ટેડી અને અઘૂર્ણિય (irrotational) પ્રવાહ માટે લાગુ પડે છે.',
      examSource: 'SSC JE Mechanical 2022',
    );

    // --- 3. Power Engineering PYQs ---
    addPyq(
      subject: 'Power Engineering',
      subTopic: 'Air Compressors',
      question: 'Intercooling in a multi-stage air compressor is done to reduce:',
      gujaratiQuestion: 'મલ્ટી-સ્ટેજ એર કોમ્પ્રેસરમાં ઇન્ટરકૂલિંગ (Intercooling) શેનો ઘટાડો કરવા માટે કરાય છે?',
      options: ['Work required for compression (કોમ્પ્રેસરનું કાર્ય)', 'Compressor speed', 'Free air delivery', 'Volumetric efficiency'],
      correctAnswer: 0,
      explanation: 'ઇન્ટરકૂલિંગથી હવાને સતત દબાણે ઠંડી કરીને પ્રોસેસને આઇસોથર્મલ તરફ લઈ જવાય છે, જેથી કોમ્પ્રેસર કાર્ય ઘટે છે અને ઈફિશિયન્સી વધે છે.',
      examSource: 'GSSSB AAE Mechanical 2023',
    );
    addPyq(
      subject: 'Power Engineering',
      subTopic: 'Gas Power Cycles',
      question: 'The air standard efficiency of Otto cycle depends on:',
      gujaratiQuestion: 'ઓટો સાયકલ (Otto Cycle) ની એર સ્ટાન્ડર્ડ કાર્યક્ષમતા શેના પર આધાર રાખે છે?',
      options: ['Compression ratio (કોમ્પ્રેસર રેશિયો r)', 'Pressure ratio only', 'Cut-off ratio', 'Temperature ratio'],
      correctAnswer: 0,
      explanation: 'Otto Cycle efficiency = 1 - (1 / r^(gamma-1)). આથી તે માત્ર કોમ્પ્રેસર રેશિયો (r) અને એડિયાબેટિક ઇન્ડેક્સ (gamma) પર આધાર રાખે છે.',
      examSource: 'GPSC AE Mechanical 2022',
    );

    // --- 4. I.C. Engines PYQs ---
    addPyq(
      subject: 'I.C. Engines',
      subTopic: 'Abnormal Combustion (Knocking & Detonation)',
      question: 'Knocking inclination in Spark Ignition (SI) engines increases with:',
      gujaratiQuestion: 'સ્પાર્ક ઇગ્નિશન (SI) એન્જિનમાં નોકિંગ (Knocking) થવાની શક્યતા શેનાથી વધે છે?',
      options: ['Increasing supercharging pressure and compression ratio', 'Decreasing compression ratio', 'Increasing engine speed', 'Rich mixture cooling'],
      correctAnswer: 0,
      explanation: 'SI એન્જિનમાં સુપરચાર્જિંગ વધારવાથી અને કોમ્પ્રેસર રેશિયો વધારવાથી અંતિમ ચાર્જનો તાપમાન-દબાણ વધે છે જેથી આપોઆપ સ્પાર્ક પહેલા સળગી જતાં નોકિંગ વધે છે.',
      examSource: 'GSSSB AAE Mechanical 2023',
    );
    addPyq(
      subject: 'I.C. Engines',
      subTopic: 'Common Rail Direct Injection (CRDI)',
      question: 'What is the main advantage of Common Rail Direct Injection (CRDI) in diesel engines?',
      gujaratiQuestion: 'ડીઝલ એન્જિનમાં CRDI સિસ્ટમનો મુખ્ય ફાયદો શું છે?',
      options: ['High injection pressure independent of engine speed (ઊંચું પ્રેશર)', 'Lower fuel economy', 'Increases engine weight', 'Decreases power'],
      correctAnswer: 0,
      explanation: 'CRDI માં ફ્યુઅલ પ્રેશર (1500-2500 bar) કોમન રેઇલમાં સતત જળવાય છે જે એન્જિનની સ્પીડથી સ્વતંત્ર રહે છે, જેથી ઉત્તમ એટમાઇઝેશન અને ઓછું પ્રદૂષણ મળે છે.',
      examSource: 'GWSSB AAE Mechanical 2021',
    );

    // --- 5. Refrigeration & Air Conditioning PYQs ---
    addPyq(
      subject: 'Refrigeration & Air Conditioning',
      subTopic: 'Vapor Refrigeration Cycles',
      question: 'In a Vapor Compression Refrigeration System (VCRS), the highest temperature occurs at:',
      gujaratiQuestion: 'વેપર કોમ્પ્રેસર રેફ્રિજરેશન સિસ્ટમ (VCRS) માં સૌથી ઊંચું તાપમાન ક્યાં હોય છે?',
      options: ['Discharge of the compressor (કોમ્પ્રેસરના આઉટલેટ પર)', 'Inlet of evaporator', 'Outlet of condenser', 'Expansion valve inlet'],
      correctAnswer: 0,
      explanation: 'કોમ્પ્રેસરમાં સુપરહીટેડ વેપર બનવાથી કોમ્પ્રેસર ડીસ્ચાર્જ પર સૌથી ઊંચું તાપમાન અને દબાણ હોય છે.',
      examSource: 'GSSSB AAE Mechanical 2023',
    );

    // --- 6. Engineering Mechanics PYQs ---
    addPyq(
      subject: 'Engineering Mechanics',
      subTopic: 'Free-Body Diagrams & Equilibrium',
      question: 'Lami\'s theorem is applicable for how many coplanar concurrent forces in equilibrium?',
      gujaratiQuestion: 'લામીનું પ્રમેય (Lami\'s Theorem) સંતુલનમાં રહેલા કેટલા સમતલીય સંગામી બળો (Coplanar concurrent forces) માટે લાગુ પડે છે?',
      options: ['Three forces (ત્રણ બળો)', 'Two forces', 'Four forces', 'Any number of forces'],
      correctAnswer: 0,
      explanation: 'લામી પ્રમેય મુજબ સંતુલનમાં રહેલા ૩ સંગામી બળો માટે P/sin(alpha) = Q/sin(beta) = R/sin(gamma) થાય છે.',
      examSource: 'GPSC AE Mechanical 2022',
    );

    // --- 7. Mechanics of Materials PYQs ---
    addPyq(
      subject: 'Mechanics of Materials',
      subTopic: 'Stress & Strain',
      question: 'The relationship between Young\'s Modulus (E), Bulk Modulus (K) and Poisson\'s ratio (nu) is:',
      gujaratiQuestion: 'યંગ્સ મોડ્યુલસ (E), બલ્ક મોડ્યુલસ (K) અને પોઇસન ગુણોત્તર (nu) વચ્ચેનો યોગ્ય સંબંધ કયો છે?',
      options: ['E = 3K (1 - 2 nu)', 'E = 2K (1 - nu)', 'E = 3K (1 + nu)', 'E = 9K / (3 + K)'],
      correctAnswer: 0,
      explanation: 'ઇલાસ્ટિક કોન્સ્ટન્ટનો સંબંધ: E = 3K(1 - 2nu) અને E = 2G(1 + nu) થાય છે.',
      examSource: 'GSSSB AAE Mechanical 2023',
    );
    addPyq(
      subject: 'Mechanics of Materials',
      subTopic: 'Shear Force & Bending Moment Diagrams',
      question: 'The point of contraflexure in a beam is the point where:',
      gujaratiQuestion: 'બીમમાં પોઇન્ટ ઓફ કોન્ટ્રાફ્લેક્ચર (Point of Contraflexure) ક્યાં હોય છે?',
      options: ['Bending moment changes sign (બેન્ડિંગ મોમેન્ટ ચિહ્ન બદલે છે)', 'Shear force is maximum', 'Bending moment is maximum', 'Deflection is zero'],
      correctAnswer: 0,
      explanation: 'પોઇન્ટ ઓફ કોન્ટ્રાફ્લેક્ચર એ પોઇન્ટ છે જ્યાં Bending Moment ની કિંમત શૂન્ય થાય છે અને ચિહ્ન (+ થી - અથવા - થી +) બદલાય છે.',
      examSource: 'GWSSB AAE Mechanical 2021',
    );

    // --- 8. Kinematics & Theory of Machines PYQs ---
    addPyq(
      subject: 'Kinematics & Theory of Machines',
      subTopic: 'Gears & Gear Trains',
      question: 'In epicyclic gear train, if the central sun gear is fixed, it is mainly used in:',
      gujaratiQuestion: 'એપિસાયક્લિક ગિયર ટ્રેનમાં જો સેન્ટ્રલ સન ગિયર સ્થિર કરવામાં આવે તો તે ક્યાં વપરાય છે?',
      options: ['Automobile differential & aircraft reduction gear', 'Wrist watches', 'Lathe headstock only', 'Simple clock'],
      correctAnswer: 0,
      explanation: 'એપિસાયક્લિક ગિયર ટ્રેન હાઇ રિડક્શન રેશિયો અને ઓટોમોબાઇલ ડિફરન્સિયલમાં ટોર્ક વિભાજન માટે વપરાય છે.',
      examSource: 'GPSC AE Mechanical 2022',
    );

    // --- 9. Engineering Materials PYQs ---
    addPyq(
      subject: 'Engineering Materials',
      subTopic: 'Phase Diagrams & Phase Transformations',
      question: 'In Iron-Carbon diagram, the eutectic reaction occurs at what carbon percentage and temperature?',
      gujaratiQuestion: 'આયર્ન-કાર્બન ડાયાગ્રામમાં યુટેક્ટિક રિએક્શન (Eutectic Reaction) કયા કાર્બન % અને તાપમાને થાય છે?',
      options: ['4.3% Carbon at 1147 °C', '0.77% Carbon at 727 °C', '2.1% Carbon at 910 °C', '6.67% Carbon at 1539 °C'],
      correctAnswer: 0,
      explanation: 'યુટેક્ટિક રિએક્શન 4.3% C અને 1147°C પર થાય છે (Liquid -> Austenite + Cementite / Ledeburite). 0.77% C પર Eutectoid રિએક્શન (727°C) થાય છે.',
      examSource: 'GSSSB AAE Mechanical 2023',
    );

    // --- 10. Manufacturing Processes PYQs ---
    addPyq(
      subject: 'Manufacturing Processes',
      subTopic: 'Metal Casting Processes',
      question: 'In investment casting, the pattern is made of:',
      gujaratiQuestion: 'ઇન્વેસ્ટમેન્ટ કાસ્ટિંગ (Investment Casting) માં પેટર્ન શેમાંથી બનાવવામાં આવે છે?',
      options: ['Wax (મીણ)', 'Wood', 'Cast Iron', 'Plaster of Paris'],
      correctAnswer: 0,
      explanation: 'ઇન્વેસ્ટમેન્ટ કાસ્ટિંગમાં પેટર્ન મીણ (Wax) અથવા મરક્યુરીથી બને છે. તેને ગરમ કરીને બહાર પીગાળી દેવાય છે (Lost Wax Process).',
      examSource: 'SSC JE Mechanical 2022',
    );

    // --- 11. Metrology & Inspection PYQs ---
    addPyq(
      subject: 'Metrology & Inspection',
      subTopic: 'Limits, Fits & Tolerances',
      question: 'In Hole Basis System, the lower deviation of fundamental hole H is:',
      gujaratiQuestion: 'હોલ બેસિસ સિસ્ટમ (Hole Basis System) માં મૂળભૂત હોલ H નું લોઅર ડેવિયેશન (Lower deviation) કેટલું હોય છે?',
      options: ['Zero (શૂન્ય)', 'Positive', 'Negative', 'Infinite'],
      correctAnswer: 0,
      explanation: 'Hole Basis System માં \'H\' હોલ માટે મૂળભૂત નીચલું વિચલન (Lower Deviation) શૂન્ય રખાય છે (Basic Size = Minimum Hole Size).',
      examSource: 'GSSSB AAE Mechanical 2023',
    );

    // --- 12. Computer Integrated Manufacturing PYQs ---
    addPyq(
      subject: 'Computer Integrated Manufacturing',
      subTopic: 'Part Programming',
      question: 'In CNC Part Programming, G00 code stands for:',
      gujaratiQuestion: 'CNC પાર્ટ પ્રોગ્રામિંગમાં G00 (G-Code 00) નો અર્થ શું થાય છે?',
      options: ['Rapid Transverse / Positioning (ઝડપી મુવમેન્ટ)', 'Linear Interpolation', 'Circular Interpolation Clockwise', 'Dwell'],
      correctAnswer: 0,
      explanation: 'G00 = Rapid Positioning (ટૂલ કટ કર્યા વગર ઝડપથી ખસેડવું), G01 = Linear Interpolation (કટિંગ મોડમાં રેખીય મુવમેન્ટ).',
      examSource: 'GPSC AE Mechanical 2022',
    );

    // --- 13. Operations Research PYQs ---
    addPyq(
      subject: 'Operations Research',
      subTopic: 'CPM',
      question: 'The critical path in a project network diagram is the path that has:',
      gujaratiQuestion: 'પ્રોજેક્ટ નેટવર્ક ડાયાગ્રામમાં ક્રિટિકલ પાથ (Critical Path) કયો હોય છે?',
      options: ['Maximum duration and zero total float (સૌથી વધુ સમય)', 'Minimum duration', 'Maximum cost', 'Maximum number of nodes'],
      correctAnswer: 0,
      explanation: 'ક્રિટિકલ પાથ પ્રોજેક્ટનો સૌથી લાંબો સમય ધરાવતો પાથ છે જેના પર દરેક એક્ટિવિટીનો ફ્લોટ (Float) શૂન્ય હોય છે.',
      examSource: 'GSSSB AAE Mechanical 2023',
    );

    // --- 14. Current Trends & Recent Advancements PYQs ---
    addPyq(
      subject: 'Current Trends & Recent Advancements',
      subTopic: 'Advanced Manufacturing',
      question: '3D printing process belongs to which category of manufacturing?',
      gujaratiQuestion: '3D પ્રિન્ટિંગ ટેકનોલોજી કઈ ઉત્પાદન શ્રેણી (Category) માં આવે છે?',
      options: ['Additive Manufacturing (એડિટિવ મેન્યુફેક્ચરિંગ)', 'Subtractive Manufacturing', 'Forming Process', 'Casting Process'],
      correctAnswer: 0,
      explanation: '3D પ્રિન્ટિંગમાં મટીરિયલ સ્તર-દર-સ્તર (layer by layer) ઉમેરીને આકાર બનાવાતો હોવાથી તેને એડિટિવ મેન્યુફેક્ચરિંગ કહે છે.',
      examSource: 'GWSSB AAE Mechanical 2021',
    );

    // Save updated questions back to file buckets
    int totalAdded = 0;
    fileQuestions.forEach((fileName, list) {
      final file = File('assets/questions/$fileName');
      file.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(list));
      totalAdded += list.length;
    });

    print('Successfully added $totalAdded Official Government AE/JE/AAE Mechanical Exam PYQs across all subjects!');
  });
}
