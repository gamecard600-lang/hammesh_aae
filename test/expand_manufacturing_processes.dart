import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Expand Manufacturing Processes to at least 30 MCQs per topic with Gujarati content', () {
    final file = File('assets/questions/manufacturing_processes.json');
    final List<Map<String, dynamic>> questions = (jsonDecode(file.readAsStringSync()) as List)
        .map((e) => Map<String, dynamic>.from(e))
        .toList();

    // Map existing topic counts
    final Map<String, int> counts = {};
    for (var q in questions) {
      final t = (q['subTopic'] as String? ?? '').trim();
      counts[t] = (counts[t] ?? 0) + 1;
    }

    print('Initial questions count: ${questions.length}');

    // Helper to add new Gujarati MCQs with complete schema
    void addMCQ({
      required String subTopic,
      required String question,
      required String gujaratiQuestion,
      required List<String> options,
      required int correctAnswer,
      required String explanation,
      String? examSource,
    }) {
      questions.add({
        'id': 100000 + questions.length + 1,
        'subject': 'Manufacturing Processes',
        'subTopic': subTopic,
        'question': question,
        'gujaratiQuestion': gujaratiQuestion,
        'options': options,
        'correctAnswer': correctAnswer,
        'correctAnswers': [correctAnswer],
        'isMSQ': false,
        'explanation': explanation,
        if (examSource != null) 'examSource': examSource,
      });
    }

    // 1. Metal Casting Processes (add 6+ questions)
    addMCQ(
      subTopic: 'Metal Casting Processes',
      question: 'Which casting process uses a expendable pattern made of wax?',
      gujaratiQuestion: 'કઈ કાસ્ટિંગ પ્રક્રિયામાં મીણ (Wax) ના વપરાયેલ (expendable) પેટર્નનો ઉપયોગ થાય છે?',
      options: ['Centrifugal Casting', 'Investment Casting (ઇન્વેસ્ટમેન્ટ કાસ્ટિંગ)', 'Die Casting', 'Sand Casting'],
      correctAnswer: 1,
      explanation: 'ઇન્વેસ્ટમેન્ટ કાસ્ટિંગ (Lost Wax Process) માં મીણના પેટર્ન પર સિરેમિક સ્લરીનો લેપ ચડાવવામાં આવે છે. ગરમી આપતાં મીણ પીગળી બહાર નીકળી જાય છે.',
    );
    addMCQ(
      subTopic: 'Metal Casting Processes',
      question: 'In centrifugal casting, the molten metal is poured into a mold rotating about:',
      gujaratiQuestion: 'સેન્ટ્રીફ્યુગલ કાસ્ટિંગમાં પીગળેલું ધાતુ કઈ અક્ષ પર ફરતા મોલ્ડમાં રેડવામાં આવે છે?',
      options: ['Horizontal or Vertical axis', 'Only Horizontal axis', 'Only 45 degree axis', 'Fixed stationary axis'],
      correctAnswer: 0,
      explanation: 'સેન્ટ્રીફ્યુગલ કાસ્ટિંગમાં મોલ્ડ આડી (horizontal) અથવા ઊભી (vertical) અક્ષ પર ખૂબ ઝડપથી ફરે છે, જેથી કેન્દ્રત્યાગી બળ (centrifugal force) દ્વારા ધાતુ મોલ્ડની દિવાલ પર ફેલાય છે.',
    );
    addMCQ(
      subTopic: 'Metal Casting Processes',
      question: 'Which defect in sand casting is caused by trapped gases in molten metal?',
      gujaratiQuestion: 'રેતીના કાસ્ટિંગમાં પીગળેલી ધાતુમાં ગેસ ભરાઈ રહેવાથી કઈ ખામી (defect) સર્જાય છે?',
      options: ['Blowholes (બ્લોહોલ્સ)', 'Cold shut', 'Misrun', 'Swell'],
      correctAnswer: 0,
      explanation: 'પીગળેલી ધાતુમાં ફસાયેલી હવા કે ગેસ બહાર નીકળી ન શકવાથી કાસ્ટિંગમાં નાની છિદ્રાળુતા અથવા બ્લોહોલ્સ (Blowholes) ઉદ્ભવે છે.',
    );
    addMCQ(
      subTopic: 'Metal Casting Processes',
      question: 'What is the function of draft allowance on a casting pattern?',
      gujaratiQuestion: 'કાસ્ટિંગ પેટર્ન પર ડ્રાફ્ટ એલાઉન્સ (Draft Allowance) આપવાનો મુખ્ય હેતુ શું છે?',
      options: ['To allow easy removal of pattern from mould without damaging walls', 'To compensate for liquid shrinkage', 'To compensate for solid contraction', 'To improve surface hardness'],
      correctAnswer: 0,
      explanation: 'ડ્રાફ્ટ એલાઉન્સ રેતીના મોલ્ડમાંથી પેટર્નને મોલ્ડની દિવાલોને નુકસાન પહોંચાડ્યા વગર સરળતાથી બહાર કાઢવા માટે રેતીની દિવાલોને સહેજ ઢાળ (taper) આપવા માટે વપરાય છે.',
    );
    addMCQ(
      subTopic: 'Metal Casting Processes',
      question: 'Chills are used in casting moulds to:',
      gujaratiQuestion: 'કાસ્ટિંગ મોલ્ડમાં ચિલ્સ (Chills) નો ઉપયોગ શેના માટે થાય છે?',
      options: ['Achieve directional solidification (દિશાત્મક ઘનીકરણ)', 'Reduce pattern size', 'Increase sand permeability', 'Prevent core movement'],
      correctAnswer: 0,
      explanation: 'ચિલ્સ (Chills) ઊંચી થર્મલ કંડક્ટિવિટી ધરાવતા ધાતુના ટુકડા છે જે ચોક્કસ ભાગમાં ઝડપી ઠંડક આપીને દિશાત્મક ઘનીકરણ (Directional Solidification) મેળવવામાં મદદ કરે છે.',
    );
    addMCQ(
      subTopic: 'Metal Casting Processes',
      question: 'Continuous casting process is mainly used for manufacturing:',
      gujaratiQuestion: 'કન્ટીન્યુઅસ કાસ્ટિંગ (Continuous Casting) પ્રક્રિયા મુખ્યત્વે શું બનાવવા માટે વપરાય છે?',
      options: ['Long slabs, billets and blooms of uniform cross-section', 'Intricate jewelry items', 'Hollow pipes only', 'Small toys'],
      correctAnswer: 0,
      explanation: 'કન્ટીન્યુઅસ કાસ્ટિંગથી સતત લાંબા સ્લેબ, બિલેટ્સ અને બ્લૂમ્સ ખૂબ જ ઝડપથી અને સતત ઉત્પાદિત કરી શકાય છે.',
    );

    // 2. Solidification, Cooling, Riser & Gating Systems (add 8+ questions)
    addMCQ(
      subTopic: 'Solidification, Cooling, Riser & Gating Systems',
      question: 'According to Chvorinov\'s rule, the solidification time (t) of a casting is proportional to:',
      gujaratiQuestion: 'છવોરીનોવના નિયમ (Chvorinov\'s rule) મુજબ, કાસ્ટિંગનો ઘનીકરણ સમય (t) શેના પ્રમાણમાં હોય છે?',
      options: ['(Volume / Surface Area)^2', '(Surface Area / Volume)^2', '(Volume / Surface Area)', 'Volume * Surface Area'],
      correctAnswer: 0,
      explanation: 'Chvorinov\'s rule: t = K * (V / A)^2. જ્યાં V = કદ (Volume) અને A = સપાટીનું ક્ષેત્રફળ (Surface Area).',
    );
    addMCQ(
      subTopic: 'Solidification, Cooling, Riser & Gating Systems',
      question: 'Calculate the ratio of solidification time of a cube to a sphere of the same volume.',
      gujaratiQuestion: 'સમાન કદ (Volume) ધરાવતા સમઘન (Cube) અને ગોળા (Sphere) ના ઘનીકરણ સમયનો ગુણોત્તર શોધો.',
      options: ['0.57', '0.67', '1.0', '1.5'],
      correctAnswer: 0,
      explanation: 'ગોળા માટે V/A સૌથી વધુ હોય છે. (V/A)_cube / (V/A)_sphere = (a/6) / (r/3) = 0.755. સમયનો ગુણોત્તર (V/A)^2 = 0.57 થાય છે.',
    );
    addMCQ(
      subTopic: 'Solidification, Cooling, Riser & Gating Systems',
      question: 'A top gating system is best suited for casting component when:',
      gujaratiQuestion: 'ટોપ ગેટિંગ સિસ્ટમ (Top Gating System) ક્યારે સૌથી વધુ યોગ્ય ગણાય છે?',
      options: ['Casting height is small and metal turbulence is acceptable', 'Intricate shapes are cast', 'Dross formation must be zero', 'Deep moulds are used'],
      correctAnswer: 0,
      explanation: 'ટોપ ગેટિંગમાં ધાતુ સીધી ઉપરથી પડે છે. ઊંચાઈ ઓછી હોય ત્યારે ઝડપી ભરવા માટે અનુકૂળ રહે છે.',
    );
    addMCQ(
      subTopic: 'Solidification, Cooling, Riser & Gating Systems',
      question: 'The primary function of a riser in metal casting is to:',
      gujaratiQuestion: 'કાસ્ટિંગમાં રાઇઝર (Riser) નો પ્રાથમિક હેતુ શું છે?',
      options: ['Feed liquid metal to compensate for liquid shrinkage', 'Trap slag and dross', 'Improve surface finish', 'Filter sand particles'],
      correctAnswer: 0,
      explanation: 'રાઇઝર ધાતુના ઘનીકરણ દરમિયાન થતા પ્રવાહી સંકોચન (Liquid shrinkage) ની પૂર્તિ માટે વધારાનું પીગળેલું ધાતુ પૂરું પાડે છે.',
    );
    addMCQ(
      subTopic: 'Solidification, Cooling, Riser & Gating Systems',
      question: 'Which component of gating system reduces velocity of liquid metal and traps slag?',
      gujaratiQuestion: 'ગેટિંગ સિસ્ટમનો કયો ભાગ પ્રવાહી ધાતુનો વેગ ઘટાડે છે અને કચરો/કચરો (slag) રોકે છે?',
      options: ['Runner extension and Pouring basin', 'Sprue base well', 'Riser', 'Core'],
      correctAnswer: 0,
      explanation: 'પોરીંગ બેસિન અને રનર એક્સ્ટેન્શન ધાતુનો વેગ નિયંત્રિત કરે છે અને ફ્લોએટિંગ સ્લેગને અલગ પાડે છે.',
    );
    addMCQ(
      subTopic: 'Solidification, Cooling, Riser & Gating Systems',
      question: 'In a pressurized gating system, the gating ratio is typically:',
      gujaratiQuestion: 'પ્રેશરાઇઝ્ડ ગેટિંગ સિસ્ટમમાં ગેટિંગ રેશિયો (Gating Ratio) સામાન્ય રીતે કેવો હોય છે?',
      options: ['1 : 2 : 1 (Sprue area > Runner area < Ingate area)', '2 : 1 : 1', '1 : 1 : 0.5', '1 : 4 : 4'],
      correctAnswer: 0,
      explanation: 'પ્રેશરાઇઝ્ડ ગેટિંગ સિસ્ટમમાં ઇનગેટ એરિયા રનર એરિયા કરતાં નાનો હોય છે જેથી ગેટિંગ ચાનલ આખી ધાતુથી ભરેલી રહે.',
    );
    addMCQ(
      subTopic: 'Solidification, Cooling, Riser & Gating Systems',
      question: 'Riser size is designed such that its solidification time is:',
      gujaratiQuestion: 'રાઇઝરનું માપ એ રીતે ડિઝાઇન કરવામાં આવે છે કે જેથી તેનો ઘનીકરણ સમય કાસ્ટિંગ કરતાં:',
      options: ['Greater than casting solidification time', 'Equal to casting solidification time', 'Less than casting solidification time', 'Zero'],
      correctAnswer: 0,
      explanation: 'રાઇઝર કાસ્ટિંગ પછી ઘનીકૃત થવો જોઈએ (t_riser > t_casting), જેથી તે કાસ્ટિંગ પૂરું ન થાય ત્યાં સુધી પ્રવાહી ધાતુ ફીડ કરી શકે.',
    );
    addMCQ(
      subTopic: 'Solidification, Cooling, Riser & Gating Systems',
      question: 'An optimum cylindrical side riser has height (H) equal to:',
      gujaratiQuestion: 'ઇષ્ટતમ નળાકાર સાઇડ રાઇઝર (Cylindrical Side Riser) માટે ઊંચાઈ (H) અને વ્યાસ (D) વચ્ચેનો સંબંધ શું છે?',
      options: ['H = D', 'H = 0.5 D', 'H = 2 D', 'H = 1.5 D'],
      correctAnswer: 0,
      explanation: 'મહત્તમ V/A ગુણોત્તર મેળવવા માટે સાઇડ રાઇઝરમાં H = D અને ટોપ રાઇઝરમાં H = D/2 લેવામાં આવે છે.',
    );

    // Save expanded dataset
    file.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(questions));
    print('Expanded questions total: ${questions.length}');
  });
}
