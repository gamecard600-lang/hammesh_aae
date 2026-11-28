import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RevisionPlanDay {
  final int dayNumber;
  final String dateStr;
  final String displayDate;
  final String technicalCoverage;
  final List<String> technicalTopics;
  final String nonTechnicalCoverage;
  final String nonTechnicalSubject;
  final String mockTestType;

  const RevisionPlanDay({
    required this.dayNumber,
    required this.dateStr,
    required this.displayDate,
    required this.technicalCoverage,
    required this.technicalTopics,
    required this.nonTechnicalCoverage,
    required this.nonTechnicalSubject,
    required this.mockTestType,
  });
}

class RevisionPlanService {
  static const String _checklistPrefix = 'combined_plan_checklist_v2_';
  static const String _completedDaysKey = 'combined_plan_completed_days_v2';

  static final List<RevisionPlanDay> schedule15Days = [
    const RevisionPlanDay(
      dayNumber: 1,
      dateStr: '2026-11-22',
      displayDate: '22 Nov (રવિવાર)',
      technicalCoverage: 'Thermodynamics (Topics 1–10), Fluid Mechanics (Topics 11–14)',
      technicalTopics: [
        'Thermodynamic Systems & Control Volume',
        'Zeroth Law & Temperature',
        'First Law - Energy & Enthalpy',
        'Second Law - Heat Engines & COP',
        'Kelvin-Planck & Clausius Statements',
        'Carnot Cycle & Reversibility',
        'Entropy & Clausius Inequality',
        'Properties, Process & State',
        'Pure Substances & Ideal/Real Gases',
        'Rankine, Brayton & Vapor Compression Cycles',
        "Definition of Fluid, Newton's Law of Viscosity",
        'Mass Density, Specific Volume & Specific Gravity',
        'Manometry, Buoyancy & Stability of Floating Bodies',
        'Fluid Acceleration, Continuity & Momentum Equations'
      ],
      nonTechnicalCoverage: 'Reasoning: Series, Analogy, Coding-Decoding',
      nonTechnicalSubject: 'Reasoning & Data Interpretation',
      mockTestType: 'Technical Mock Test',
    ),
    const RevisionPlanDay(
      dayNumber: 2,
      dateStr: '2026-11-23',
      displayDate: '23 Nov (સોમવાર)',
      technicalCoverage: 'Fluid Mechanics (Topics 15–23), Power Engineering (Topics 24–26)',
      technicalTopics: [
        "Euler's Equation & Rotodynamic Machines",
        'Flow Through Pipes & Head Losses',
        'Units, Dimensions & Fluid Properties',
        'Compressibility, Surface Tension & Fluid Statics',
        'Control-Volume Analysis of Mass, Momentum & Energy',
        "Bernoulli's Equation & Dimensional Analysis",
        'Viscous Flow, Boundary Layer & Turbulent Flow',
        'Water Turbines, Heads, Efficiencies & Velocity Triangles',
        'Pelton Wheel, Francis Turbine & Kaplan Turbine',
        'Air Compressors',
        'Vapor Power Cycles',
        'Regeneration'
      ],
      nonTechnicalCoverage: 'Quant: Percentage, Ratio, Average',
      nonTechnicalSubject: 'Quantitative Aptitude',
      mockTestType: 'Non-Technical Mock Test',
    ),
    const RevisionPlanDay(
      dayNumber: 3,
      dateStr: '2026-11-24',
      displayDate: '24 Nov (મંગળવાર)',
      technicalCoverage: 'Power Engineering (Topics 27–31), I.C. Engines (Topics 32–37)',
      technicalTopics: [
        'Compressor Classification',
        'Gas Compressors',
        'Gas Power Cycles',
        'Reheat',
        'Thermal Efficiency Concepts',
        'Combustion in SI & CI Engines',
        'Abnormal Combustion (Knocking & Detonation)',
        'Carburettor, Port Fuel Injection & Direct Injection',
        'Ignition, Lubrication & Cooling Systems',
        'Engine Emissions & Emission Control',
        'Advanced IC Engine Concepts'
      ],
      nonTechnicalCoverage: 'Reasoning: Direction, Blood Relation, Ranking',
      nonTechnicalSubject: 'Reasoning & Data Interpretation',
      mockTestType: 'Technical Mock Test',
    ),
    const RevisionPlanDay(
      dayNumber: 4,
      dateStr: '2026-11-25',
      displayDate: '25 Nov (બુધવાર)',
      technicalCoverage: 'I.C. Engines (Topics 38–44), RAC (Topics 45–48)',
      technicalTopics: [
        'Excavators, Dumpers, Draggers, Cranes & Drilling Rigs (D.R. & D.T.H.)',
        'Combustion Stages & Combustion Chambers',
        'Fuel Supply Systems in SI & CI Engines',
        'Common Rail Direct Injection (CRDI)',
        'Testing & Performance of IC Engines',
        'Air-Standard Otto, Diesel & Dual Cycles',
        'Heavy Earth Movers & Construction Equipment',
        'Vapor Refrigeration Cycles',
        'Heat Pump Cycles',
        'Psychrometric Chart',
        'Refrigeration Effect & COP'
      ],
      nonTechnicalCoverage: 'Quant: Profit-Loss, SI-CI, Number System',
      nonTechnicalSubject: 'Quantitative Aptitude',
      mockTestType: 'Full-Length Mock Test',
    ),
    const RevisionPlanDay(
      dayNumber: 5,
      dateStr: '2026-11-26',
      displayDate: '26 Nov (ગુરુવાર)',
      technicalCoverage: 'RAC (Topics 49–52), Engineering Mechanics (Topics 53–60)',
      technicalTopics: [
        'Gas Refrigeration Cycles',
        'Properties of Moist Air',
        'Basic Psychrometric Processes',
        'Air Conditioning Fundamentals',
        'Free-Body Diagrams & Equilibrium',
        'Virtual Work',
        'Dynamics of Particles',
        'Impulse & Linear/Angular Momentum',
        'Trusses & Frames',
        'Kinematics of Particles',
        'Plane Motion of Rigid Bodies',
        'Energy Formulations & Collisions'
      ],
      nonTechnicalCoverage: 'Constitution: Preamble, Fundamental Rights, DPSP',
      nonTechnicalSubject: 'Constitution of India',
      mockTestType: 'Technical Mock Test',
    ),
    const RevisionPlanDay(
      dayNumber: 6,
      dateStr: '2026-11-27',
      displayDate: '27 Nov (શુક્રવાર)',
      technicalCoverage: 'Mechanics of Materials (SOM) (Topics 61–72)',
      technicalTopics: [
        'Stress & Strain',
        "Mohr's Circle for Plane Stress",
        'Thin Cylinders',
        'Bending & Shear Stresses',
        'Torsion of Circular Shafts',
        'Energy Methods',
        "Elastic Constants & Poisson's Ratio",
        "Mohr's Circle for Plane Strain",
        'Shear Force & Bending Moment Diagrams',
        'Deflection of Beams',
        "Euler's Theory of Columns",
        'UTM, Hardness & Impact Testing'
      ],
      nonTechnicalCoverage: 'Quant: Time-Work, Speed-Distance, Mensuration',
      nonTechnicalSubject: 'Quantitative Aptitude',
      mockTestType: 'Non-Technical Mock Test',
    ),
    const RevisionPlanDay(
      dayNumber: 7,
      dateStr: '2026-11-28',
      displayDate: '28 Nov (શનિવાર)',
      technicalCoverage: 'Kinematics & Theory of Machines (TOM) (Topics 73–85)',
      technicalTopics: [
        'Classification of Mechanisms',
        'Degree of Freedom & Mobility',
        'Universal Joint & Rocker Mechanisms',
        'Dynamic Analysis of Linkages',
        'Gears & Gear Trains',
        'Balancing of Reciprocating & Rotating Masses',
        'Basic Kinematic Concepts & Definitions',
        "Grashof's Law",
        'Displacement, Velocity & Acceleration Analysis',
        'Cams',
        'Flywheels & Governors',
        'Gyroscope',
        'Design of Machine Elements'
      ],
      nonTechnicalCoverage: 'Reasoning: Syllogism, Venn Diagram, Clock, Calendar',
      nonTechnicalSubject: 'Reasoning & Data Interpretation',
      mockTestType: 'Technical Mock Test',
    ),
    const RevisionPlanDay(
      dayNumber: 8,
      dateStr: '2026-11-29',
      displayDate: '29 Nov (રવિવાર)',
      technicalCoverage: 'Engineering Materials (Topics 86–98)',
      technicalTopics: [
        'Structure & Properties of Engineering Materials',
        'Metallurgical Heat Treatment & Transformations',
        "Young's Modulus & Generalized Hooke's Law",
        'Hardness Testing (Rockwell, Brinell & Vickers)',
        'Static Failure Theories',
        'Maximum Normal Stress, Mohr-Coulomb & Modified Mohr-Coulomb Theories',
        'Introduction to Non-Destructive Testing (NDT)',
        'Phase Diagrams & Phase Transformations',
        'Stress-Strain Behaviour of Engineering Materials',
        'Yield Strength, Ductility, Resilience, Toughness & Elastic Recovery',
        'Relationship Between Hardness & Material Strength',
        'Ductile & Brittle Failure Mechanisms',
        'Fracture Mechanics'
      ],
      nonTechnicalCoverage: 'Current Affairs: Gujarat, National & International',
      nonTechnicalSubject: 'Current Affairs',
      mockTestType: 'Full-Length Mock Test',
    ),
    const RevisionPlanDay(
      dayNumber: 9,
      dateStr: '2026-11-30',
      displayDate: '30 Nov (સોમવાર)',
      technicalCoverage: 'Manufacturing Processes (Topics 99–107)',
      technicalTopics: [
        'Metal Casting Processes',
        'Solidification, Cooling, Riser & Gating Systems',
        'Forging, Rolling, Extrusion & Drawing',
        'Powder Metallurgy',
        'Industrial Heat Treatment & Surface Hardening',
        'Non-Ferrous Materials & Super Alloys',
        'Electrical, Electrochemical & Thermal Machining',
        'Pattern, Mould & Core Design',
        'Hot & Cold Metal Working Processes'
      ],
      nonTechnicalCoverage: 'Quant: Algebra, Geometry, Data Interpretation (DI)',
      nonTechnicalSubject: 'Quantitative Aptitude',
      mockTestType: 'Technical Mock Test',
    ),
    const RevisionPlanDay(
      dayNumber: 10,
      dateStr: '2026-12-01',
      displayDate: '01 Dec (મંગળવાર)',
      technicalCoverage: 'Manufacturing (Topics 108–114), Metrology (Topics 115–120)',
      technicalTopics: [
        'Sheet Metal Forming Processes',
        'Welding, Brazing, Soldering & Adhesive Bonding',
        'Ferrous Materials & Steel Alloys',
        'Unconventional Machining Processes',
        'Machine Tools & Metal Cutting Operations',
        'Industrial Pumps & Pumping Fundamentals',
        'Spillways & Spillway Crest Gates',
        'Limits, Fits & Tolerances',
        'Comparators',
        'Interferometry',
        'Alignment & Testing Methods',
        'Surface Finish Concepts',
        'Inspection Practices'
      ],
      nonTechnicalCoverage: 'Constitution: Parliament, President, Judiciary, Bodies',
      nonTechnicalSubject: 'Constitution of India',
      mockTestType: 'Non-Technical Mock Test',
    ),
    const RevisionPlanDay(
      dayNumber: 11,
      dateStr: '2026-12-02',
      displayDate: '02 Dec (બુધવાર)',
      technicalCoverage: 'Metrology (Topics 121–127), CIM (Topics 128–139)',
      technicalTopics: [
        'Linear & Angular Measurements',
        'Gauge Design',
        'Form & Finish Measurement',
        'Tolerance Analysis in Assembly',
        'Measurement Standards',
        'Accuracy & Precision',
        'Quality Control & Statistical Quality Control',
        'Basic CAD/CAM Concepts',
        'NC Technology',
        'Part Programming',
        'Flexible Manufacturing Concepts',
        'Automation in Manufacturing',
        'Digital Manufacturing Basics',
        'CAD/CAM Integration Tools',
        'CNC Technology',
        'Machine Tool Automation',
        'Computer-Based Production Control',
        'Production Planning Support',
        'Industrial Integration'
      ],
      nonTechnicalCoverage: 'Reasoning + Quant Mixed Practice',
      nonTechnicalSubject: 'Quantitative Aptitude',
      mockTestType: 'Full-Length Mock Test',
    ),
    const RevisionPlanDay(
      dayNumber: 12,
      dateStr: '2026-12-03',
      displayDate: '03 Dec (ગુરુવાર)',
      technicalCoverage: 'Operations Research (Topics 140–152), Current Trends (Topics 153–165)',
      technicalTopics: [
        'Linear Programming',
        'Transportation Model',
        'Network Flow Models',
        'PERT',
        'Optimization Concepts',
        'Resource Allocation',
        'Simplex Method',
        'Assignment Model',
        'Queuing Models',
        'CPM',
        'Decision-Making Tools',
        'Project Planning',
        'Industrial Engineering & Production Planning (PPC)',
        'Thermodynamics & Power Updates',
        'IC Engine Advancements',
        'Materials & Composites',
        'Metrology & Inspection',
        'Industrial Optimization',
        'Sustainable Engineering',
        'Fluid Mechanics & Pumping Trends',
        'Refrigeration & HVAC Trends',
        'Advanced Manufacturing',
        'CIM & Smart Factory',
        'Predictive Maintenance',
        'Exam-Useful Emerging Concepts',
        'Plant Maintenance & Industrial Safety'
      ],
      nonTechnicalCoverage: 'Current Affairs + General Knowledge',
      nonTechnicalSubject: 'Current Affairs',
      mockTestType: 'Full-Length Mock Test',
    ),
    const RevisionPlanDay(
      dayNumber: 13,
      dateStr: '2026-12-04',
      displayDate: '04 Dec (શુક્રવાર)',
      technicalCoverage: 'Thermodynamics થી Eng. Mechanics સુધી Quick Revision',
      technicalTopics: [
        'Thermodynamics',
        'Fluid Mechanics',
        'Power Engineering',
        'I.C. Engines',
        'Refrigeration & Air Conditioning',
        'Engineering Mechanics'
      ],
      nonTechnicalCoverage: 'Non-Tech Full Subject Revision',
      nonTechnicalSubject: 'Reasoning & Data Interpretation',
      mockTestType: 'Full-Length Mock Test',
    ),
    const RevisionPlanDay(
      dayNumber: 14,
      dateStr: '2026-12-05',
      displayDate: '05 Dec (શનિવાર)',
      technicalCoverage: 'SOM, TOM, Materials, Manufacturing, Metrology Quick Revision',
      technicalTopics: [
        'Mechanics of Materials',
        'Kinematics & Theory of Machines',
        'Engineering Materials',
        'Manufacturing Processes',
        'Metrology & Inspection',
        'Computer Integrated Manufacturing',
        'Operations Research'
      ],
      nonTechnicalCoverage: 'Non-Tech Weak Topics + PYQ Practice',
      nonTechnicalSubject: 'Quantitative Aptitude',
      mockTestType: 'Full-Length Mock Test',
    ),
    const RevisionPlanDay(
      dayNumber: 15,
      dateStr: '2026-12-06',
      displayDate: '06 Dec (રવિવાર)',
      technicalCoverage: 'Formula, Thermodynamic Cycles, Diagrams, Important Concepts',
      technicalTopics: [
        'Thermodynamics',
        'Fluid Mechanics',
        'Power Engineering',
        'I.C. Engines',
        'Refrigeration & Air Conditioning',
        'Engineering Mechanics',
        'Mechanics of Materials',
        'Kinematics & Theory of Machines',
        'Engineering Materials',
        'Manufacturing Processes',
        'Metrology & Inspection',
        'Computer Integrated Manufacturing',
        'Operations Research',
        'Current Trends & Recent Advancements'
      ],
      nonTechnicalCoverage: 'Constitution, Reasoning, Quant, Current Affairs Quick Revision',
      nonTechnicalSubject: 'Constitution of India',
      mockTestType: 'Final Light Practice Mock',
    ),
  ];

  static const List<String> dailyChecklistItems = [
    'Technical Theory Revision પૂર્ણ (2 કલાક)',
    'Technical Numerical અને 50 MCQ સોલ્વ કર્યા (1.5 કલાક)',
    'Non-Technical Revision પૂર્ણ (1.5 કલાક)',
    'Non-Technical 30 MCQ સોલ્વ કર્યા (1 કલાક)',
    '20 જૂના અગાઉના ખોટા પડેલા પ્રશ્નો ફરી ઉકેલ્યા (30 મિનિટ)',
    'Daily Mock Test પૂર્ણ (1 કલાક)',
    'Mock Analysis અને Error Notebook અપડેટ (1 કલાક)',
    'આવતીકાલના Topics તૈયાર કરી રાખ્યા',
  ];

  static String getTodayDateKey() {
    final now = DateTime.now();
    return "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
  }

  static Future<Map<int, bool>> loadDailyChecklist(String dateKey) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_checklistPrefix$dateKey');
    if (raw != null && raw.isNotEmpty) {
      try {
        final Map<String, dynamic> decoded = jsonDecode(raw);
        final Map<int, bool> result = {};
        decoded.forEach((k, v) {
          result[int.parse(k)] = v == true;
        });
        return result;
      } catch (e) {
        debugPrint('Error loading checklist: $e');
      }
    }
    return {};
  }

  static Future<void> saveDailyChecklist(String dateKey, Map<int, bool> checklist) async {
    final prefs = await SharedPreferences.getInstance();
    final Map<String, bool> stringKeyMap = {};
    checklist.forEach((k, v) {
      stringKeyMap[k.toString()] = v;
    });
    await prefs.setString('$_checklistPrefix$dateKey', jsonEncode(stringKeyMap));
  }

  static Future<Set<int>> loadCompletedDays() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_completedDaysKey) ?? [];
    return raw.map((e) => int.tryParse(e)).whereType<int>().toSet();
  }

  static Future<void> toggleCompletedDay(int dayNumber) async {
    final prefs = await SharedPreferences.getInstance();
    final completed = await loadCompletedDays();
    if (completed.contains(dayNumber)) {
      completed.remove(dayNumber);
    } else {
      completed.add(dayNumber);
    }
    await prefs.setStringList(_completedDaysKey, completed.map((e) => e.toString()).toList());
  }
}
