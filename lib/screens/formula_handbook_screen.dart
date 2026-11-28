import 'package:flutter/material.dart';

class FormulaHandbookScreen extends StatefulWidget {
  const FormulaHandbookScreen({super.key});

  @override
  State<FormulaHandbookScreen> createState() => _FormulaHandbookScreenState();
}

class _FormulaHandbookScreenState extends State<FormulaHandbookScreen> {
  String selectedSubject = 'All';
  String searchQuery = '';

  final List<Map<String, String>> formulas = [
    // Thermodynamics
    {
      'subject': 'Thermodynamics',
      'title': 'First Law of Thermodynamics',
      'formula': 'dQ = dU + dW',
      'gujarati': 'ઉષ્મા = આંતરિક ઊર્જામાં ફેરફાર + થતું કાર્ય',
      'unit': 'Joules (J) / kJ',
      'description': 'ઉર્જા સંરક્ષણનો નિયમ. એડિયાબેટિક માટે dQ = 0 => dW = -dU.'
    },
    {
      'subject': 'Thermodynamics',
      'title': 'Carnot Cycle Efficiency',
      'formula': 'η = 1 - (T₂ / T₁)',
      'gujarati': 'કાર્નોટ કાર્યક્ષમતા = 1 - (સિંક તાપમાન / સોર્સ તાપમાન)',
      'unit': 'Percentage (%)',
      'description': 'T₁ અને T₂ પરમ તાપમાન (Kelvin) માં હોવા જરૂરી છે.'
    },
    // Fluid Mechanics
    {
      'subject': 'Fluid Mechanics',
      'title': 'Continuity Equation (Incompressible 1D)',
      'formula': 'A₁ · V₁ = A₂ · V₂ = Q (Discharge)',
      'gujarati': 'ડિસ્ચાર્જ = ક્ષેત્રફળ × વેગ = અચળ',
      'unit': 'm³/s or Litres/sec',
      'description': 'દળ સંરક્ષણ સિદ્ધાંત પર આધારિત.'
    },
    {
      'subject': 'Fluid Mechanics',
      'title': 'Darcy-Weisbach Pipe Friction Loss',
      'formula': 'h_f = (4 · f · L · v²) / (2 · g · d)',
      'gujarati': 'હેડ લોસ = (4 × ફ્રિક્શન ફેક્ટર × લંબાઈ × વેગ²) / (2g × વ્યાસ)',
      'unit': 'Meters of Head (m)',
      'description': 'લાંબી પાઇપમાં ફ્રિક્શનના કારણે થતો મુખ્ય હેડ લોસ (Major Loss).'
    },
    // SOM
    {
      'subject': 'Mechanics of Materials',
      'title': 'Torsion Formula for Shafts',
      'formula': 'T / J = τ / R = (G · θ) / L',
      'gujarati': 'ટોર્ક / પોલર મોમેન્ટ = શીયર સ્ટ્રેસ / ત્રિજ્યા = (G × ખૂણો) / લંબાઈ',
      'unit': 'N·m / Pascal (Pa)',
      'description': 'સોલિડ શાફ્ટ માટે J = (π/32)·D⁴, શીયર સ્ટ્રેસ τ_max = (16·T) / (π·D³).'
    },
    {
      'subject': 'Mechanics of Materials',
      'title': 'Elastic Modulus Relationship',
      'formula': 'E = 2·G·(1 + ν) = 3·K·(1 - 2ν)',
      'gujarati': 'E = 2G(1+ν) અને E = 3K(1-2ν)',
      'unit': 'GPa / N/mm²',
      'description': 'E = Youngs Modulus, G = Shear Modulus, K = Bulk Modulus, ν = Poissons Ratio.'
    },
    {
      'subject': 'Mechanics of Materials',
      'title': 'Euler Crippling Load for Column',
      'formula': 'P_e = (π² · E · I) / L_e²',
      'gujarati': 'યુલર બકલિંગ લોડ = (π² × E × I) / (ઈફેક્ટિવ લંબાઈ²)',
      'unit': 'Kilo-Newtons (kN)',
      'description': 'Hinged-Hinged માટે L_e = L, Fixed-Free માટે L_e = 2L, Fixed-Fixed માટે L_e = L/2.'
    },
    // IC Engines
    {
      'subject': 'I.C. Engines',
      'title': 'Air Standard Otto Cycle Efficiency',
      'formula': 'η_Otto = 1 - (1 / r^(γ - 1))',
      'gujarati': 'ઓટો સાયકલ ઈફિશિયન્સી = 1 - (1 / r^(γ - 1))',
      'unit': 'Percentage (%)',
      'description': 'r = કોમ્પ્રેસર રેશિયો, γ = 1.4 (હવા માટે).'
    },
    // Manufacturing
    {
      'subject': 'Manufacturing Processes',
      'title': "Chvorinov's Solidification Rule",
      'formula': 't = K · (V / A)²',
      'gujarati': 'ઘનીકરણ સમય = K × (કદ / પૃષ્ઠફળ)²',
      'unit': 'Minutes / Seconds',
      'description': 'રાઇઝર અને કાસ્ટિંગ મોલ્ડના ઘનીકરણ સમયની સરખામણી માટે.'
    },
    {
      'subject': 'Manufacturing Processes',
      'title': 'Taylor Tool Life Equation',
      'formula': 'V · T^n = C',
      'gujarati': 'કટિંગ વેગ × (ટૂલ આયુષ્ય)^n = અચળ',
      'unit': 'V (m/min), T (Minutes)',
      'description': 'n = ટૂલ મટીરીયલ એક્સપોનન્ટ (HSS: 0.1-0.2, Carbide: 0.2-0.4, Ceramic: 0.5-0.7).'
    },
    // TOM
    {
      'subject': 'Kinematics & Theory of Machines',
      'title': 'Kutzbach Mobility Criterion',
      'formula': 'F = 3 · (n - 1) - 2·j - h',
      'gujarati': 'ડીગ્રી ઓફ ફ્રીડમ = 3(n - 1) - 2j - h',
      'unit': 'Degrees of Freedom',
      'description': 'n = લિન્કની સંખ્યા, j = લોઅર પેર્સ (જોઇન્ટ્સ), h = હાયર પેર્સ.'
    },
    // OR
    {
      'subject': 'Operations Research',
      'title': 'PERT Expected Activity Time',
      'formula': 't_e = (t_o + 4·t_m + t_p) / 6',
      'gujarati': 'એક્સ્પેક્ટેડ સમય = (ઓપ્ટિમિસ્ટિક + 4×મોસ્ટ લાઇકલી + પેસિબલિસ્ટિક) / 6',
      'unit': 'Days / Hours',
      'description': 'Standard Deviation σ = (t_p - t_o) / 6, Variance = σ².'
    }
  ];

  @override
  Widget build(BuildContext context) {
    final subjects = ['All', 'Thermodynamics', 'Fluid Mechanics', 'Mechanics of Materials', 'I.C. Engines', 'Manufacturing Processes', 'Kinematics & Theory of Machines', 'Operations Research'];

    final filtered = formulas.where((item) {
      final matchesSubject = selectedSubject == 'All' || item['subject'] == selectedSubject;
      final matchesSearch = item['title']!.toLowerCase().contains(searchQuery.toLowerCase()) ||
          item['formula']!.toLowerCase().contains(searchQuery.toLowerCase()) ||
          item['gujarati']!.contains(searchQuery);
      return matchesSubject && matchesSearch;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('💡 Quick Formula Handbook'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            color: Colors.indigo.shade50,
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                TextField(
                  onChanged: (val) => setState(() => searchQuery = val),
                  decoration: InputDecoration(
                    hintText: 'સૂત્ર અથવા વિષય શોધો (Search Formula)...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: subjects.length,
                    separatorBuilder: (context, index) => const SizedBox(width: 8),
                    itemBuilder: (context, i) {
                      final s = subjects[i];
                      final isSel = selectedSubject == s;
                      return ChoiceChip(
                        label: Text(s),
                        selected: isSel,
                        selectedColor: Colors.indigo,
                        labelStyle: TextStyle(color: isSel ? Colors.white : Colors.black87, fontSize: 12),
                        onSelected: (val) => setState(() => selectedSubject = s),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text('કોઈ સૂત્ર મળ્યું નથી.'))
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: filtered.length,
                    itemBuilder: (context, idx) {
                      final item = filtered[idx];
                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: Colors.indigo.shade100),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: Chip(
                                      label: Text(
                                        item['subject']!,
                                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.indigo),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      backgroundColor: Colors.indigo.shade50,
                                      visualDensity: VisualDensity.compact,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      'Unit: ${item['unit']}',
                                      style: TextStyle(fontSize: 11, color: Colors.grey.shade700, fontWeight: FontWeight.w600),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                item['title']!,
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade900,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  item['formula']!,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.amberAccent,
                                    fontFamily: 'monospace',
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '📘 ${item['gujarati']}',
                                style: TextStyle(fontSize: 13, color: Colors.indigo.shade900, fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item['description']!,
                                style: TextStyle(fontSize: 12, color: Colors.grey.shade800),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
