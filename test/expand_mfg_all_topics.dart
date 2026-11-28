import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Add Gujarati MCQs to cover all topics in Manufacturing Processes', () {
    final file = File('assets/questions/manufacturing_processes.json');
    final List<Map<String, dynamic>> questions = (jsonDecode(file.readAsStringSync()) as List)
        .map((e) => Map<String, dynamic>.from(e))
        .toList();

    void addMCQ(String topic, String qEng, String qGuj, List<String> opts, int correct, String exp) {
      questions.add({
        'id': 100000 + questions.length + 1,
        'subject': 'Manufacturing Processes',
        'subTopic': topic,
        'question': qEng,
        'gujaratiQuestion': qGuj,
        'options': opts,
        'correctAnswer': correct,
        'correctAnswers': [correct],
        'isMSQ': false,
        'explanation': exp,
        'isVerified': true,
      });
    }

    // 3. Forging, Rolling, Extrusion & Drawing
    addMCQ(
      'Forging, Rolling, Extrusion & Drawing',
      'In hot rolling process, the angle of nip is dependent on:',
      'હોટ રોલિંગ પ્રક્રિયામાં એન્ગલ ઓફ નિપ (Angle of Nip) શેના પર આધારિત છે?',
      ['Coefficient of friction between rolls and stock (ફ્રિક્શન કોએફિશિયન્ટ)', 'Speed of roll only', 'Temperature of rolls only', 'Length of roll'],
      0,
      'Angle of Nip: tan(a) <= mu. ફ્રિક્શન કોએફિશિયન્ટ mu પર આધાર રાખે છે. જો tan(a) > mu હોય તો રોલ્સ ધાતુને ખેંચી શકશે નહીં.',
    );
    addMCQ(
      'Forging, Rolling, Extrusion & Drawing',
      'Which extrusion process is commonly used for manufacturing collapsible toothpaste tubes?',
      'કોલેપ્સિબલ પણ નરમ પેસ્ટર ટ્યુબ (ટૂથપેસ્ટ ટ્યુબ) બનાવવા માટે કઈ એક્સટ્રુઝન પ્રક્રિયા વપરાય છે?',
      ['Impact Extrusion (ઇમ્પેક્ટ એક્સટ્રુઝન)', 'Direct Extrusion', 'Indirect Extrusion', 'Hydrostatic Extrusion'],
      0,
      'ઇમ્પેક્ટ એક્સટ્રુઝન (Impact Extrusion) નો ઉપયોગ એલ્યુમિનિયમ કે લીડના પાતળા પાત્રો અને ટૂથપેસ્ટ ટ્યુબ બનાવવા થાય છે.',
    );
    addMCQ(
      'Forging, Rolling, Extrusion & Drawing',
      'In wire drawing, the percentage reduction in area per pass is limited by:',
      'વાયર ડ્રોઇંગમાં એક પાસ દીઠ ક્ષેત્રફળનો મહત્તમ ઘટાડો (%) શેનાથી મર્યાદિત થાય છે?',
      ['Tensile strength of drawn wire (વાયરની ટેન્સાઇલ ક્ષમતા)', 'Length of die', 'Compressive strength of die', 'Weight of wire'],
      0,
      'જો વિસ્તારમાં ઘટાડો ખૂબ વધારે હોય તો ડાઇમાંથી બહાર નીકળતી વખતે વાયર ટેન્સાઇલ સ્ટ્રેસ સહન કરી ન શકવાથી તૂટી જાય છે (ideal max limit ~63%).',
    );
    addMCQ(
      'Forging, Rolling, Extrusion & Drawing',
      'Flash in drop forging acts to:',
      'ડ્રોપ ફોર્જિંગમાં ફ્લેશ (Flash) નો મુખ્ય ઉપયોગ શું છે?',
      ['Restricting excess metal flow and ensuring die cavity filling', 'Cooling the die', 'Reducing load on press', 'Improving grain size'],
      0,
      'ફ્લેશ ગેપમાં ધાતુ ઝડપથી ઠંડી થઈ અવરોધ ઊભો કરે છે, જેથી દબાણ વધીને ડાઇની બારીક પોલાણ (cavity) સંપૂર્ણ ભરાઈ જાય છે.',
    );

    // 4. Powder Metallurgy
    addMCQ(
      'Powder Metallurgy',
      'Sintering process in Powder Metallurgy is carried out at a temperature:',
      'પાવડર મેટલર્જીમાં સિંટરિંગ (Sintering) પ્રક્રિયા કયા તાપમાને કરવામાં આવે છે?',
      ['Below the melting point of major metal constituent (પીગળવાના તાપમાનથી નીચે)', 'Above the melting point of major metal constituent', 'At room temperature', 'At boiling point'],
      0,
      'સિંટરિંગ મુખ્ય ધાતુના ગલનબિંદુના આશરે 70-80% તાપમાને (પીગળવાના તાપમાનથી નીચે) અણુ પ્રસરણ (atomic diffusion) દ્વારા કણોને જોડવા કરવામાં આવે છે.',
    );
    addMCQ(
      'Powder Metallurgy',
      'Self-lubricating bearings are produced by which manufacturing method?',
      'સેલ્ફ-લુબ્રિકેટિંગ બેરિંગ્સ (Self-lubricating bearings) કઈ ઉત્પાદન પદ્ધતિ દ્વારા બનાવવામાં આવે છે?',
      ['Powder Metallurgy (પાવડર મેટલર્જી)', 'Sand Casting', 'Investment Casting', 'Drop Forging'],
      0,
      'પાવડર મેટલર્જીથી બનેલા છિદ્રાળુ (porous) ભાગોમાં તેલ ભરીને ઓઇલ-ઇમ્પ્રેગ્નેટેડ સેલ્ફ-લુબ્રિકેટિંગ બેરિંગ્સ બનાવવામાં આવે છે.',
    );
    addMCQ(
      'Powder Metallurgy',
      'Which process is used for blending metallic powders uniformly?',
      'ધાતુના પાવડરને સમાન રીતે મિશ્રિત (blending) કરવા માટે કઈ પ્રક્રિયા વપરાય છે?',
      ['Atomization and Ball Milling (બોલ મિલિંગ)', 'Sintering', 'Compacting', 'Forging'],
      0,
      'મિશ્રણ માટે બોલ મિલિંગ (Ball milling) અથવા ડબલ કોન બ્લેન્ડરનો ઉપયોગ થાય છે.',
    );

    // 5. Industrial Heat Treatment & Surface Hardening
    addMCQ(
      'Industrial Heat Treatment & Surface Hardening',
      'Full annealing of medium carbon steel involves heating above Upper Critical Temperature followed by:',
      'મીડિયમ કાર્બન સ્ટીલનું ફૂલ એનિલીંગ (Full Annealing) કર્યા પછી ઠંડુ ક્યાં કરવામાં આવે છે?',
      ['Slow cooling inside the furnace (ભઠ્ઠીમાં જ ધીમેથી ઠંડુ કરવું)', 'Fast cooling in water', 'Cooling in still air', 'Quenching in oil'],
      0,
      'એનિલીંગમાં સ્ટીલને ભઠ્ઠીમાં જ ખૂબ જ ધીમેથી ઠંડુ કરવામાં આવે છે જેથી સોફ્ટ અને ડક્ટાઇલ સ્ટ્રક્ચર (coarse pearlite) મળે.',
    );
    addMCQ(
      'Industrial Heat Treatment & Surface Hardening',
      'Normalizing process produces which type of microstructure compared to annealing?',
      'નોર્માલાઇઝિંગ (Normalizing) પ્રક્રિયા એનિલીંગની સરખામણીએ કેવું માઇક્રોસ્ટ્રક્ચર આપે છે?',
      ['Finer pearlite grain structure (વધુ બારીક પર્લાઇટ ગ્રેઇન)', 'Coarse grain structure', 'Martensitic structure', 'Austenitic structure'],
      0,
      'નોર્માલાઇઝિંગમાં હવામા ઠંડુ કરવાથી એનિલીંગ કરતા ઝડપી ઠંડક મળે છે, જેથી બારીક (fine) ગ્રેઇન અને વધુ તાકાત મળે છે.',
    );
    addMCQ(
      'Industrial Heat Treatment & Surface Hardening',
      'Tempering of hardened steel is primarily done to:',
      'હાર્ડન કરેલા સ્ટીલનું ટેમ્પરિંગ (Tempering) મુખ્યત્વે શેના માટે કરવામાં આવે છે?',
      ['Reduce brittleness and relieve internal stresses (બ્રિટલનેસ ઘટાડવા)', 'Increase hardness to maximum', 'Increase carbon content', 'Produce coarse pearlite'],
      0,
      'માર્ટેનસાઇટ હાર્ડનિંગ પછી સ્ટીલ ખૂબ જ બ્રિટલ હોય છે. ટેમ્પરિંગથી બ્રિટલનેસ ઘટે છે અને ટફનેસ (Toughness) વધે છે.',
    );
    addMCQ(
      'Industrial Heat Treatment & Surface Hardening',
      'Which surface hardening process diffuses nitrogen into the outer surface of steel?',
      'કઈ સરફેસ હાર્ડનિંગ પ્રક્રિયામાં સ્ટીલની સપાટીમાં નાઇટ્રોજન (Nitrogen) દાખલ કરવામાં આવે છે?',
      ['Nitriding (નાઇટ્રાઇડિંગ)', 'Carburizing', 'Cyaniding', 'Flame hardening'],
      0,
      'નાઇટ્રાઇડિંગમાં એમોનિયા (NH3) વાયુના વાતાવરણમાં 500-550°C તાપમાને નાઇટ્રોજન સ્ટીલની સપાટી પર ડિફ્યુઝ થઈ ખૂબ જ સખત નાઇટ્રાઇડ્સ બનાવે છે.',
    );

    // 6. Sheet Metal Forming Processes
    addMCQ(
      'Sheet Metal Forming Processes',
      'In a blanking operation, clearance is provided on:',
      'બ્લેન્કિંગ ઓપરેશન (Blanking operation) માં ક્લિયરન્સ ક્યાં આપવામાં આવે છે?',
      ['Punch size (પંચની સાઇઝ પર)', 'Die size', 'Both Punch and Die equally', 'Neither Punch nor Die'],
      0,
      'બ્લેન્કિંગમાં નીકળતો ટુકડો (blank) ઉપયોગી હોવાથી ડાઇની સાઇઝ બ્લેન્ક જેવડી રખાય છે અને ક્લિયરન્સ પંચમાંથી બાદ કરાય છે (Punch = Blank size - 2c).',
    );
    addMCQ(
      'Sheet Metal Forming Processes',
      'In a piercing/punching operation, clearance is provided on:',
      'પંચિંગ/પિયર્સિંગ (Punching operation) માં ક્લિયરન્સ ક્યાં આપવામાં આવે છે?',
      ['Die size (ડાઇની સાઇઝ પર)', 'Punch size', 'Both Punch and Die', 'Neither'],
      0,
      'પંચિંગમાં પાડો પડેલો હોલ ઉપયોગી હોવાથી પંચની સાઇઝ હોલ જેટલી જ રખાય છે અને ક્લિયરન્સ ડાઇમાં ઉમેરાય છે (Die = Hole size + 2c).',
    );
    addMCQ(
      'Sheet Metal Forming Processes',
      'Springback in sheet metal bending depends on:',
      'શીટ મેટલ બેન્ડિંગમાં સ્પ્રિંગબેક (Springback) શેના પર આધાર રાખે છે?',
      ['Ratio of elastic recovery to total deformation (Modulus of Elasticity & Yield Strength)', 'Die length only', 'Lubricant viscosity', 'Punch color'],
      0,
      'સ્પ્રિંગબેક એ પરિમાણીય ફેરફાર છે જે સ્થિતિસ્થાપક રિકવરી (Elastic recovery) ના લીધે થાય છે. યીલ્ડ સ્ટ્રેન્થ વધુ અને E ઓછું હોય ત્યારે સ્પ્રિંગબેક વધે છે.',
    );

    // Save expanded list
    file.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(questions));
    print('Updated questions in Manufacturing Processes: ${questions.length}');
  });
}
