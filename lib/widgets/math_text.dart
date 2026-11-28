import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import '../utils/math_formatter.dart';

/// Helper to convert ASCII, Unicode, or raw TeX math strings into standard LaTeX for [Math.tex]
class MathTexConverter {
  /// Converts ASCII, Unicode, or raw TeX math text into a valid LaTeX TeX string
  static String toTex(String input) {
    if (input.trim().isEmpty) return input;
    String s = input.trim();

    // Remove surrounding LaTeX delimiters if present
    if (s.startsWith(r'$$') && s.endsWith(r'$$') && s.length > 4) {
      s = s.substring(2, s.length - 2).trim();
    } else if (s.startsWith(r'$') && s.endsWith(r'$') && s.length > 2) {
      s = s.substring(1, s.length - 1).trim();
    } else if (s.startsWith(r'\(') && s.endsWith(r'\)') && s.length > 4) {
      s = s.substring(2, s.length - 2).trim();
    } else if (s.startsWith(r'\[') && s.endsWith(r'\]') && s.length > 4) {
      s = s.substring(2, s.length - 2).trim();
    }

    // Replace unicode superscripts & subscripts with TeX syntax
    s = _convertUnicodeSuperSub(s);

    // Pre-fix known damaged or mangled equation patterns
    s = s
        .replaceAll('0.5 (V / 2g)', r'0.5 \frac{V^2}{2g}')
        .replaceAll('0.5 V / 2g', r'0.5 \frac{V^2}{2g}')
        .replaceAll('0.5 V^2 / 2g', r'0.5 \frac{V^2}{2g}')
        .replaceAll('0.5 V²/2g', r'0.5 \frac{V^2}{2g}')
        .replaceAll('(V - V) / 2g', r'\frac{(V_1 - V_2)^2}{2g}')
        .replaceAll('hL = (V - V) / 2g', r'h_L = \frac{(V_1 - V_2)^2}{2g}')
        .replaceAll('h_L = (V - V) / 2g', r'h_L = \frac{(V_1 - V_2)^2}{2g}')
        .replaceAll('h_e = (V - V) / 2g', r'h_e = \frac{(V_1 - V_2)^2}{2g}')
        .replaceAll('(V/2g) - (V/2g)', r'\frac{V_1^2}{2g} - \frac{V_2^2}{2g}')
        .replaceAll('hf = fLV / 2gd', r'h_f = \frac{f L V^2}{2gD}')
        .replaceAll('hf = fLV^2/2gD', r'h_f = \frac{fLV^2}{2gD}')
        .replaceAll('f = 64/Re', r'f = \frac{64}{Re}')
        .replaceAll('f = 0.316/Re^0.25', r'f = \frac{0.316}{Re^{0.25}}')
        .replaceAll('h_e = (V_1-V_2)^2/2g', r'h_e = \frac{(V_1-V_2)^2}{2g}')
        .replaceAll('h_c = V_2^2/2g (1/C_c - 1)^2', r'h_c = \frac{V_2^2}{2g}\left(\frac{1}{C_c}-1\right)^2')
        .replaceAll('h_c = V_2^2/2g(1/C_c - 1)^2', r'h_c = \frac{V_2^2}{2g}\left(\frac{1}{C_c}-1\right)^2')
        .replaceAll('h_i = 0.5V^2/2g', r'h_i = 0.5\frac{V^2}{2g}')
        .replaceAll('h_o = V^2/2g', r'h_o = \frac{V^2}{2g}')
        .replaceAll('z+P/\rho g', r'z+\frac{P}{\rho g}')
        .replaceAll('z + P/\rho g', r'z+\frac{P}{\rho g}')
        .replaceAll('z+P/\rho g+V^2/2g', r'z+\frac{P}{\rho g}+\frac{V^2}{2g}')
        .replaceAll('z + P/\rho g + V^2/2g', r'z+\frac{P}{\rho g}+\frac{V^2}{2g}')
        .replaceAll('Q=Q_1+Q_2', r'Q=Q_1+Q_2')
        .replaceAll(r'\Delta P=\rho CV', r'\Delta P=\rho CV')
        .replaceAll('ΔP = ρCV', r'\Delta P=\rho CV')
        .replaceAll('ΔP = ρ C V', r'\Delta P=\rho CV');

    // Replace Greek unicode characters with LaTeX macros
    s = s
        .replaceAll('α', r'\alpha ')
        .replaceAll('β', r'\beta ')
        .replaceAll('γ', r'\gamma ')
        .replaceAll('Γ', r'\Gamma ')
        .replaceAll('δ', r'\delta ')
        .replaceAll('Δ', r'\Delta ')
        .replaceAll('ε', r'\epsilon ')
        .replaceAll('ζ', r'\zeta ')
        .replaceAll('η', r'\eta ')
        .replaceAll('θ', r'\theta ')
        .replaceAll('Θ', r'\Theta ')
        .replaceAll('κ', r'\kappa ')
        .replaceAll('λ', r'\lambda ')
        .replaceAll('μ', r'\mu ')
        .replaceAll('ν', r'\nu ')
        .replaceAll('ξ', r'\xi ')
        .replaceAll('π', r'\pi ')
        .replaceAll('ρ', r'\rho ')
        .replaceAll('σ', r'\sigma ')
        .replaceAll('Σ', r'\Sigma ')
        .replaceAll('τ', r'\tau ')
        .replaceAll('ϕ', r'\phi ')
        .replaceAll('ψ', r'\psi ')
        .replaceAll('ω', r'\omega ')
        .replaceAll('Ω', r'\Omega ');

    // Convert simple division fraction patterns if not already LaTeX \frac
    if (!s.contains(r'\frac') && s.contains('/') && !s.contains('\n')) {
      s = _convertSlashFractionToTex(s);
    }

    return s;
  }

  static String _convertUnicodeSuperSub(String input) {
    String s = input;
    s = s
        .replaceAll('⁰', '^0')
        .replaceAll('¹', '^1')
        .replaceAll('²', '^2')
        .replaceAll('³', '^3')
        .replaceAll('⁴', '^4')
        .replaceAll('⁵', '^5')
        .replaceAll('⁶', '^6')
        .replaceAll('⁷', '^7')
        .replaceAll('⁸', '^8')
        .replaceAll('⁹', '^9')
        .replaceAll('⁺', '^+')
        .replaceAll('⁻', '^-')
        .replaceAll('ⁿ', '^n')
        .replaceAll('ⁱ', '^i')
        .replaceAll('ˣ', '^x')
        .replaceAll('ᵗ', '^t')
        .replaceAll('ᵀ', '^T')
        .replaceAll('⁰˙²⁵', '^{0.25}');

    s = s
        .replaceAll('₀', '_0')
        .replaceAll('₁', '_1')
        .replaceAll('₂', '_2')
        .replaceAll('₃', '_3')
        .replaceAll('₄', '_4')
        .replaceAll('₅', '_5')
        .replaceAll('₆', '_6')
        .replaceAll('₇', '_7')
        .replaceAll('₈', '_8')
        .replaceAll('₉', '_9')
        .replaceAll('ₐ', '_a')
        .replaceAll('ₑ', '_e')
        .replaceAll('ₕ', '_h')
        .replaceAll('ᵢ', '_i')
        .replaceAll('ⱼ', '_j')
        .replaceAll('ₖ', '_k')
        .replaceAll('ₗ', '_l')
        .replaceAll('ₘ', '_m')
        .replaceAll('ₙ', '_n')
        .replaceAll('ₒ', '_o')
        .replaceAll('ₚ', '_p')
        .replaceAll('ᵣ', '_r')
        .replaceAll('ₛ', '_s')
        .replaceAll('ₜ', '_t')
        .replaceAll('ᵤ', '_u')
        .replaceAll('ᵥ', '_v')
        .replaceAll('ₓ', '_x')
        .replaceAll('ᵧ', '_y');

    return s;
  }

  static String _convertSlashFractionToTex(String s) {
    final fracRegex = RegExp(r'([\w\(\)\^_\-\+\.]+)\s*\/\s*([\w\(\)\^_\-\+\.]+)');
    if (fracRegex.hasMatch(s)) {
      return s.replaceAllMapped(fracRegex, (m) {
        final num = m.group(1)!.trim();
        final den = m.group(2)!.trim();
        if (num.contains(r'\') || den.contains(r'\') || num.contains('=') || den.contains('=')) {
          return m.group(0)!;
        }
        return '\\frac{$num}{$den}';
      });
    }
    return s;
  }

  /// Checks if a string contains mathematical equations, LaTeX, superscripts, subscripts, or fractions
  static bool containsMath(String text) {
    if (text.isEmpty) return false;

    if (text.contains(r'\frac') ||
        text.contains(r'\sqrt') ||
        text.contains(r'\left') ||
        text.contains(r'\right') ||
        text.contains(r'\rho') ||
        text.contains(r'\Delta') ||
        text.contains(r'\sigma') ||
        text.contains(r'\tau') ||
        text.contains(r'\theta') ||
        text.contains(r'\pi') ||
        text.contains(r'\mu') ||
        text.contains(r'\alpha') ||
        text.contains(r'\beta') ||
        text.contains(r'\gamma') ||
        text.contains(r'\lambda') ||
        text.contains(r'\omega') ||
        text.contains(r'\degree') ||
        text.contains(r'$') ||
        text.contains(r'\(') ||
        text.contains(r'\[')) {
      return true;
    }

    final mathPatterns = [
      RegExp(r'\b[A-Za-z0-9_]+\s*=\s*[\w\s\+\-\*\/\^\(\)\\]+'), // e.g. h_f = ..., Q = ..., f = ...
      RegExp(r'\b\w+_[0-9a-zA-Z]+\b'), // e.g. V_1, V_2, h_f, Q_1
      RegExp(r'\b\w+\^[0-9a-zA-Z\.\{\}]+\b'), // e.g. V^2, Re^0.25
      RegExp(r'[⁰¹²³⁴⁵⁶⁷⁸⁹₀₁₂₃₄₅₆₇₈₉]'), // unicode super/sub
      RegExp(r'[αβγδεζηθικλμνξπρστυϕχψωΔΓΘΛΞΠΣΦΨΩ]'), // greek letters
    ];

    for (final pattern in mathPatterns) {
      if (pattern.hasMatch(text)) return true;
    }

    return false;
  }
}

/// A reusable Flutter widget that renders mathematical equations using [flutter_math_fork].
/// Supports LaTeX equations, inline equations, fractions, powers, subscripts, superscripts, and Greek symbols.
class MathText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign textAlign;
  final Color? color;
  final double? fontSize;
  final FontWeight? fontWeight;
  final int? maxLines;
  final TextOverflow overflow;
  final bool isSelectable;

  const MathText(
    this.text, {
    super.key,
    this.style,
    this.textAlign = TextAlign.start,
    this.color,
    this.fontSize,
    this.fontWeight,
    this.maxLines,
    this.overflow = TextOverflow.clip,
    this.isSelectable = false,
  });

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final defaultColor = color ?? style?.color ?? (theme.brightness == Brightness.dark ? Colors.white : Colors.black87);
    final effectiveStyle = (style ?? const TextStyle()).copyWith(
      color: defaultColor,
      fontSize: fontSize ?? style?.fontSize ?? 15,
      fontWeight: fontWeight ?? style?.fontWeight,
    );

    // If pure math expression or standalone equation
    if (_isPureEquation(text)) {
      return _buildMathWidget(text, effectiveStyle, context);
    }

    // If mixed text + math (e.g. Gujarati text + embedded formula)
    final segments = _parseSegments(text);
    if (segments.length == 1 && !segments.first.isMath) {
      final formattedText = MathFormatter.format(text);
      return Text(
        formattedText,
        style: effectiveStyle,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow,
      );
    }

    return Wrap(
      alignment: _wrapAlignmentFromTextAlign(textAlign),
      crossAxisAlignment: WrapCrossAlignment.center,
      children: segments.map((seg) {
        if (seg.isMath) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2.0),
            child: _buildMathWidget(seg.content, effectiveStyle, context),
          );
        } else {
          final formatted = MathFormatter.format(seg.content);
          return Text(
            formatted,
            style: effectiveStyle,
            textAlign: textAlign,
          );
        }
      }).toList(),
    );
  }

  bool _isPureEquation(String rawText) {
    final s = rawText.trim();
    if (s.isEmpty) return false;

    // Check explicit delimiters
    if ((s.startsWith(r'$') && s.endsWith(r'$')) ||
        (s.startsWith(r'\(') && s.endsWith(r'\)')) ||
        (s.startsWith(r'\[') && s.endsWith(r'\]'))) {
      return true;
    }

    // Check if entire text is a math formula like h_f = ..., f = ..., h_e = ..., z + P/..., Q = Q_1 + Q_2
    if (RegExp(r'^\s*\\(?:frac|sqrt|[a-zA-Z]+)\b').hasMatch(s) ||
        RegExp(r'^\s*[a-zA-Zα-ωΑ-Ω_\^0-9\(\)\{\}\+\-\*\/\=\.\,\\\s\s]+$').hasMatch(s) &&
            MathTexConverter.containsMath(s) &&
            !s.contains(RegExp(r'[\u0A80-\u0AFF]'))) { // Not Gujarati prose
      return true;
    }

    return false;
  }

  Widget _buildMathWidget(String rawMathStr, TextStyle mathStyle, BuildContext context) {
    final texStr = MathTexConverter.toTex(rawMathStr);

    try {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Math.tex(
          texStr,
          textStyle: mathStyle,
          mathStyle: MathStyle.display,
          onErrorFallback: (err) {
            // Fallback for invalid LaTeX syntax
            return Text(
              MathFormatter.format(rawMathStr),
              style: mathStyle,
            );
          },
        ),
      );
    } catch (_) {
      return Text(
        MathFormatter.format(rawMathStr),
        style: mathStyle,
      );
    }
  }

  WrapAlignment _wrapAlignmentFromTextAlign(TextAlign align) {
    switch (align) {
      case TextAlign.center:
        return WrapAlignment.center;
      case TextAlign.right:
      case TextAlign.end:
        return WrapAlignment.end;
      default:
        return WrapAlignment.start;
    }
  }

  List<_TextSegment> _parseSegments(String rawText) {
    final List<_TextSegment> result = [];

    // Regex for $...$, \(...\), \[...\], or LaTeX \frac{...}{...} / equations
    final regex = RegExp(
      r'(\$\$[\s\S]+?\$\$|\$[^$]+?\$|\\\[[\s\S]+?\\\]|\\\([\s\S]+?\\\)|\\frac\{[^{}]+\}\{[^{}]+\}|[a-zA-Z_0-9α-ω]+\s*=\s*\\?[a-zA-Z0-9_\^/\\\{\}\+\-\*\(\)\.]+|\b(?:h_f|h_e|h_c|h_i|h_o|Q_1|Q_2|Re|\Delta P|P/\\rho g)\b)',
    );

    int lastMatchEnd = 0;
    for (final match in regex.allMatches(rawText)) {
      if (match.start > lastMatchEnd) {
        final textPart = rawText.substring(lastMatchEnd, match.start);
        if (textPart.isNotEmpty) {
          result.add(_TextSegment(textPart, false));
        }
      }

      final mathPart = match.group(0)!;
      result.add(_TextSegment(mathPart, true));
      lastMatchEnd = match.end;
    }

    if (lastMatchEnd < rawText.length) {
      final remaining = rawText.substring(lastMatchEnd);
      if (remaining.isNotEmpty) {
        result.add(_TextSegment(remaining, false));
      }
    }

    if (result.isEmpty) {
      result.add(_TextSegment(rawText, false));
    }

    return result;
  }
}

class _TextSegment {
  final String content;
  final bool isMath;
  _TextSegment(this.content, this.isMath);
}
