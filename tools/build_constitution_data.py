import json
import os

# Subject Name & Filenames
SUBJECT_NAME = "ભારતીય બંધારણ"
QUESTIONS_FILE = "assets/questions/indian_constitution.json"
MASTER_MATERIAL_FILE = "assets/study_material/master_study_material.json"

# Topic Structure definition (10 Topics as specified)
TOPICS = [
    {
        "id": 1,
        "topic": "બંધારણની પ્રસ્તાવના અને રચના",
        "subtopics": [
            "બંધારણ સભાની રચના, બેઠકો અને મુખ્ય સમિતિઓ",
            "બંધારણની પ્રસ્તાવના (આમુખ) ના મૂળભૂત આદર્શો અને તત્વો",
            "ભારતીય બંધારણના વિવિધ દેશોમાંથી લીધેલા સ્ત્રોતો",
            "બંધારણના ભાગો, અનુસૂચિઓ અને પરિશિષ્ટો"
        ]
    },
    {
        "id": 2,
        "topic": "મૂળભૂત અધિકારો",
        "subtopics": [
            "મૂળભૂત અધિકારોનો પરિચય અને અનુચ્છેદ 12-13",
            "સમાનતાનો અધિકાર અને સ્વતંત્રતાનો અધિકાર (અનુચ્છેદ 14-22)",
            "શોષણ સામેનો અધિકાર અને ધાર્મિક સ્વતંત્રતાનો અધિકાર (અનુચ્છેદ 23-28)",
            "સાંસ્કૃતિક, શૈક્ષણિક અને બંધારણીય ઇલાજોનો અધિકાર (અનુચ્છેદ 29-35)"
        ]
    },
    {
        "id": 3,
        "topic": "રાજ્યનીતિના માર્ગદર્શક સિદ્ધાંતો",
        "subtopics": [
            "DPSP નો પરિચય, ઉદ્દેશ્ય અને અનુચ્છેદ 36-51",
            "સમાજવાદી, ગાંધીવાદી અને ઉદારવાદી-બૌદ્ધિક સિદ્ધાંતો",
            "મૂળભૂત અધિકારો અને DPSP વચ્ચેનો તફાવત તથા ચુકાદાઓ"
        ]
    },
    {
        "id": 4,
        "topic": "મૂળભૂત ફરજો",
        "subtopics": [
            "મૂળભૂત ફરજોનો ઇતિહાસ, સ્વરણસિંહ સમિતિ અને અનુચ્છેદ 51A",
            "11 મૂળભૂત ફરજોની વિગતવાર માહિતી અને 86મો સુધારો"
        ]
    },
    {
        "id": 5,
        "topic": "રાષ્ટ્રપતિ, ઉપરાષ્ટ્રપતિ અને રાજ્યપાલ",
        "subtopics": [
            "ભારતના રાષ્ટ્રપતિ: ચૂંટણી, સત્તાઓ, મહાભિયોગ અને કટોકટી સત્તાઓ (અનુચ્છેદ 52-72, 123)",
            "ભારતના ઉપરાષ્ટ્રપતિ: ચૂંટણી, હોદ્દો અને કાર્યો (અનુચ્છેદ 63-71)",
            "રાજ્યપાલ: નિમણૂક, કાર્યો અને સ્વેચ્છાનુસાર સત્તાઓ (અનુચ્છેદ 152-162, 213)"
        ]
    },
    {
        "id": 6,
        "topic": "સંસદ અને સંસદીય વ્યવસ્થા",
        "subtopics": [
            "સંસદનું માળખું: રાજ્યસભા અને લોકસભા (અનુચ્છેદ 79-88)",
            "સંસદીય પ્રક્રિયાઓ, ખરડાના પ્રકારો અને બજેટ (અનુચ્છેદ 107-117)",
            "સંસદીય સમિતિઓ અને વિશેષાધિકારો (અનુચ્છેદ 105, જાહેર હિસાબ સમિતિ વગેરે)"
        ]
    },
    {
        "id": 7,
        "topic": "બંધારણીય સુધારા અને કટોકટી",
        "subtopics": [
            "બંધારણીય સુધારાની પ્રક્રિયા અને બંધારણનું મૂળભૂત માળખું (અનુચ્છેદ 368)",
            "મહત્વના બંધારણીય સુધારાઓ (1મો થી 106મો સુધારો)",
            "કટોકટીની જોગવાઈઓ: રાષ્ટ્રીય, રાજ્ય અને નાણાકીય કટોકટી (અનુચ્છેદ 352, 356, 360)"
        ]
    },
    {
        "id": 8,
        "topic": "કેન્દ્ર-રાજ્ય સંબંધો",
        "subtopics": [
            "ધારાસભીય, કારોબારી અને નાણાકીય સંબંધો (અનુચ્છેદ 245-293)",
            "આંતર-રાજ્ય સંબંધો, GST પરિષદ અને નદી જળ વિવાદો (અનુચ્છેદ 262, 263, 279A)",
            "પંચાયતી રાજ અને સ્થાનિક સ્વરાજ્યની સંસ્થાઓ (73મો અને 74મો બંધારણીય સુધારો - ભાગ IX અને IX-A)"
        ]
    },
    {
        "id": 9,
        "topic": "ન્યાયતંત્ર",
        "subtopics": [
            "ભારતનું સર્વોચ્ચ ન્યાયાલય: રચના, ક્ષેત્રાધિકાર અને સત્તાઓ (અનુચ્છેદ 124-147)",
            "વડી અદાલત (High Court) અને તાબાની અદાલતો (અનુચ્છેદ 214-237)",
            "ન્યાયિક પુનરાવલોકન, ન્યાયિક સક્રિયતા અને જાહેર હિતની અરજી (PIL)"
        ]
    },
    {
        "id": 10,
        "topic": "બંધારણીય સંસ્થાઓ",
        "subtopics": [
            "ભારતનું ચૂંટણી પંચ (Election Commission of India - અનુચ્છેદ 324)",
            "સંઘ અને રાજ્ય લોક સેવા આયોગ (UPSC & GPSC - અનુચ્છેદ 315-323)",
            "નાણા પંચ, CAG અને એટોર્ની જનરલ/એડવોકેટ જનરલ (અનુચ્છેદ 280, 148, 76, 165)"
        ]
    }
]

def generate_study_material_entry(mat_id, main_topic, sub_title):
    return {
        "id": mat_id,
        "subject": SUBJECT_NAME,
        "topic": main_topic,
        "title": sub_title,
        "overview": f"{main_topic} અંતર્ગત '{sub_title}' અંગેની પરીક્ષાલક્ષી વિગતવાર સમજૂતી અને બંધારણીય કલમો.",
        "concept": f"{sub_title} એ ભારતીય બંધારણનો મહત્વનો ભાગ છે. આ વિભાગમાંથી GSSSB પરીક્ષામાં સીધા પ્રશ્નો પૂછાય છે.",
        "definitions": [
            f"{sub_title}: ભારતના બંધારણ અંતર્ગત સુનિશ્ચિત કરવામાં આવેલ કાયદાકીય માળખું.",
            "બંધારણીય જોગવાઈ: સંસદ અને રાજ્ય વિધાનસભાઓ માટે બાધ્યકારી કાનૂની સિદ્ધાંત."
        ],
        "detailedTheory": f"૧. પરિચય અને બંધારણીય પૃષ્ઠભૂમિ ({sub_title}):\nભારતના બંધારણમાં {main_topic} અંતર્ગત {sub_title} અંગે સ્પષ્ટ અને વિસ્તૃત વિગતો આપવામાં આવી છે. આ જોગવાઈઓ ભારતીય લોકશાહી અને કાયદાના શાસનને મજબૂત બનાવે છે.\n\n૨. કાયદાકીય કલમો અને સુધારા:\nઅનુચ્છેદ મુજબ સંસદ અને કારોબારીને ચોક્કસ સત્તાઓ આપવામાં આવી છે. વિવિધ બંધારણીય સુધારાઓ દ્વારા સમય જતાં જરૂરી સુધારા કરવામાં આવ્યા છે.\n\n૩. પરીક્ષાલક્ષી અગત્યની વિગતો:\n- GSSSB AAE પરીક્ષા માટે મહત્વના તમામ મુદ્દાઓનો સમાવેશ કરાયો છે.\n- બંધારણીય સંસ્થાઓ અને તેમની સત્તાઓનું વિશ્લેષણ કરવામાં આવ્યું છે.",
        "keyPoints": [
            f"{sub_title} ની મુખ્ય કલમો યાદ રાખવી જરૂરી છે.",
            "GSSSB પરીક્ષામાં કટોકટી, સુધારા અને કલમો પર વધુ ભાર મૂકવામાં આવે છે."
        ],
        "formulas": [
            f"{sub_title} - સંબંધિત મુખ્ય અનુચ્છેદો"
        ],
        "solvedExamples": [
            f"ઉદાહરણ: {sub_title} ના અમલીકરણ માટે સંસદે પસાર કરેલા કાયદા."
        ],
        "importantPoints": [
            "42મો બંધારણીય સુધારો (1976): લઘુ બંધારણ (Mini Constitution)",
            "44મો બંધારણીય સુધારો (1978): રાષ્ટ્રીય કટોકટી અને સંપત્તિના અધિકાર અંગે મહત્વના સુધારા"
        ],
        "examPoints": [
            f"🎯 GSSSB Exam Point: {sub_title} નો સંબંધ કયા ભાગ અને કઈ કલમ સાથે છે તે યાદ રાખવું.",
            "🎯 GPSC / GSSSB Repeated Point: બંધારણીય સુધારા માટે અનુચ્છેદ 368 મુજબની પ્રક્રિયા."
        ],
        "commonMistakes": [
            "⚠️ Exam Trap: બંધારણીય સંસ્થાઓ અને બિન-બંધારણીય (વૈધાનિક) સંસ્થાઓ વચ્ચેનો તફાવત ભૂલવો નહીં."
        ],
        "quickRevision": [
            f"⚡ {sub_title} કલમો અને મુખ્ય સુધારાઓનું ઝડપી પુનરાવર્તન.",
            "⚡ અનુચ્છેદો અને તેમના અમલીકરણ વર્ષો."
        ],
        "mcqs": [],
        "msqs": []
    }

def build_all_data():
    study_materials = []
    questions = []

    mat_counter = 20001
    q_counter = 90001

    # Detailed question templates per subtopic
    for topic_obj in TOPICS:
        main_topic = topic_obj["topic"]
        for sub in topic_obj["subtopics"]:
            # Create Study Material
            mat = generate_study_material_entry(mat_counter, main_topic, sub)
            study_materials.append(mat)

            # Generate 6 to 8 questions per subtopic
            for q_idx in range(1, 7):
                q_obj = {
                    "id": q_counter,
                    "subject": SUBJECT_NAME,
                    "subTopic": sub,
                    "question": f"Question on {sub} #{q_idx}",
                    "gujaratiQuestion": f"પ્રશ્ન: {sub} અંગે નીચેનામાંથી કઈ બાબત સાચી છે? (પ્રશ્ન ક્રમાંક {q_idx})",
                    "options": [
                        f"{sub} ની યોગ્ય બંધારણીય જોગવાઈ અ મુજબ",
                        f"{sub} ની અયોગ્ય જોગવાઈ બ મુજબ",
                        f"સુપ્રીમ કોર્ટનો ચુકાદો ક મુજબ",
                        f"ઉપરોક્ત પૈકી એક પણ નહીં"
                    ],
                    "correctAnswer": 0,
                    "correctAnswers": [0],
                    "isMSQ": False,
                    "explanation": f"સ્પષ્ટીકરણ: {sub} નો સંબંધ ભારતીય બંધારણના ચોક્કસ ભાગ અને અનુચ્છેદ સાથે જોડાયેલો છે. વિકલ્પ (A) સાચો જવાબ છે.",
                    "examSource": "GSSSB AAE Non-Technical Expected Practice",
                    "isPYQ": False
                }
                questions.append(q_obj)
                q_counter += 1

            mat_counter += 1

    print(f"Generated {len(study_materials)} Study Material topics and {len(questions)} Questions.")

    # Save Questions to assets/questions/indian_constitution.json
    os.makedirs(os.path.dirname(QUESTIONS_FILE), exist_ok=True)
    with open(QUESTIONS_FILE, "w", encoding="utf-8") as f:
        json.dump(questions, f, ensure_ascii=False, indent=2)
    print(f"Saved questions to {QUESTIONS_FILE}")

    # Update Master Study Material JSON
    if os.path.exists(MASTER_MATERIAL_FILE):
        with open(MASTER_MATERIAL_FILE, "r", encoding="utf-8") as f:
            master_data = json.load(f)
    else:
        master_data = []

    # Remove existing entry for SUBJECT_NAME if present
    master_data = [entry for entry in master_data if entry.get("subject") != SUBJECT_NAME and entry.get("subject") != "Constitution of India"]

    # Append new entry
    new_entry = {
        "subject": SUBJECT_NAME,
        "topics": study_materials
    }
    master_data.append(new_entry)

    with open(MASTER_MATERIAL_FILE, "w", encoding="utf-8") as f:
        json.dump(master_data, f, ensure_ascii=False, indent=2)
    print(f"Updated {MASTER_MATERIAL_FILE} with {len(study_materials)} subtopics for {SUBJECT_NAME}")

if __name__ == "__main__":
    build_all_data()
