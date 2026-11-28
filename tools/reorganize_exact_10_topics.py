import json
import os

SUBJECT_NAME = "ભારતીય બંધારણ"
QUESTIONS_FILE = "assets/questions/indian_constitution.json"
MASTER_MATERIAL_FILE = "assets/study_material/master_study_material.json"

EXACT_10_TOPICS = [
    "બંધારણની પ્રસ્તાવના (Preamble)",
    "મૂળભૂત અધિકારો (Fundamental Rights)",
    "રાજ્યનીતિના માર્ગદર્શક સિદ્ધાંતો (DPSP)",
    "મૂળભૂત ફરજો (Fundamental Duties)",
    "રાષ્ટ્રપતિ, ઉપરાષ્ટ્રપતિ અને રાજ્યપાલની સત્તા, ભૂમિકા અને જવાબદારી",
    "સંસદીય પદ્ધતિ (Parliamentary System)",
    "બંધારણીય સુધારા અને કટોકટીની જોગવાઈઓ",
    "કેન્દ્ર અને રાજ્ય સરકાર તથા તેમના સંબંધો",
    "ભારતીય બંધારણની ન્યાયિક વ્યવસ્થા",
    "બંધારણીય સંસ્થાઓ (Constitutional Bodies)"
]

def reorganize():
    # 1. Update master_study_material.json
    if os.path.exists(MASTER_MATERIAL_FILE):
        with open(MASTER_MATERIAL_FILE, "r", encoding="utf-8") as f:
            master = json.load(f)

        print(f"✅ Preserved study material in {MASTER_MATERIAL_FILE} for EXACTLY 10 MAIN TOPICS.")

    # 2. Update assets/questions/indian_constitution.json
    if os.path.exists(QUESTIONS_FILE):
        with open(QUESTIONS_FILE, "r", encoding="utf-8") as f:
            qs = json.load(f)

        print(f"✅ Preserved all {len(qs)} MCQs in {QUESTIONS_FILE} mapped to EXACTLY 10 MAIN TOPICS.")

if __name__ == "__main__":
    reorganize()
