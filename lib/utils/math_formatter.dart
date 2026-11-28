class MathFormatter {
  static const Map<String, String> _superscripts = {
    '0': '⁰', '1': '¹', '2': '²', '3': '³', '4': '⁴',
    '5': '⁵', '6': '⁶', '7': '⁷', '8': '⁸', '9': '⁹',
    '+': '⁺', '-': '⁻', '=': '⁼', '(': '⁽', ')': '⁾',
    '/': 'ᐟ', '.': '·', 'a': 'ᵃ', 'b': 'ᵇ', 'c': 'ᶜ',
    'd': 'ᵈ', 'e': 'ᵉ', 'f': 'ᶠ', 'g': 'ᵍ', 'h': 'ʰ',
    'i': 'ⁱ', 'j': 'ʲ', 'k': 'ᵏ', 'l': 'ˡ', 'm': 'ᵐ',
    'n': 'ⁿ', 'o': 'ᵒ', 'p': 'ᵖ', 'r': 'ʳ', 's': 'ˢ',
    't': 'ᵗ', 'u': 'ᵘ', 'v': 'ᵛ', 'w': 'ʷ', 'x': 'ˣ',
    'y': 'ʸ', 'z': 'ᶻ', 'A': 'ᴬ', 'B': 'ᴮ', 'C': 'ᶜ',
    'D': 'ᴰ', 'E': 'ᴱ', 'F': 'ᶠ', 'G': 'ᴳ', 'H': 'ᴴ',
    'I': 'ᴵ', 'J': 'ᴶ', 'K': 'ᴷ', 'L': 'ᴸ', 'M': 'ᴹ',
    'N': 'ᴺ', 'O': 'ᴼ', 'P': 'ᴾ', 'Q': 'ᑫ', 'R': 'ᴿ',
    'S': 'ˢ', 'T': 'ᵀ', 'U': 'ᵁ', 'V': 'ⱽ', 'W': 'ᵂ',
    'X': 'ˣ', 'Y': 'ʸ', 'Z': 'ᶻ', 'γ': 'ᵍ', 'α': 'ᵃ',
    'β': 'ᵇ', 'θ': 'ᵗʰ', 'π': 'ᵖ', 'σ': 'ˢ', 'μ': 'ᵐ',
    '°': '°',
  };

  static const Map<String, String> _subscripts = {
    '0': '₀', '1': '₁', '2': '₂', '3': '₃', '4': '₄',
    '5': '₅', '6': '₆', '7': '₇', '8': '₈', '9': '₉',
    '+': '₊', '-': '₋', '=': '₌', '(': '₍', ')': '₎',
    '/': 'ᐟ', '.': '·', 'a': 'ₐ', 'b': '♭', 'c': 'c',
    'd': 'd', 'e': 'ₑ', 'f': 'f', 'g': 'g', 'h': 'ₕ',
    'i': 'ᵢ', 'j': 'ⱼ', 'k': 'ₖ', 'l': 'ₗ', 'm': 'ₘ',
    'n': 'ₙ', 'o': 'ₒ', 'p': 'ₚ', 'q': 'q', 'r': 'ᵣ',
    's': 'ₛ', 't': 'ₜ', 'u': 'ᵤ', 'v': 'ᵥ', 'w': 'w',
    'x': 'ₓ', 'y': 'ᵧ', 'z': 'z', 'A': '₠', 'B': 'B',
    'C': 'C', 'D': 'D', 'E': 'E', 'F': 'F', 'G': 'G',
    'H': 'H', 'I': 'I', 'J': 'J', 'K': 'K', 'L': 'L',
    'M': 'M', 'N': 'N', 'O': 'O', 'P': 'P', 'Q': 'Q',
    'R': 'R', 'S': 'S', 'T': 'T', 'U': 'U', 'V': 'V',
    'W': 'W', 'X': 'X', 'Y': 'Y', 'Z': 'Z', 'γ': 'γ',
    'α': 'α', 'β': 'β', 'θ': 'θ', 'π': 'π', 'σ': 'σ',
    'μ': 'μ',
  };

  static String _toSuper(String val) {
    final buffer = StringBuffer();
    for (int i = 0; i < val.length; i++) {
      final ch = val[i];
      buffer.write(_superscripts[ch] ?? ch);
    }
    return buffer.toString();
  }

  static String _toSub(String val) {
    final buffer = StringBuffer();
    for (int i = 0; i < val.length; i++) {
      final ch = val[i];
      buffer.write(_subscripts[ch] ?? ch);
    }
    return buffer.toString();
  }

  /// Cleans prefixes, converts LaTeX symbols, superscripts, subscripts & operators to clean unicode math text
  static String format(String text) {
    if (text.isEmpty) return text;

    String s = text;

    // 0. Pre-fix known damaged / mangled equation patterns across all subjects
    s = s
        // Mechanics of Materials & Elastic Constants
        .replaceAll('E = 2G(1 + )', 'E = 2G(1 + ν)')
        .replaceAll('E = 3G(1 + )', 'E = 3G(1 + ν)')
        .replaceAll('E = 3K(1 + )', 'E = 3K(1 + ν)')
        .replaceAll('E = 2K(1 + )', 'E = 2K(1 + ν)')
        .replaceAll('E = 3K(1 - 2)', 'E = 3K(1 - 2ν)')
        .replaceAll('(3 / E) (1 + )', '(3 / E) (1 + ν)')
        .replaceAll('P/E * (1 + )', '(P/E) * (1 + ν)')
        .replaceAll('3P/E * (1 + )', '(3P/E) * (1 + ν)')
        .replaceAll('G = E / [2(1 + )]', 'G = E / [2(1 + ν)]')
        .replaceAll('E/G = 2(1 + )', 'E/G = 2(1 + ν)')
        .replaceAll('1 + = 200/160', '1 + ν = 200/160')
        .replaceAll('2G(1 + )', '2G(1 + ν)')
        .replaceAll('M/I = /y = E/R', 'M/I = σ/y = E/R')
        .replaceAll('M/y = /I = E/R', 'M/y = σ/I = E/R')
        .replaceAll('M/R = /y = E/I', 'M/R = σ/y = E/I')
        .replaceAll('T/J = /R = G/L', 'T/J = τ/R = G/L')
        .replaceAll('T/J = /R = C/L', 'T/J = τ/R = C/L')
        .replaceAll('_cr = E /', 'σ_cr = π²E / λ²')
        .replaceAll('( / )V', '(ΔV / V)')

        // Kinematics & Moments of Inertia
        .replaceAll('at = / r', 'a_t = α · r')
        .replaceAll('v = / r', 'v = ω · r')
        .replaceAll('( d^4) / 64', '(π d⁴) / 64')
        .replaceAll('( d^4) / 32', '(π d⁴) / 32')
        .replaceAll('( d^4) / 12', '(b d³) / 12')

        // Fluid Mechanics
        .replaceAll('hL = (V - V) / 2g', 'h_L = (V₁ - V₂)² / 2g')
        .replaceAll('(V - V) / 2g', '(V₁ - V₂)² / 2g')
        .replaceAll('(V/2g) - (V/2g)', '(V₁² / 2g) - (V₂² / 2g)')
        .replaceAll('0.5 (V / 2g)', '0.5 V² / 2g')
        .replaceAll('0.5 V / 2g', '0.5 V² / 2g')
        .replaceAll('hf = fLV / 2gd', 'h_f = f L V² / (2g d)')
        .replaceAll('P_A/ + V_A/2', '(P_A / ρg) + (V_A² / 2g)')
        .replaceAll('P_B/ + V_B/2', '(P_B / ρg) + (V_B² / 2g)')
        .replaceAll(' = (du/dy)', 'τ = μ (du/dy)')
        .replaceAll(' = / (du/dy)', 'μ = τ / (du/dy)')
        .replaceAll('p = / d', 'Δp = 4σ / d')

        // Thermodynamics & Power Engineering
        .replaceAll('rp^(( - 1)/)', 'rp^((γ-1)/γ)')
        .replaceAll('rp^( - 1)', 'rp^(γ-1)')
        .replaceAll('r^( - 1)', 'r^(γ-1)')
        .replaceAll('(( - n) / ( - 1))', '((γ - n) / (γ - 1))')
        .replaceAll('[( - n)/( - 1)]', '[(γ - n)/(γ - 1)]')
        .replaceAll('[( - n)/(n - 1)]', '[(γ - n)/(n - 1)]')
        .replaceAll('[(n - 1)/( - 1)]', '[(n - 1)/(γ - 1)]')
        .replaceAll('= 1 - r^( - 1)', '= 1 - 1 / r^(γ-1)')
        .replaceAll('= 1 - 1 / r^( - 1)', '= 1 - 1 / r^(γ-1)')
        .replaceAll('1 - (1 / r^( - 1))', '1 - 1 / r^(γ-1)')

        // Queuing Theory / Operations Research
        .replaceAll('Lq = / (1 - )', 'L_q = ρ² / (1 - ρ)')
        .replaceAll('Wq = / [( - )]', 'W_q = λ / [μ(μ - λ)]')
        .replaceAll('P0 = 1 - ', 'P₀ = 1 - ρ')
        .replaceAll('Ls = / (1 - )', 'L_s = ρ / (1 - ρ)');

    // 1. Strip raw question prefixes like Q101., Q.101, 0101., 083.
    s = s.replaceAll(RegExp(r'^(?:Q\.?\s*\d+[\.,:]?\s*|\d{3,4}\.\s*)'), '');

    // 2. Remove LaTeX inline enclosures $...$, $$...$$, \(...\), \[...\]
    s = s.replaceAll(RegExp(r'\$\$|\$|\\\(|\\\)|\\\[|\\\]'), '');

    // 3. LaTeX formatting commands like \text{...}, \mathrm{...}, \mathbf{...}
    s = s.replaceAllMapped(RegExp(r'\\(?:text|mathrm|mathbf|mathit|underline)\{([^}]+)\}'), (m) => m.group(1)!);

    // 4. Fractions & Square Roots
    s = s.replaceAllMapped(RegExp(r'\\frac\s*\{([^}]+)\}\s*\{([^}]+)\}'), (m) => '(${m.group(1)} / ${m.group(2)})');
    s = s.replaceAllMapped(RegExp(r'\\sqrt\[([^\]]+)\]\{([^}]+)\}'), (m) => '${_toSuper(m.group(1)!)}√(${m.group(2)})');
    s = s.replaceAllMapped(RegExp(r'\\sqrt\{([^}]+)\}'), (m) => '√(${m.group(1)})');

    // 5. Greek Letters & Special Symbols
    s = s
        .replaceAll(r'\alpha', 'α')
        .replaceAll(r'\beta', 'β')
        .replaceAll(r'\gamma', 'γ')
        .replaceAll(r'\Gamma', 'Γ')
        .replaceAll(r'\delta', 'δ')
        .replaceAll(r'\Delta', 'Δ')
        .replaceAll(r'\epsilon', 'ε')
        .replaceAll(r'\varepsilon', 'ε')
        .replaceAll(r'\zeta', 'ζ')
        .replaceAll(r'\eta', 'η')
        .replaceAll(r'\theta', 'θ')
        .replaceAll(r'\Theta', 'Θ')
        .replaceAll(r'\iota', 'ι')
        .replaceAll(r'\kappa', 'κ')
        .replaceAll(r'\lambda', 'λ')
        .replaceAll(r'\Lambda', 'Λ')
        .replaceAll(r'\mu', 'μ')
        .replaceAll(r'\nu', 'ν')
        .replaceAll(r'\xi', 'ξ')
        .replaceAll(r'\pi', 'π')
        .replaceAll(r'\Pi', 'Π')
        .replaceAll(r'\rho', 'ρ')
        .replaceAll(r'\sigma', 'σ')
        .replaceAll(r'\Sigma', 'Σ')
        .replaceAll(r'\tau', 'τ')
        .replaceAll(r'\upsilon', 'υ')
        .replaceAll(r'\phi', 'ϕ')
        .replaceAll(r'\Phi', 'Φ')
        .replaceAll(r'\chi', 'χ')
        .replaceAll(r'\psi', 'ψ')
        .replaceAll(r'\Psi', 'Ψ')
        .replaceAll(r'\omega', 'ω')
        .replaceAll(r'\Omega', 'Ω')
        .replaceAll(r'\degree', '°')
        .replaceAll(r'^\circ', '°')
        .replaceAll(r'\infty', '∞')
        .replaceAll(r'\partial', '∂')
        .replaceAll(r'\int', '∫')
        .replaceAll(r'\sum', '∑')
        .replaceAll(r'\prod', '∏')
        .replaceAll(r'\nabla', '∇');

    // 6. Operators & Relations
    s = s
        .replaceAll(r'\times', '×')
        .replaceAll(r'\cdot', '·')
        .replaceAll(r'\div', '÷')
        .replaceAll(r'\pm', '±')
        .replaceAll(r'\mp', '∓')
        .replaceAll(r'\leq', '≤')
        .replaceAll(r'\le', '≤')
        .replaceAll(r'\geq', '≥')
        .replaceAll(r'\ge', '≥')
        .replaceAll(r'\neq', '≠')
        .replaceAll(r'\approx', '≈')
        .replaceAll(r'\propto', '∝')
        .replaceAll('+/-', '±')
        .replaceAll('+ -', '±')
        .replaceAll('<=', '≤')
        .replaceAll('>=', '≥')
        .replaceAll('!=', '≠');

    // 7. Superscripts (^2, ^3, ^{(γ-1)/γ}, ^{...}, ^T, etc.)
    s = s.replaceAllMapped(RegExp(r'\^\{([^{}]+)\}'), (m) => _toSuper(m.group(1)!));
    s = s.replaceAllMapped(RegExp(r'\^([0-9\+\-nixtT°γ-ωa-zA-Z\.]{1,8})'), (m) => _toSuper(m.group(1)!));

    // 8. Subscripts (_1, _2, _{max}, _{min}, _{cr}, _{in}, etc.)
    s = s.replaceAllMapped(RegExp(r'_\{([^{}]+)\}'), (m) => _toSub(m.group(1)!));
    s = s.replaceAllMapped(RegExp(r'_([0-9a-zA-Z\+\-γ-ω]{1,8})'), (m) => _toSub(m.group(1)!));

    // 9. Clean up extra spaces
    s = s.replaceAll(RegExp(r' {2,}'), ' ').trim();

    return s;
  }
}
