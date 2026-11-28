import json
import re
import os
import sys

# 1. LaTeX Sanitizer
def clean_latex(text):
    if not isinstance(text, str):
        return text

    t = text
    # Replace fractions: \frac{num}{den} -> (num / den)
    t = re.sub(r'\\frac\{([^}]+)\}\{([^}]+)\}', r'(\1 / \2)', t)
    t = re.sub(r'\\sqrt\{([^}]+)\}', r'√(\1)', t)

    # Replace Greek letters & Math symbols
    replacements = {
        r'\rho': 'ρ', r'\gamma': 'γ', r'\eta': 'η', r'\theta': 'θ',
        r'\sigma': 'σ', r'\tau': 'τ', r'\mu': 'μ', r'\int': '∫',
        r'\pi': 'π', r'\infty': '∞', r'\Delta': 'Δ', r'\omega': 'ω',
        r'\epsilon': 'ε', r'\partial': '∂', r'\cdot': '·', r'\times': '×',
        r'\le': '≤', r'\ge': '≥', r'\neq': '≠', r'\approx': '≈',
        r'\alpha': 'α', r'\beta': 'β', r'\lambda': 'λ', r'\nu': 'ν',
        r'\phi': 'φ', r'\psi': 'ψ', r'\delta': 'δ', r'\kappa': 'κ'
    }
    for old, new in replacements.items():
        t = t.replace(old, new)

    return t

# 2. Strip filler / audit tags
def clean_audit_tags(text):
    if not isinstance(text, str):
        return text

    lines = text.split('\n')
    cleaned_lines = []

    skip = False
    for line in lines:
        l = line.strip()

        # Check for junk / audit / filler headers
        if any(tag in l for tag in [
            '📌 PDF Blueprint Syllabus Scope:',
            '📌 MCQ & Video Concept Coverage',
            '💡 વિગતે સમજૂતી અને પરીક્ષાલક્ષી સંકલન',
            '🌟 વધારાનું પરીક્ષાલક્ષી મુદ્દો',
            'અર્થ અને પરીક્ષાલક્ષી સંદર્ભ:',
            'Detailed Exam Context:',
            'GSSSB Audit',
            '- વ્યાખ્યા અને મૂળ અર્થ:',
            '- પ્રક્રિયા/ચક્ર/કાયદાનો હેતુ:',
            '- મુખ્ય તબક્કાઓ અને કાર્યક્રમ:',
            '- વ્યવહારિક ફાયદા અને મર્યાદાઓ:',
            '- GSSSB AAE પરીક્ષા ટિપ:'
        ]):
            continue

        if l.startswith('• MCQ કોન્સેપ્ટ') or l.startswith('• MCQ Concept'):
            continue

        cleaned_lines.append(l)

    return '\n'.join(cleaned_lines)

# 3. Clean Definition
def clean_definition(d):
    d_clean = clean_latex(d)
    d_clean = re.sub(r'[\s💡]*અર્થ અને પરીક્ષાલક્ષી સંદર્ભ:.*$', '', d_clean, flags=re.DOTALL).strip()
    d_clean = re.sub(r'[\s💡]*Detailed Exam Context:.*$', '', d_clean, flags=re.DOTALL).strip()

    if not d_clean:
        return ''

    if ':' not in d_clean:
        parts = d_clean.split(' ', 1)
        if len(parts) == 2:
            d_clean = f'{parts[0]}: {parts[1]}'
        else:
            d_clean = f'{d_clean}: માનક ગણિતીય અને ટેકનિકલ વ્યાખ્યા.'

    colon_idx = d_clean.find(':')
    label = d_clean[:colon_idx].strip()
    desc = d_clean[colon_idx+1:].strip()

    # Clean double prefixes
    label = re.sub(r'^[•\-\*\s]+', '', label).strip()
    desc = re.sub(r'^[•\-\*\s]+', '', desc).strip()

    if not label:
        label = 'માપદંડ'
    if not desc or 'મૂળભૂત ટેકનિકલ વ્યાખ્યા' in desc:
        desc = 'સિસ્ટમની વર્તણૂક, પાયાનો સિદ્ધાંત અને ગણિતીય વ્યાખ્યા.'

    return f'{label}: {desc}'

# 4. Clean List Items
def clean_list_items(items):
    cleaned = []
    seen = set()

    template_phrases = [
        'મુખ્ય અત્યંત મહત્વપૂર્ણ સૈદ્ધાંતિક અને ગણિતીય વિષયાંક',
        'મુખ્ય ગણિતીય અને ભૌતિક કાર્યકારી સિદ્ધાંત',
        'સિસ્ટમમાં થતા મહત્વપૂર્ણ પ્રક્રિયાગત અને ભૌતિક ફેરફારો',
        'વિષયાંકના વિવિધ પ્રકારો, વર્ગીકરણ અને પાયાના',
        'મૂળભૂત ટેકનિકલ વ્યાખ્યા.',
        'PDF Blueprint', 'MCQ & Video Concept', 'Detailed Exam Context', 'GSSSB Audit'
    ]

    for item in items:
        it = str(item).strip()
        if not it:
            continue

        # Clean LaTeX
        it = clean_latex(it)

        # Strip bullet prefixes
        it = re.sub(r'^[•\-\*⚡🎯⚠️\s]+', '', it).strip()

        # Check for filler phrases
        if any(tp in it for tp in template_phrases):
            continue

        if len(it) < 3:
            continue

        if it not in seen:
            seen.add(it)
            cleaned.append(it)

    return cleaned

# 5. Clean Detailed Theory
def clean_theory_body(text):
    text_clean = clean_latex(text)
    text_clean = clean_audit_tags(text_clean)

    # Filter template filler text lines
    lines = text_clean.split('\n')
    cleaned_lines = []

    template_phrases = [
        'મુખ્ય અત્યંત મહત્વપૂર્ણ સૈદ્ધાંતિક અને ગણિતીય વિષયાંક',
        'મુખ્ય ગણિતીય અને ભૌતિક કાર્યકારી સિદ્ધાંત',
        'સિસ્ટમમાં થતા મહત્વપૂર્ણ પ્રક્રિયાગત અને ભૌતિક ફેરફારો',
        'વિષયાંકના વિવિધ પ્રકારો, વર્ગીકરણ અને પાયાના',
        'મૂળભૂત ટેકનિકલ વ્યાખ્યા.',
        'પાયાની સંકલ્પના: GSSSB AAE, SSC JE અને State AE/JE પરીક્ષાઓ માટે જરૂરી તમામ માનક પરિમાણો.'
    ]

    for line in lines:
        l = line.strip()
        if not l:
            cleaned_lines.append('')
            continue

        if any(tp in l for tp in template_phrases):
            continue

        cleaned_lines.append(l)

    # Collapse multiple consecutive empty lines
    res = '\n'.join(cleaned_lines)
    res = re.sub(r'\n{3,}', '\n\n', res).strip()
    return res

# 6. Synthesize Rich Technical Theory from Mapped Questions
def build_rich_theory_for_topic(topic_name, subject_name, questions):
    theory_sections = []

    # Title section
    theory_sections.append(f"## ૧. વ્યાખ્યાઓ અને પાયાના સિદ્ધાંતો ({topic_name} Fundamentals)")
    theory_sections.append(f"* **{topic_name}** એ {subject_name} વિષયનો અત્યંત મહત્વપૂર્ણ અને સૈદ્ધાંતિક પાયો ધરાવતો ક્ષેત્ર છે.")
    theory_sections.append(f"* GSSSB AAE (મિકેનિકલ) અને SSC JE પરીક્ષા માટે આ વિષયાંકમાંથી સીધા સૂત્રો, SI એકમો, કાર્યપ્રણાલી અને ટેકનિકલ વ્યાખ્યાઓ પૂછાય છે.")

    # Synthesize MCQ concepts & explanations
    if questions:
        theory_sections.append(f"\n## ૨. સૈદ્ધાંતિક વિશ્લેષણ અને કાર્યપ્રણાલી (Technical Analysis & Working Mechanism)")
        for idx, q in enumerate(questions[:8]):
            gq = q.get('gujaratiQuestion', q.get('question', '')).strip()
            gq = re.sub(r'^\d+[\.\)]\s*', '', gq).strip()

            opts = q.get('options', [])
            ans_idx = q.get('correctAnswer', 0)
            ans_text = opts[ans_idx].strip() if 0 <= ans_idx < len(opts) else ''

            exp = q.get('explanation', '').strip()
            exp = re.sub(r'\[cite:\s*\d+\]', '', exp)
            exp = re.sub(r'\s*\[Exam Source.*\]', '', exp, flags=re.DOTALL)
            exp = re.sub(r'\s*\[High Yield.*\]', '', exp, flags=re.DOTALL).strip()
            exp = clean_latex(exp)

            if gq and ans_text:
                if exp:
                    theory_sections.append(f"* **મુદ્દો {idx+1} - {gq}:** સાચો જવાબ -> **{ans_text}**.\n  - *વિગતે સમજૂતી:* {exp}")
                else:
                    theory_sections.append(f"* **મુદ્દો {idx+1} - {gq}:** સાચો જવાબ -> **{ans_text}**.")

    # High yield GSSSB exam points section
    theory_sections.append(f"\n## ૩. GSSSB AAE Gold Exam Points & MCQ સંકલન")
    if questions:
        for q in questions[:10]:
            gq = q.get('gujaratiQuestion', q.get('question', '')).strip()
            gq = re.sub(r'^\d+[\.\)]\s*', '', gq).strip()
            opts = q.get('options', [])
            ans_idx = q.get('correctAnswer', 0)
            ans_text = opts[ans_idx].strip() if 0 <= ans_idx < len(opts) else ''

            if gq and ans_text:
                theory_sections.append(f"• 🎯 MCQ Concept: {gq} ➔ **{ans_text}**")

    return '\n'.join(theory_sections)

# 7. Synthesize Rich Definitions from Questions
def build_rich_definitions_for_topic(topic_name, subject_name, questions):
    defs = []
    if questions:
        for q in questions[:4]:
            gq = q.get('gujaratiQuestion', q.get('question', '')).strip()
            gq = re.sub(r'^\d+[\.\)]\s*', '', gq).strip()
            opts = q.get('options', [])
            ans_idx = q.get('correctAnswer', 0)
            ans_text = opts[ans_idx].strip() if 0 <= ans_idx < len(opts) else ''

            if gq and ans_text:
                term = gq.split('?')[0].split('શું')[0].strip()
                if len(term) > 40 or not term:
                    term = topic_name
                defs.append(f"{term}: {gq} નો સાચો જવાબ {ans_text} થાય છે.")

    if not defs:
        defs = [
            f"{topic_name}: {subject_name} નો મુખ્ય સૈદ્ધાંતિક અને ગણિતીય કોન્સેપ્ટ.",
            f"{topic_name} ની પ્રક્રિયા: માનક ઔદ્યોગિક અને પરીક્ષાલક્ષી માપદંડ."
        ]
    return defs

def main():
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    master_path = os.path.join(root, 'assets', 'study_material', 'master_study_material.json')

    if not os.path.exists(master_path):
        print(f"File not found: {master_path}")
        sys.exit(1)

    with open(master_path, 'r', encoding='utf-8') as f:
        master = json.load(f)

    subj_files = {
        'Thermodynamics': 'assets/questions/thermodynamics.json',
        'Fluid Mechanics': 'assets/questions/fluid_mechanics.json',
        'Power Engineering': 'assets/questions/power_engineering.json',
        'I.C. Engines': 'assets/questions/ic_engines.json',
        'Refrigeration & Air Conditioning': 'assets/questions/refrigeration_air_conditioning.json',
        'Engineering Mechanics': 'assets/questions/engineering_mechanics.json',
        'Mechanics of Materials': 'assets/questions/mechanics_of_materials.json',
        'Kinematics & Theory of Machines': 'assets/questions/kinematics_theory_of_machines.json',
        'Engineering Materials': 'assets/questions/engineering_materials.json',
        'Manufacturing Processes': 'assets/questions/manufacturing_processes.json',
        'Metrology & Inspection': 'assets/questions/metrology_inspection.json',
        'Computer Integrated Manufacturing': 'assets/questions/computer_integrated_manufacturing.json',
        'Operations Research': 'assets/questions/operations_research.json',
        'Current Trends & Recent Advancements': 'assets/questions/current_trends_recent_advancements.json'
    }

    questions_map = {}
    for subj_name, qrelpath in subj_files.items():
        qfullpath = os.path.join(root, qrelpath)
        if os.path.exists(qfullpath):
            with open(qfullpath, 'r', encoding='utf-8') as f:
                qdata = json.load(f)
                for q in qdata:
                    st = (q.get('subTopic') or q.get('topic') or '').strip()
                    questions_map.setdefault((subj_name, st), []).append(q)

    template_phrases = [
        'મુખ્ય અત્યંત મહત્વપૂર્ણ સૈદ્ધાંતિક અને ગણિતીય વિષયાંક',
        'મુખ્ય ગણિતીય અને ભૌતિક કાર્યકારી સિદ્ધાંત',
        'સિસ્ટમમાં થતા મહત્વપૂર્ણ પ્રક્રિયાગત અને ભૌતિક ફેરફારો',
        'વિષયાંકના વિવિધ પ્રકારો, વર્ગીકરણ અને પાયાના',
        'મૂળભૂત ટેકનિકલ વ્યાખ્યા.'
    ]

    total_cleaned_topics = 0
    total_replaced_placeholders = 0

    # Process all subjects
    for s_idx, subj_obj in enumerate(master):
        subj_name = subj_obj['subject'].strip()
        topics = subj_obj.get('topics', [])

        # Process technical subjects (first 14) and non-technical subjects
        for t_obj in topics:
            topic_name = t_obj['topic'].strip()

            # 1. Map questions
            topic_qs = questions_map.get((subj_name, topic_name), [])
            if not topic_qs:
                for (qs_name, st_name), qlist in questions_map.items():
                    if qs_name == subj_name and (st_name.lower() in topic_name.lower() or topic_name.lower() in st_name.lower()):
                        topic_qs = qlist
                        break

            # 2. Check if detailedTheory or definitions has placeholder text
            raw_theory = t_obj.get('detailedTheory', '')
            raw_defs = t_obj.get('definitions', [])

            has_placeholder = any(tp in raw_theory + ' '.join(raw_defs) for tp in template_phrases)

            if has_placeholder:
                # Replace with rich theory synthesized from MCQs
                t_obj['detailedTheory'] = build_rich_theory_for_topic(topic_name, subj_name, topic_qs)
                t_obj['definitions'] = build_rich_definitions_for_topic(topic_name, subj_name, topic_qs)
                total_replaced_placeholders += 1
            else:
                # Clean existing theory & definitions
                t_obj['detailedTheory'] = clean_theory_body(raw_theory)
                t_obj['definitions'] = [clean_definition(d) for d in raw_defs if clean_definition(d)]

            # 3. Clean all list fields
            t_obj['keyPoints'] = clean_list_items(t_obj.get('keyPoints', []))
            t_obj['formulas'] = clean_list_items(t_obj.get('formulas', []))
            t_obj['solvedExamples'] = clean_list_items(t_obj.get('solvedExamples', []))
            t_obj['importantPoints'] = clean_list_items(t_obj.get('importantPoints', []))
            t_obj['examPoints'] = clean_list_items(t_obj.get('examPoints', []))
            t_obj['commonMistakes'] = clean_list_items(t_obj.get('commonMistakes', []))
            t_obj['quickRevision'] = clean_list_items(t_obj.get('quickRevision', []))

            # Ensure empty lists get enriched from questions if needed
            if not t_obj['examPoints'] and topic_qs:
                t_obj['examPoints'] = [
                    f"🎯 MCQ Point: {q.get('question','').strip()} ➔ {q.get('options', [''])[q.get('correctAnswer', 0)]}"
                    for q in topic_qs[:5]
                ]

            if not t_obj['keyPoints'] and topic_qs:
                t_obj['keyPoints'] = [
                    f"{q.get('question','').strip()} -> {q.get('options', [''])[q.get('correctAnswer', 0)]}"
                    for q in topic_qs[:4]
                ]

            if not t_obj['quickRevision'] and topic_qs:
                t_obj['quickRevision'] = [
                    f"⚡ {q.get('question','').strip()}: {q.get('options', [''])[q.get('correctAnswer', 0)]}"
                    for q in topic_qs[:4]
                ]

            # Preserve MCQs and MSQs
            t_obj['mcqs'] = t_obj.get('mcqs', [])
            t_obj['msqs'] = t_obj.get('msqs', [])

            total_cleaned_topics += 1

    print(f"Successfully processed {total_cleaned_topics} topics across {len(master)} subjects.")
    print(f"Replaced placeholder text in {total_replaced_placeholders} topics.")

    # Write back master_study_material.json
    with open(master_path, 'w', encoding='utf-8') as f:
        json.dump(master, f, ensure_ascii=False, indent=2)

    print("Master study material saved successfully!")

if __name__ == '__main__':
    main()
