import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Cross Check and Re-classify MCQs to exact matching topics across all 14 subjects', () {
    final Map<String, String> subjectToFile = {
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

    final Map<String, List<Map<String, dynamic>>> allQuestionsByFile = {};
    int totalLoaded = 0;

    for (final fileName in subjectToFile.values) {
      final file = File('assets/questions/$fileName');
      if (!file.existsSync()) continue;
      final list = (jsonDecode(file.readAsStringSync()) as List)
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
      allQuestionsByFile[fileName] = list;
      totalLoaded += list.length;
    }

    print('Total Loaded Questions for Cross-Checking: $totalLoaded');

    int movedCount = 0;

    // Helper matcher
    bool matches(String text, List<String> keywords) {
      final l = text.toLowerCase();
      return keywords.any((kw) => l.contains(kw.toLowerCase()));
    }

    // Process every question in every file
    allQuestionsByFile.forEach((fileName, qList) {
      for (var q in qList) {
        final qText = '${q['question']} ${q['gujaratiQuestion']} ${q['explanation']}';
        String currentSubj = (q['subject'] as String? ?? '').trim();
        String currentTopic = (q['subTopic'] as String? ?? '').trim();

        String targetSubj = currentSubj;
        String targetTopic = currentTopic;

        // 1. IC Engines detection
        if (matches(qText, ['spark plug', 'carburettor', 'carburetor', 'knocking', 'detonation', 'si engine', 'ci engine', 'cetane number', 'octane number', 'crdi', 'four stroke', 'two stroke', 'scavenging', 'piston rings', 'connecting rod', 'crankshaft', 'excavator', 'dumper', 'drilling rig', 'construction equipment'])) {
          targetSubj = 'I.C. Engines';
          if (matches(qText, ['knocking', 'detonation', 'pre-ignition'])) {
            targetTopic = 'Abnormal Combustion (Knocking & Detonation)';
          } else if (matches(qText, ['carburettor', 'carburetor', 'injector', 'fuel pump'])) {
            targetTopic = 'Carburettor, Port Fuel Injection & Direct Injection';
          } else if (matches(qText, ['crdi'])) {
            targetTopic = 'Common Rail Direct Injection (CRDI)';
          } else if (matches(qText, ['emission', 'catalytic converter', 'bs6', 'egr'])) {
            targetTopic = 'Engine Emissions & Emission Control';
          } else if (matches(qText, ['excavator', 'dumper', 'dragger', 'crane', 'drilling rig'])) {
            targetTopic = 'Excavators, Dumpers, Draggers, Cranes & Drilling Rigs (D.R. & D.T.H.)';
          } else if (matches(qText, ['ignition', 'lubrication', 'cooling', 'radiator', 'water jacket'])) {
            targetTopic = 'Ignition, Lubrication & Cooling Systems';
          } else if (matches(qText, ['testing', 'brake power', 'indicated power', 'morse test', 'dynamometer', 'heat balance'])) {
            targetTopic = 'Testing & Performance of IC Engines';
          } else {
            targetTopic = 'Combustion in SI & CI Engines';
          }
        }
        // 2. Refrigeration & Air Conditioning detection
        else if (matches(qText, ['refrigerant', 'cop', 'psychrometric', 'dry bulb', 'wet bulb', 'dew point', 'relative humidity', 'sensible heat', 'latent heat', 'vapor compression', 'vapor absorption', 'r-134a', 'r-22', 'r-12', 'ton of refrigeration'])) {
          targetSubj = 'Refrigeration & Air Conditioning';
          if (matches(qText, ['psychrometric', 'dry bulb', 'wet bulb', 'relative humidity'])) {
            targetTopic = 'Psychrometric Chart';
          } else if (matches(qText, ['cop', 'refrigeration effect', 'ton of refrigeration'])) {
            targetTopic = 'Refrigeration Effect & COP';
          } else if (matches(qText, ['heat pump'])) {
            targetTopic = 'Heat Pump Cycles';
          } else if (matches(qText, ['air conditioning', 'hvac'])) {
            targetTopic = 'Air Conditioning Fundamentals';
          } else {
            targetTopic = 'Vapor Refrigeration Cycles';
          }
        }
        // 3. Fluid Mechanics & Hydraulic Machines detection
        else if (matches(qText, ['viscosity', 'buoyancy', 'manometer', 'bernoulli', 'euler', 'pelton', 'francis', 'kaplan', 'boundary layer', 'reynolds number', 'venturimeter', 'orifice', 'pitot tube', 'head loss', 'darcy', 'chezy', 'centrifugal pump', 'reciprocating pump'])) {
          targetSubj = 'Fluid Mechanics';
          if (matches(qText, ['pelton', 'francis', 'kaplan', 'water turbine', 'velocity triangle'])) {
            targetTopic = 'Water Turbines, Heads, Efficiencies & Velocity Triangles';
          } else if (matches(qText, ['bernoulli', 'venturimeter', 'orifice', 'pitot'])) {
            targetTopic = 'Bernoulli\'s Equation & Dimensional Analysis';
          } else if (matches(qText, ['pipe', 'head loss', 'darcy', 'friction factor'])) {
            targetTopic = 'Flow Through Pipes & Head Losses';
          } else if (matches(qText, ['manometer', 'buoyancy', 'metacentric', 'floating'])) {
            targetTopic = 'Manometry, Buoyancy & Stability of Floating Bodies';
          } else if (matches(qText, ['viscosity', 'newton\'s law of viscosity', 'poise', 'stokes'])) {
            targetTopic = 'Definition of Fluid, Newton\'s Law of Viscosity';
          } else {
            targetTopic = 'Units, Dimensions & Fluid Properties';
          }
        }
        // 4. Manufacturing Processes & Materials
        else if (matches(qText, ['casting', 'mould', 'pattern', 'riser', 'gating', 'welding', 'brazing', 'soldering', 'forging', 'rolling', 'extrusion', 'powder metallurgy', 'blanking', 'punching', 'lathe', 'milling', 'shaper', 'planer', 'annealing', 'normalizing', 'tempering', 'nitriding', 'carburizing'])) {
          targetSubj = 'Manufacturing Processes';
          if (matches(qText, ['casting', 'core', 'mould'])) {
            targetTopic = 'Metal Casting Processes';
          } else if (matches(qText, ['riser', 'gating', 'sprue', 'chvorinov'])) {
            targetTopic = 'Solidification, Cooling, Riser & Gating Systems';
          } else if (matches(qText, ['welding', 'brazing', 'soldering', 'arc', 'tig', 'mig'])) {
            targetTopic = 'Welding, Brazing, Soldering & Adhesive Bonding';
          } else if (matches(qText, ['blanking', 'punching', 'sheet metal', 'piercing'])) {
            targetTopic = 'Sheet Metal Forming Processes';
          } else if (matches(qText, ['forging', 'rolling', 'extrusion', 'wire drawing'])) {
            targetTopic = 'Forging, Rolling, Extrusion & Drawing';
          } else if (matches(qText, ['powder metallurgy', 'sintering'])) {
            targetTopic = 'Powder Metallurgy';
          } else if (matches(qText, ['annealing', 'normalizing', 'tempering', 'nitriding', 'carburizing', 'hardening'])) {
            targetTopic = 'Industrial Heat Treatment & Surface Hardening';
          } else {
            targetTopic = 'Machine Tools & Metal Cutting Operations';
          }
        }
        // 5. Metrology & Inspection
        else if (matches(qText, ['limits', 'fits', 'tolerance', 'comparator', 'interferometry', 'micrometer', 'vernier', 'sine bar', 'gauge', 'feeler gauge', 'plug gauge', 'ring gauge', 'surface finish', 'roughness', 'sqc', 'control chart'])) {
          targetSubj = 'Metrology & Inspection';
          if (matches(qText, ['limits', 'fits', 'tolerance', 'clearance fit', 'interference fit', 'transition fit'])) {
            targetTopic = 'Limits, Fits & Tolerances';
          } else if (matches(qText, ['gauge', 'go and no go', 'plug gauge', 'ring gauge', 'feeler gauge'])) {
            targetTopic = 'Gauge Design';
          } else if (matches(qText, ['surface finish', 'roughness', 'ra value', 'profilometer'])) {
            targetTopic = 'Surface Finish Concepts';
          } else if (matches(qText, ['linear', 'angular', 'sine bar', 'vernier', 'micrometer', 'clinometer'])) {
            targetTopic = 'Linear & Angular Measurements';
          } else if (matches(qText, ['sqc', 'control chart', 'quality control'])) {
            targetTopic = 'Quality Control & Statistical Quality Control';
          } else {
            targetTopic = 'Inspection Practices';
          }
        }
        // 6. Operations Research / Industrial
        else if (matches(qText, ['linear programming', 'lpp', 'simplex', 'transportation model', 'assignment model', 'pert', 'cpm', 'queuing model', 'queue', 'critical path', 'slack', 'float'])) {
          targetSubj = 'Operations Research';
          if (matches(qText, ['pert'])) {
            targetTopic = 'PERT';
          } else if (matches(qText, ['cpm', 'critical path'])) {
            targetTopic = 'CPM';
          } else if (matches(qText, ['transportation'])) {
            targetTopic = 'Transportation Model';
          } else if (matches(qText, ['assignment'])) {
            targetTopic = 'Assignment Model';
          } else if (matches(qText, ['simplex'])) {
            targetTopic = 'Simplex Method';
          } else if (matches(qText, ['queuing', 'queue', 'm/m/1'])) {
            targetTopic = 'Queuing Models';
          } else {
            targetTopic = 'Linear Programming';
          }
        }
        // 7. CIM & CAD/CAM
        else if (matches(qText, ['cad', 'cam', 'cnc', 'dnc', 'g-code', 'm-code', 'part programming', 'fms', 'robotics', 'automation'])) {
          targetSubj = 'Computer Integrated Manufacturing';
          if (matches(qText, ['g-code', 'm-code', 'part programming'])) {
            targetTopic = 'Part Programming';
          } else if (matches(qText, ['cnc', 'dnc', 'nc'])) {
            targetTopic = 'CNC Technology';
          } else if (matches(qText, ['fms', 'flexible manufacturing'])) {
            targetTopic = 'Flexible Manufacturing Concepts';
          } else {
            targetTopic = 'Basic CAD/CAM Concepts';
          }
        }

        if (targetSubj != currentSubj || targetTopic != currentTopic) {
          q['subject'] = targetSubj;
          q['subTopic'] = targetTopic;
          movedCount++;
        }
      }
    });

    print('Re-classified and moved $movedCount questions to exact matching subjects and topics.');

    // Save questions back to their matching target files
    final Map<String, List<Map<String, dynamic>>> outputBuckets = {};
    subjectToFile.values.forEach((f) => outputBuckets[f] = []);

    allQuestionsByFile.values.forEach((qList) {
      for (var q in qList) {
        final subj = (q['subject'] as String? ?? '').trim();
        final targetFile = subjectToFile[subj] ?? 'thermodynamics.json';
        outputBuckets[targetFile]?.add(q);
      }
    });

    outputBuckets.forEach((fileName, list) {
      final file = File('assets/questions/$fileName');
      file.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(list));
      print('Saved ${list.length} questions to $fileName');
    });
  });
}
