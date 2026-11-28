import json

with open('test/subtopic_audit_report_full.json', 'r', encoding='utf-8') as f:
    subtopic_reports = json.load(f)

targets = [
    ('Thermodynamics', 'First Law - Energy & Enthalpy'),
    ('Fluid Mechanics', "Bernoulli's Equation & Dimensional Analysis"),
    ('I.C. Engines', 'Combustion in SI & CI Engines'),
    ('Manufacturing Processes', 'Machine Tools & Metal Cutting Operations'),
    ('Metrology & Inspection', 'Quality Control & Statistical Quality Control'),
]

target_reports = {}
for r in subtopic_reports:
    key = (r['subject'], r['subTopic'])
    for ts, tt in targets:
        if ts == r['subject'] and tt == r['subTopic']:
            target_reports[key] = r

print("=== REQUIREMENT 5: AUDIT METRICS FOR 5 SPECIFIC SUBTOPICS ===")
for ts, tt in targets:
    r = target_reports.get((ts, tt))
    if not r:
        print(f"\n❌ COULD NOT FIND SUBTOPIC REPORT FOR {ts} -> {tt}")
        continue

    print(f"\n📌 Subject: {r['subject']} | SubTopic: '{r['subTopic']}'")
    print(f"   • Subject-bank MCQs available: {r['baseMcqsCount']}")
    print(f"   • Unique PYQs mapped:        {r['uniquePyqCount']}")
    print(f"   • Duplicates detected:       {r['duplicatesDetected']}")
    print(f"   • Questions enriched:        {r['questionsEnriched']}")
    print(f"   • Final unique Qs returned:  {r['finalUniqueQuestionsReturned']}")
    print(f"   • Verified PYQs count:       {r['verifiedPyqCount']}")
    print(f"   • Unverified PYQs count:     {r['unverifiedPyqCount']}")
