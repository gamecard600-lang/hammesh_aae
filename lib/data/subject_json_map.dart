class SubjectJsonMap {
  static const Map<String, String> files = {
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
    'ભારતીય બંધારણ': 'indian_constitution.json',
    'Constitution of India': 'indian_constitution.json',
    'સામાન્ય વર્તમાન પ્રવાહો': 'current_affairs.json',
    'Current Affairs': 'current_affairs.json',
  };

  static String normalizeSubjectName(String rawSubject) {
    final trimmed = rawSubject.trim();
    if (trimmed.isEmpty) return trimmed;
    final lower = trimmed.toLowerCase();

    if (lower == 'current affairs' || lower == 'સામાન્ય વર્તમાન પ્રવાહો') {
      return 'સામાન્ય વર્તમાન પ્રવાહો';
    }
    if (lower == 'indian constitution' || lower == 'constitution of india' || lower == 'ભારતીય બંધારણ') {
      return 'ભારતીય બંધારણ';
    }

    for (final key in files.keys) {
      if (key.toLowerCase() == lower) {
        if (files[key] == 'current_affairs.json') return 'સામાન્ય વર્તમાન પ્રવાહો';
        if (files[key] == 'indian_constitution.json') return 'ભારતીય બંધારણ';
        return key;
      }
    }

    return trimmed;
  }
}
