// lib/widgets/math_markdown.dart
// v20 — FIXES:
//   • _isPureCodeLine: لا يتعرف على أسطر math/stats كـ code
//   • _autoWrapPlainMath: يتعرف على نمط "= expr → y = val"
//   • _reformatStatisticsOutput: أقوى تصحيح للـ plain text paragraphs
//   • كل تعديلات v16 محتفظ بيها

import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:markdown/markdown.dart' as md;

// ─────────────────────────────────────────────────────────────
//  Code Block Builder — always LTR
// ─────────────────────────────────────────────────────────────

class _CodeBlockBuilder extends MarkdownElementBuilder {
  final TextStyle baseStyle;
  final Color accentColor;
  _CodeBlockBuilder({required this.baseStyle, required this.accentColor});

  @override
  Widget? visitElementAfter(md.Element element, TextStyle? preferredStyle) {
    final code = element.textContent.trimRight();
    if (code.isEmpty) return const SizedBox.shrink();
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: accentColor.withOpacity(0.06),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: accentColor.withOpacity(0.15)),
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SelectableText(
            code,
            style: baseStyle.copyWith(
              fontFamily: 'monospace',
              fontSize: 13,
              height: 1.6,
              color: accentColor,
            ),
            textDirection: TextDirection.ltr,
          ),
        ),
      ),
    );
  }
}

Widget _directedMarkdown(
  String data,
  MarkdownStyleSheet sheet,
  TextStyle baseStyle,
  Color accentColor,
) {
  final dir = _detectDirection(data);
  return Directionality(
    textDirection: dir,
    child: MarkdownBody(
      data: data,
      styleSheet: sheet,
      selectable: true,
      softLineBreak: true,
      builders: {
        'code': _CodeBlockBuilder(baseStyle: baseStyle, accentColor: accentColor),
        'pre':  _CodeBlockBuilder(baseStyle: baseStyle, accentColor: accentColor),
      },
    ),
  );
}

// ─────────────────────────────────────────────────────────────
//  [v16] COMPREHENSIVE language detection — 30+ languages
// ─────────────────────────────────────────────────────────────

String _detectLang(String code) {
  if (RegExp(r'\b(cout\s*<<|cin\s*>>|endl\b|namespace\s+std|#include\s*<\w|printf\s*\(|scanf\s*\()').hasMatch(code)) return 'cpp';
  if (RegExp(r'#include\s*[<"]').hasMatch(code)) return 'cpp';
  if (RegExp(r'\b(malloc|free|sizeof|typedef\s+struct|NULL\b)\b').hasMatch(code)) return 'c';
  if (RegExp(r'\b(def\s+\w|import\s+\w|from\s+\w+\s+import|print\s*\(|elif\b|range\s*\(|lambda\s+\w|__name__|__init__)').hasMatch(code)) return 'python';
  if (RegExp(r'\b(interface\s+\w|type\s+\w+\s*=|readonly\s+\w|:\s*(string|number|boolean|void|any)\b)').hasMatch(code)) return 'typescript';
  if (RegExp(r'\b(const\s+\w|let\s+\w|var\s+\w|function\s+\w|=>\s*\{|document\.|console\.|require\s*\(|module\.exports)').hasMatch(code)) return 'javascript';
  if (RegExp(r'\b(public\s+class|private\s+\w|protected\s+\w|void\s+\w|System\.out|@Override|extends\s+\w|implements\s+\w|new\s+\w+\s*\()').hasMatch(code)) return 'java';
  if (RegExp(r'\b(fun\s+\w|val\s+\w|var\s+\w+\s*:|data\s+class|companion\s+object|println\s*\(|\.let\s*\{|\.also\s*\{)').hasMatch(code)) return 'kotlin';
  if (RegExp(r'\b(func\s+\w|var\s+\w+\s*:|let\s+\w+\s*:|guard\s+let|if\s+let|print\s*\(|@IBOutlet|UIViewController)').hasMatch(code)) return 'swift';
  if (RegExp(r'\b(fn\s+\w|let\s+mut\s+\w|impl\s+\w|pub\s+fn|use\s+std::|println!\s*\(|vec!\[|match\s+\w+\s*\{|Some\(|None\b|Ok\(|Err\()').hasMatch(code)) return 'rust';
  if (RegExp(r'\b(func\s+\w|package\s+\w|import\s+"|fmt\.|go\s+func|chan\s+\w|goroutine|:=\s*\w|var\s+\w+\s+\w)').hasMatch(code)) return 'go';
  if (RegExp(r'\b(namespace\s+\w|using\s+System|Console\.|public\s+class|private\s+void|List<|Dictionary<|async\s+Task|await\s+\w)').hasMatch(code)) return 'csharp';
  if (RegExp(r'(<\?php|\$\w+\s*=|echo\s+|->|\barray\s*\(|\bforeach\s*\(|\bfunction\s+\w)').hasMatch(code)) return 'php';
  if (RegExp(r'\b(def\s+\w|end\b|puts\s+|attr_accessor|require\s+|\.each\s*\{|do\s*\||\bnil\b|\.freeze)').hasMatch(code)) return 'ruby';
  if (RegExp(r'(<-\s*\w|%>%|library\s*\(|\bdata\.frame\s*\(|\bggplot\s*\(|lm\s*\()').hasMatch(code)) return 'r';
  if (RegExp(r'\b(function\s+\[|end\b|disp\s*\(|fprintf\s*\(|zeros\s*\(|ones\s*\(|linspace\s*\(|plot\s*\()').hasMatch(code)) return 'matlab';
  if (RegExp(r'(#!/bin/bash|#!/bin/sh|\$\{|\becho\s+|\bfi\b|\bthen\b|\bdo\b|\bdone\b|\[\s*-[a-z]\s+)').hasMatch(code)) return 'bash';
  if (RegExp(r'(\$\w+\s*=|Write-Host|Get-\w+|Set-\w+|\-eq\b|\-ne\b|foreach\s*\()').hasMatch(code)) return 'powershell';
  if (RegExp(r'\b(SELECT\s+|INSERT\s+INTO|UPDATE\s+\w+\s+SET|DELETE\s+FROM|CREATE\s+TABLE|ALTER\s+TABLE|DROP\s+TABLE|JOIN\s+\w|WHERE\s+\w|GROUP\s+BY|ORDER\s+BY)').hasMatch(code)) return 'sql';
  if (RegExp(r'<(!DOCTYPE|html|head|body|div|span|script|style|link|meta|p\b|h[1-6]\b|a\s|img\s)[\s>]').hasMatch(code)) return 'html';
  if (RegExp(r'(\{[\s\S]*?:\s*[\s\S]*?;|\$\w+\s*:|@mixin\s+\w|@include\s+\w|@media\s*\()').hasMatch(code)) return 'css';
  if (RegExp(r'\b(Widget\b|StatelessWidget|StatefulWidget|BuildContext|Scaffold\b|Column\b|Row\b|Container\b|final\s+\w+\s*=|void\s+main\s*\(\s*\))').hasMatch(code)) return 'dart';
  if (RegExp(r'\b(object\s+\w|trait\s+\w|case\s+class|extends\s+\w|override\s+def|implicit\s+\w|println\s*\()').hasMatch(code)) return 'scala';
  if (RegExp(r'(\bmodule\s+\w|\bwhere\b|\blet\s+\w+\s*=|\bdo\b|\bIO\s+\(|\bmaybe\b|::\s*\w+\s*->)').hasMatch(code)) return 'haskell';
  if (RegExp(r'\b(local\s+\w|function\s+\w|end\b|print\s*\(|require\s*\(|table\.|io\.|os\.)').hasMatch(code)) return 'lua';
  if (RegExp(r'\b(mov\s+|push\s+|pop\s+|call\s+|ret\b|int\s+0x|xor\s+|cmp\s+|jmp\s+|lea\s+)').hasMatch(code)) return 'asm';
  if (RegExp(r'(^---$|^\s{2,}\w+:\s|\bfalse\b|\btrue\b|\bnull\b)').hasMatch(code)) return 'yaml';
  if (RegExp(r'^\s*\{[\s\S]*"[\w]+"\s*:\s*').hasMatch(code)) return 'json';
  if (RegExp(r'^#{1,6}\s+\w').hasMatch(code)) return 'markdown';
  if (RegExp(r'#include').hasMatch(code)) return 'cpp';
  return '';
}

// ─────────────────────────────────────────────────────────────
//  Inline code start patterns
// ─────────────────────────────────────────────────────────────

final _inlineCodeStartPattern = RegExp(
  r'(?<!\w)('
  r'for\s+\w|while\s+\w|if\s+\w|def\s+\w|class\s+\w|import\s+\w|from\s+\w|'
  r'print\s*\(|return\s+\w|lambda\s+\w|'
  r'let\s+\w|const\s+\w|var\s+\w|function\s+\w|'
  r'cout\s*<<|cin\s*>>|#include\s*[<"]|using\s+namespace|'
  r'echo\s+|#\s*\w|'
  r'SELECT\s+|INSERT\s+|UPDATE\s+|DELETE\s+|CREATE\s+|'
  r'fn\s+\w|func\s+\w|pub\s+fn|'
  r'puts\s+|fun\s+\w'
  r')',
);

// ─────────────────────────────────────────────────────────────
//  Pure-code line keywords
// ─────────────────────────────────────────────────────────────

final _pureCodeKeywords = RegExp(
  r'^('
  r'import |from |def |class |elif |else:|print\(|lambda |'
  r'function |const |let |var |export |require\(|module\.|'
  r'#include|#define|#ifndef|#ifdef|#endif|#pragma|'
  r'cout\s*<<|cin\s*>>|int\s+main|using\s+namespace|std::|printf\s*\(|'
  r'public |private |protected |static |void |override |abstract |'
  r'fun\s+\w|data\s+class|companion\s+object|'
  r'echo |fi\b|then\b|done\b|elif\s|#!/|'
  r'SELECT |INSERT |UPDATE |DELETE |CREATE |ALTER |DROP |'
  r'func\s+\w|fn\s+\w|pub\s+fn|use\s+std::|impl\s+\w|'
  r'<\?php|\$\w+\s*=|namespace\s+\w|'
  r'puts |attr_|require |'
  r'package |return |throw |catch |finally |'
  r')',
);

bool _isPureCodeLine(String line) {
  final trimmed = line.trim();
  if (trimmed.isEmpty || trimmed.startsWith('```')) return false;
  if (RegExp(r'`[^`\n]+`').hasMatch(trimmed)) return false;

  // [fix] تعليقات الكود (// أو -- أو #) تتحسب كود حتى لو شرحها عربي
  if (RegExp(r'^(//|--|#)\s').hasMatch(trimmed)) return true;

  // [v21] أي سطر فيه $ → math مش code
  if (trimmed.contains(r'$')) return false;

  // [v21] table separator line → مش code
  if (RegExp(r'^\|[-| :]+\|$').hasMatch(trimmed)) return false;

  // [v20] أسطر فيها → أو ⟹ أو ⟶ → مش code (نتائج math)
  if (RegExp(r'[→⟹⟶]').hasMatch(trimmed)) return false;

  // [v20] سطر بيبدأ بـ = ومفيهوش keywords برمجية → math مش code
  if (trimmed.startsWith('=') &&
      !RegExp(r'=\s*(true|false|null|new\s+\w|"[^"]*")').hasMatch(trimmed)) {
    return false;
  }

  // [v20] نمط إحصائي: "Mean = ... = value" أو "Variance = ..."
  if (RegExp(
    r'^(Mean|Median|Variance|Std|Correlation|Sum|Range|Mode|SS\w+|R²|'
    r'المتوسط|الوسيط|التباين|الانحراف)\s*[=:]',
    caseSensitive: false,
  ).hasMatch(trimmed)) return false;

  // [v20] نمط حسابي بحت: أرقام + عمليات + يساوي = مش code
  if (RegExp(r'^[\d\s\(\[\{+\-*/^.,\\]+[=]\s*[\d.]+\s*$').hasMatch(trimmed) &&
      !RegExp(r'[a-zA-Z_]\w*\s*[\(=]').hasMatch(trimmed)) return false;

  // special chars لوحدهم مش code
  if (RegExp(r'^[\\()\[\]{}\s\$]+$').hasMatch(trimmed)) return false;
  if (trimmed.length <= 4 && RegExp(r'^[\W_]+$').hasMatch(trimmed)) return false;
  if (RegExp(r'^\$\s*$').hasMatch(trimmed)) return false;
  if (RegExp(r'^[{}]\s*$').hasMatch(trimmed)) return false;

  if (RegExp(r'^\$[A-Za-z_]\w*').hasMatch(trimmed)) return false;

// [v22] Arabic ratio check — أكثر صرامة
final arCount     = RegExp(r'[\u0600-\u06FF]').allMatches(trimmed).length;
final letterCount = RegExp(r'[A-Za-z\u0600-\u06FF]').allMatches(trimmed).length;
if (letterCount > 0 && arCount / letterCount > 0.25) return false;
// [v22] لو فيه كلمة عربية واحدة على الأقل مع نص إنجليزي → مش code
if (arCount >= 1 && RegExp(r'[A-Za-z]{2,}').hasMatch(trimmed)) return false;
  // أرقام ضرب مش code
  if (RegExp(r'^\d+\s*[x×*]\s*\d+\s*=\s*\d+').hasMatch(trimmed)) return false;
  // output pattern مش code
  if (RegExp(r'^\d[\d\s\t×*=\\\w]+\d$').hasMatch(trimmed) &&
      !RegExp(r'[a-zA-Z_]\w*\s*[\(=]').hasMatch(trimmed)) return false;

  if (RegExp(r'^\*{1,2}[^*]+\*{1,2}$').hasMatch(trimmed)) return false;

  if (RegExp(r'\$\$?').hasMatch(trimmed) &&
      !RegExp(r'\b(cout|cin|printf|echo)\b').hasMatch(trimmed)) {
    if (RegExp(r'\\\w').hasMatch(trimmed)) return false;
  }

  return _pureCodeKeywords.hasMatch(trimmed) ||
      RegExp(r'(\b[a-zA-Z_]\w*\s*=\s*\w)|(\b[a-zA-Z_]\w*\s*\(.*\))|([{};]\s*$)')
          .hasMatch(trimmed);
}

// ─────────────────────────────────────────────────────────────
//  COMPREHENSIVE LaTeX math normalization
// ─────────────────────────────────────────────────────────────

String _normalizeDelimiters(String text) {
  // [v23] إصلاح \frac{1}{n} اللي بيتقسم على سطرين
  text = text.replaceAllMapped(
    RegExp(r'^(\s*)(\d+)\s*\n(\s*)(=\s*[\d.+\-*/\s()\[\]]+)', multiLine: true),
    (m) {
      final num  = (m[2] ?? '').trim();
      final expr = (m[4] ?? '').trim();
      if (int.tryParse(num) != null && int.parse(num) < 10) {
        return '${m[1]}\$\$\\frac{$num}{n} $expr\$\$\n';
      }
      return m[0] ?? '';
    },
  );

  text = text.replaceAll(
    RegExp(
      r'\\begin\{(?:table|figure)\}[\s\S]*?\\end\{(?:table|figure)\}',
      multiLine: true,
    ),
    '',
  );
  text = text.replaceAll(RegExp(r'\\(?:centering|caption|label)\{[^}]*\}'), '');
  text = text.replaceAll(RegExp(r'\\centering\b'), '');

  // [v21] سطر بيبدأ بـ LaTeX command مباشرة من غير $$ → لفّه
  text = text.replaceAllMapped(
    RegExp(
      r'^[ \t]*'
      r'(\\(?:int|iint|iiint|oint|sum|prod|lim|sup|inf|'
      r'frac|dfrac|tfrac|sqrt|binom|'
      r'sin|cos|tan|cot|sec|csc|ln|log|exp|'
      r'det|dim|ker|rank|'
      r'vec|hat|bar|dot|ddot|tilde|overline|underline|widehat|widetilde|'
      r'left|right|'
      r'forall|exists|nabla|partial|'
      r'alpha|beta|gamma|delta|epsilon|zeta|eta|theta|iota|kappa|'
      r'lambda|mu|nu|xi|pi|rho|sigma|tau|upsilon|phi|chi|psi|omega|'
      r'Gamma|Delta|Theta|Lambda|Xi|Pi|Sigma|Upsilon|Phi|Psi|Omega)'
      r'\b.+)$',
      multiLine: true,
    ),
    (m) {
      final expr = (m[1] ?? '').trim();
      return '\$\$$expr\$\$';
    },
  );

  text = text.replaceAllMapped(
    RegExp(r'\\\[([\s\S]+?)\\\]', multiLine: true),
    (m) => '\n\$\$${(m[1] ?? '').trim()}\$\$\n',
  );

  text = text.replaceAllMapped(
    RegExp(
      r'\\begin\{(equation\*?|align\*?|aligned|gather\*?|multline\*?|'
      r'eqnarray\*?|flalign\*?|split|cases|'
      r'matrix|pmatrix|bmatrix|vmatrix|Vmatrix|Bmatrix|'
      r'array|subequations|'
      r'theorem|lemma|proof|corollary|proposition|definition|example|remark)\}'
      r'[\s\S]+?'
      r'\\end\{\1\}',
      multiLine: true,
    ),
    (m) => '\n\$\$${(m[0] ?? '').trim()}\$\$\n',
  );

  text = text.replaceAllMapped(
    RegExp(r'\\\((.+?)\\\)', dotAll: false),
    (m) => '\$${(m[1] ?? '').trim()}\$',
  );

  // [v21] تنظيف $$ المتكررة
  text = text.replaceAll(RegExp(r'\$\$\s*\$\$([^\$]*)?\$\$\s*\$\$'), '\$\$\$1\$\$');

  text = text.replaceAllMapped(
    RegExp(r'\$\$([^$]*)\$\$'),
    (m) {
      final inner = (m[1] ?? '').trim();
      return inner.isEmpty ? '' : '\$\$$inner\$\$';
    },
  );

  return text;
}
// ─────────────────────────────────────────────────────────────
//  Bare math expressions auto-wrap
// ─────────────────────────────────────────────────────────────
String _normalizeBaremath(String text) {
  // [v23] أنماط dP/dt و d²y/dx² و P(t) = expr
  text = text.replaceAllMapped(
    RegExp(
      r'(?<!\$)(?<![`])\b'
      r'(d(?:\^?\d+)?[A-Za-z]\/d[A-Za-z](?:\^?\d+)?(?:\s*=\s*[^.\n،؟!]+)?'
      r'|[A-Za-z]\([A-Za-z0-9]*\)\s*=\s*[^.\n،؟!]+)'
      r'(?!\$)(?![`])',
    ),
    (m) => '\$${m[0]}\$',
  );

  // [v21] standalone LaTeX expressions
  text = text.replaceAllMapped(
    RegExp(
      r'^(?!\s*\$\$)(\s*)(\\(?:int|iint|iiint|oint|sum|prod|lim|inf|sup|'
      r'frac|dfrac|tfrac|sqrt|binom|left|right|'
      r'sin|cos|tan|ln|log|exp|det|dim|ker|'
      r'vec|hat|bar|dot|ddot|tilde|overline|underline)\b.*)',
      multiLine: true,
    ),
    (m) {
      final indent = m[1] ?? '';
      final expr   = (m[2] ?? '').trim();
      if (RegExp(r'[=]').hasMatch(expr)) return '${indent}\$\$$expr\$\$';
      return '$indent\$\$$expr\$\$';
    },
  );

  text = text.replaceAllMapped(
    RegExp(r'(?<![`\$])\b(dy\/dx|df\/dx|dz\/dt)\b(?![`\$])'),
    (m) => '\$${m[0]}\$',
  );
  text = text.replaceAllMapped(
    RegExp(
      r'(?<!\$)(?<![\\])\\(infty|alpha|beta|gamma|delta|theta|lambda|sigma|'
      r'omega|pi|mu|nu|xi|rho|tau|phi|psi|epsilon|zeta|eta)\b(?!\$)(?![{])',
    ),
    (m) => '\$\\${m[1]}\$',
  );
  return text;
}


// ─────────────────────────────────────────────────────────────
//  [v24] تحويل superscript/subscript يونيكود لصيغة LaTeX
// ─────────────────────────────────────────────────────────────
String _convertUnicodeScripts(String text) {
  const supMap = {
    '⁰': '0', '¹': '1', '²': '2', '³': '3', '⁴': '4',
    '⁵': '5', '⁶': '6', '⁷': '7', '⁸': '8', '⁹': '9',
    '⁺': '+', '⁻': '-', '⁼': '=', '⁽': '(', '⁾': ')',
  };
  const subMap = {
    '₀': '0', '₁': '1', '₂': '2', '₃': '3', '₄': '4',
    '₅': '5', '₆': '6', '₇': '7', '₈': '8', '₉': '9',
  };
  text = text.replaceAllMapped(
    RegExp('[⁰¹²³⁴⁵⁶⁷⁸⁹⁺⁻⁼⁽⁾]+'),
    (m) => '^{${m[0]!.split('').map((c) => supMap[c] ?? c).join()}}',
  );
  text = text.replaceAllMapped(
    RegExp('[₀₁₂₃₄₅₆₇₈₉]+'),
    (m) => '_{${m[0]!.split('').map((c) => subMap[c] ?? c).join()}}',
  );
  return text;
}

// ─────────────────────────────────────────────────────────────
//  [v24] لفّ جمل/عبارات رياضية مدمجة جوه فقرة طويلة من غير أسطر
//  (الحل الأساسي لمشكلة "كل حاجة سطر واحد" من الـ LLM)
// ─────────────────────────────────────────────────────────────
String _wrapEmbeddedMathClauses(String text) {
  final lines  = text.split('\n');
  final result = <String>[];
  bool inFence = false;

  for (final line in lines) {
    final trimmed = line.trim();

    if (trimmed.startsWith('```')) { inFence = !inFence; result.add(line); continue; }
    if (inFence) { result.add(line); continue; }
    if (trimmed.isEmpty ||
        trimmed.startsWith(r'$$') ||
        trimmed.startsWith('|') ||
        trimmed.startsWith('#')) {
      result.add(line);
      continue;
    }

    // قسّم على حدود الجمل (. ؟ !) مع الحفاظ على الفاصل
    final clauses = trimmed.split(RegExp(r'(?<=[.؟!])\s+'));
    final rebuilt = <String>[];

    for (final clauseRaw in clauses) {
      final clause = clauseRaw.trim();
      if (clause.isEmpty) continue;

      final hasMathSymbols = RegExp(
        r'[∫∑∏]|\^[\d{]|d[A-Za-z]\/d[A-Za-z]',
      ).hasMatch(clause);
      final alreadyWrapped = clause.contains(r'$');

      if (!hasMathSymbols || alreadyWrapped) {
        rebuilt.add(clause);
        continue;
      }

      // افصل أي label عربي في أول الجملة (زي "مثال تكاملي:") عن باقي المعادلة
      final colonMatch =
          RegExp(r'^([\u0600-\u06FF][^:：]*[:：])\s*(.+)$').firstMatch(clause);
      String label    = '';
      String mathPart = clause;
      if (colonMatch != null) {
        label    = colonMatch.group(1) ?? '';
        mathPart = (colonMatch.group(2) ?? '').trim();
      }

      if (mathPart.isEmpty) { rebuilt.add(clause); continue; }

      // لو الجزء الرياضي لسه فيه عربي كتير (>20%) → سيبه نص عادي
      final arInMath = RegExp(r'[\u0600-\u06FF]').allMatches(mathPart).length;
      if (arInMath / mathPart.length > 0.2) {
        rebuilt.add(clause);
        continue;
      }

      rebuilt.add(label.isEmpty ? '\$\$$mathPart\$\$' : '$label \$\$$mathPart\$\$');
    }

    result.add(rebuilt.join(' '));
  }

  return result.join('\n');
}
// ─────────────────────────────────────────────────────────────
//  _semicolonToNewlines
// ─────────────────────────────────────────────────────────────
String _semicolonToNewlines(String code) {
  // [v23] بدل فحص '\n' فقط، نفحص هل الكود
  // محتاج splitting فعلاً (سطر واحد طويل أو semicolons كتير)
  final trimmed = code.trim();
  
  // لو في \n بالفعل والكود منظم (كل ; عنده سطر جديد بعده) → ارجع
  if (code.contains('\n')) {
    final lines = code.split('\n').where((l) => l.trim().isNotEmpty).toList();
    final avgLen = lines.isEmpty ? 0 : 
        lines.map((l) => l.length).reduce((a, b) => a + b) / lines.length;
    // لو الأسطر معقولة (< 80 حرف متوسط) → مش محتاج splitting
    if (avgLen < 80) return code;
  }

  // [v23] محاولة regex أولاً للأنماط الشائعة قبل الـ char-by-char loop
  String result = code;

  // Java/C style: كسّر قبل keywords مهمة
  result = result.replaceAllMapped(
    RegExp(r'(\})\s*(else\s*\{|else\s+if\s*\()'),
    (m) => '${m[1]}\n${m[2]}',
  );
  result = result.replaceAllMapped(
    RegExp(r'(\))\s+(print\s*\(\s*\))'),
    (m) => '${m[1]}\n${m[2]}',
  );
  result = result.replaceAllMapped(
    RegExp(r'(\))\s+(print\s*\(|return\s+\w|for\s+\w|while\s+\w|if\s+\w|else:|def\s+\w|class\s+\w)'),
    (m) => '${m[1]}\n${m[2]}',
  );

  // [v23] لو الـ regex كفى والناتج منظم → ارجع
  if (result.contains('\n')) {
    final lines = result.split('\n').where((l) => l.trim().isNotEmpty).toList();
    final avgLen = lines.isEmpty ? 0 :
        lines.map((l) => l.length).reduce((a, b) => a + b) / lines.length;
    if (avgLen < 80) return result;
  }

  // [v23] char-by-char loop للباقي
  final lines       = <String>[];
  final buffer      = StringBuffer();
  int  depth        = 0;
  int  indentLevel  = 0;
  bool inString     = false;
  String stringChar = '';

  void flushLine() {
    final s = buffer.toString().trim();
    if (s.isNotEmpty) lines.add('    ' * indentLevel + s);
    buffer.clear();
  }

  for (int i = 0; i < result.length; i++) {
    final ch = result[i];

    if (!inString && i + 1 < result.length &&
        (ch == 'f' || ch == 'b' || ch == 'r' || ch == 'F') &&
        (result[i + 1] == '"' || result[i + 1] == "'")) {
      inString = true; stringChar = result[i + 1];
      buffer.write(ch); buffer.write(result[i + 1]); i++; continue;
    }
    if (!inString && (ch == '"' || ch == "'")) {
      inString = true; stringChar = ch; buffer.write(ch); continue;
    }
    if (inString) {
      buffer.write(ch);
      if (ch == stringChar && (i == 0 || result[i - 1] != '\\')) inString = false;
      continue;
    }

    if (ch == '(' || ch == '[') depth++;
    if (ch == ')' || ch == ']') { depth--; buffer.write(ch); continue; }

    // [v23] كسّر بعد { مباشرة وزوّد indent
    if (ch == '{' && depth == 0) {
      buffer.write(ch);
      flushLine();
      indentLevel++;
      if (i + 1 < result.length && result[i + 1] == ' ') i++;
      continue;
    }

    // [v23] كسّر قبل } وقلل indent
    if (ch == '}' && depth == 0) {
      flushLine();
      if (indentLevel > 0) indentLevel--;
      buffer.write(ch);
      flushLine();
      if (i + 1 < result.length && result[i + 1] == ' ') i++;
      continue;
    }

    if (ch == ';' && depth == 0) {
      flushLine();
      if (i + 1 < result.length && result[i + 1] == ' ') i++;
      continue;
    }

    if (ch == ':' && depth == 0 && i + 1 < result.length) {
      final next = result.substring(i + 1).trimLeft();
      final hasArabicNear = RegExp(r'[\u0600-\u06FF]')
          .hasMatch(next.substring(0, next.length.clamp(0, 20)));
      if (!hasArabicNear &&
          RegExp(r'^(for |while |if |elif |else\b|print\(|return |\w)').hasMatch(next)) {
        buffer.write(ch); flushLine(); indentLevel++;
        while (i + 1 < result.length && result[i + 1] == ' ') i++;
        continue;
      }
    }
    buffer.write(ch);
  }
  flushLine();

  return lines.isEmpty ? result : lines.join('\n');
}

// ─────────────────────────────────────────────────────────────
//  _extractInlineCode
// ─────────────────────────────────────────────────────────────
String _extractInlineCode(String line) {
  if (line.trim().startsWith('```')) return line;
  if (RegExp(r'`[^`\n]+`').hasMatch(line)) return line;

  final arCount = RegExp(r'[\u0600-\u06FF]').allMatches(line).length;
  if (arCount == 0) return line;

  final hasCodeStructure = RegExp(
    r'[{};]\s*$|^\s*(#include|using\s+namespace|int\s+main|return\s+)'
  ).hasMatch(line.trim());
  if (hasCodeStructure) return line;

  final totalChars = line.trim().length;
  if (totalChars > 0 && arCount / totalChars > 0.10) return line;

  final match = _inlineCodeStartPattern.firstMatch(line);
  if (match == null) return line;

  final codeStart = match.start;
  String arabicPart = line.substring(0, codeStart).trim();
  arabicPart = arabicPart.replaceAll(RegExp(r'[:：\-–\s]+$'), '').trim();

  final labelCodeMatch = _inlineCodeStartPattern.firstMatch(arabicPart);
  if (labelCodeMatch != null) {
    arabicPart = arabicPart.substring(0, labelCodeMatch.start)
        .replaceAll(RegExp(r'[:：\-–\s]+$'), '').trim();
  }

  String codePart = line.substring(codeStart).trim();

  // [v23] فصل أقوى للشرح العربي عن الكود
  final arabicInCode = RegExp(r'[\u0600-\u06FF]').firstMatch(codePart);
  String? trailingExplanation;

  if (arabicInCode != null) {
    final beforeArabic = codePart.substring(0, arabicInCode.start);
    final afterArabic  = codePart.substring(arabicInCode.start);

    final arCharCount = RegExp(r'[\u0600-\u06FF]')
        .allMatches(afterArabic).length;

    // [v23] لو في 3+ حروف عربية → ده شرح مش identifier
    final arabicIsIdentifier = arCharCount < 3 &&
        RegExp(r'[\w()\[\].,<>]+$').hasMatch(beforeArabic.trimRight()) &&
        RegExp(r'^[\u0600-\u06FF_\w]+\s*[({;,)]')
            .hasMatch(afterArabic.trimLeft());

    if (!arabicIsIdentifier) {
      trailingExplanation = afterArabic.trim();
      codePart = beforeArabic.trim();
    }
  }

  if (codePart.isEmpty) return line;

  codePart = _semicolonToNewlines(codePart);
  codePart = codePart.split('\n').where((l) => l.trim().isNotEmpty).join('\n');

  final lang  = _detectLang(codePart);
  final fence = '```$lang\n$codePart\n```';
  final label = arabicPart.isEmpty ? '' : '$arabicPart\n\n';
  final explanation = (trailingExplanation != null &&
      trailingExplanation.isNotEmpty)
      ? '\n\n$trailingExplanation' : '';

  return '$label$fence$explanation';
}

// ─────────────────────────────────────────────────────────────
//  _wrapPureCodeBlocks
// ─────────────────────────────────────────────────────────────

String _wrapPureCodeBlocks(String text) {
  final lines  = text.split('\n');
  final result = <String>[];
  bool inFence     = false;
  bool inAutoBlock = false;
  int  braceDepth  = 0;
  int  emptyCount  = 0;        // [v23] عدد الأسطر الفاضية المتراكمة

  for (int i = 0; i < lines.length; i++) {
    final line    = lines[i];
    final trimmed = line.trim();

    if (trimmed.startsWith('```')) {
      if (inAutoBlock) {
        while (result.isNotEmpty && result.last.trim().isEmpty) result.removeLast();
        result.add('```');
        inAutoBlock = false;
        braceDepth  = 0;
        emptyCount  = 0;
      }
      inFence = !inFence;
      result.add(line);
      continue;
    }
    if (inFence) { result.add(line); continue; }

    if (inAutoBlock) {
      braceDepth += '{'.allMatches(line).length;
      braceDepth -= '}'.allMatches(line).length;
    }

    final isCode = _isPureCodeLine(line);

    if (isCode && !inAutoBlock) {
      // [v23] لو كنا بنجمع أسطر فاضية قبل الكود → امسحها
      while (result.isNotEmpty && result.last.trim().isEmpty) result.removeLast();
      result.add('```${_detectLang(line)}');
      inAutoBlock = true;
      braceDepth += '{'.allMatches(line).length;
      braceDepth -= '}'.allMatches(line).length;
      emptyCount  = 0;
      result.addAll(_semicolonToNewlines(line).split('\n'));

    } else if (inAutoBlock) {
      if (isCode) {
        // [v23] سطر كود جاي بعد أسطر فاضية → حط الأسطر الفاضية جوه الـ block
        for (int e = 0; e < emptyCount; e++) result.add('');
        emptyCount = 0;
        result.addAll(_semicolonToNewlines(line).split('\n'));

      } else if (trimmed.isEmpty) {
        // [fix] سطر فاضي → متقفلش الـ block فوراً، استنى لحد سطرين فاضيين متتاليين
        emptyCount++;
        if (emptyCount < 2) {
          // استنى شوف هل اللي جاي كود ولا لأ قبل ما تقفل
        }

      } else if (braceDepth > 0) {
        // جوه {} → فضل في الـ block
        for (int e = 0; e < emptyCount; e++) result.add('');
        emptyCount = 0;
        result.add(line);

      } else {
        // [v23] سطر مش كود ومش فاضي → قفل الـ block
        while (result.isNotEmpty && result.last.trim().isEmpty) result.removeLast();
        result.add('```');
        inAutoBlock = false;
        braceDepth  = 0;
        emptyCount  = 0;
        result.add(line);
      }

    } else {
      // [v23] برا أي block → flush الأسطر الفاضية المتراكمة عادي
      emptyCount = 0;
      result.add(line);
    }
  }

  if (inAutoBlock) {
    while (result.isNotEmpty && result.last.trim().isEmpty) result.removeLast();
    result.add('```');
  }

  return result.join('\n');
}

// ─────────────────────────────────────────────────────────────
//  _mergeConsecutiveCodeBlocks
// ─────────────────────────────────────────────────────────────

String _mergeConsecutiveCodeBlocks(String text) {
  return text.replaceAllMapped(
    RegExp(r'```[ \t]*\n([ \t]*\n)*```(\w*)\n', multiLine: true),
    (m) => '\n',
  );
}

// ─────────────────────────────────────────────────────────────
//  Other pre-processing helpers
// ─────────────────────────────────────────────────────────────

String _fixOptionsLineBreaks(String text) =>
    text.replaceAllMapped(RegExp(r'(?<!\n)([A-D])\)\s+'), (m) => '\n${m[1]}) ');

String _mergeOrphanLines(String text) {
  final lines  = text.split('\n');
  final result = <String>[];
  for (final raw in lines) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) { result.add(''); continue; }
    final isPunct    = RegExp(r'^[.,;:\-]+$').hasMatch(trimmed);
    final isShortVar = (trimmed.length <= 3 &&
            !trimmed.contains(r'$') &&
            RegExp(r'^[\w\u0600-\u06FF]+$').hasMatch(trimmed)) ||
        RegExp(r'^[\w\u0600-\u06FF\(\)\,\.]+$').hasMatch(trimmed) && trimmed.length <= 8;
    if ((isPunct || isShortVar) && result.isNotEmpty) {
      for (int i = result.length - 1; i >= 0; i--) {
        if (result[i].trim().isNotEmpty) { result[i] = '${result[i]} $trimmed'; break; }
      }
    } else {
      result.add(raw);
    }
  }
  return result.join('\n').replaceAll(RegExp(r'\n{3,}'), '\n\n').trim();
}

String _splitCodeLine(String line) {
  return line.replaceAllMapped(
    RegExp(r'(\))\s+(print\s*\()'),
    (m) => '${m[1]}\n${m[2]}',
  ).replaceAllMapped(
    RegExp(r'(\))\s+(print\s*\(\s*\))'),
    (m) => '${m[1]}\n${m[2]}',
  );
}

String _fixCodeFences(String text) {
  final lines  = text.split('\n');
  final result = <String>[];
  bool inFence = false;

  for (final line in lines) {
    if (line.trim().startsWith('```')) {
      inFence = !inFence;
      result.add(line);
      continue;
    }
    if (inFence) {
      final fixed = _splitCodeLine(line);
      result.addAll(fixed.split('\n'));
    } else {
      result.add(line);
    }
  }
  return result.join('\n');
}

// ─────────────────────────────────────────────────────────────
//  [v20] _reformatStatisticsOutput — أقوى تصحيح للـ plain paragraphs
//  يتعامل مع كل الأنماط اللي Qwen 2.5 7B بيبعتها
// ─────────────────────────────────────────────────────────────

String _reformatStatisticsOutput(String text) {
  final statKeywords = RegExp(
    r'\b(Mean|Median|Variance|Std|StdDev|Standard Deviation|Correlation|'
    r'Regression|Sum|Range|Mode|المتوسط|الوسيط|التباين|الانحراف المعياري)\b',
    caseSensitive: false,
  );

  final lines  = text.split('\n');
  final result = <String>[];
  bool inFence = false;

  for (final line in lines) {
    final trimmed = line.trim();

    if (trimmed.startsWith('```')) {
      inFence = !inFence;
      result.add(line);
      continue;
    }
    if (inFence) { result.add(line); continue; }

    if (trimmed.length < 20 ||
        trimmed.startsWith(r'$$') ||
        trimmed.startsWith(r'$') ||
        trimmed.startsWith('#') ||
        trimmed.startsWith('|')) {
      result.add(line);
      continue;
    }

    final hasStatKeyword = statKeywords.hasMatch(trimmed);
    final hasArithmetic  = RegExp(r'[\d]\s*[/+\-*=]\s*[\d(]').hasMatch(trimmed);
    final hasEquality    = trimmed.contains('=');

    // [v20] تحقق إضافي: نمط "Keyword = calc. OtherKeyword = calc"
    final hasMultipleStats = RegExp(
      r'(Mean|Median|Variance|Std|Correlation|المتوسط|الوسيط|التباين).*'
      r'(Mean|Median|Variance|Std|Correlation|المتوسط|الوسيط|التباين)',
      caseSensitive: false,
    ).hasMatch(trimmed);

    if ((!hasStatKeyword || !hasArithmetic || !hasEquality) && !hasMultipleStats) {
      result.add(line);
      continue;
    }

    // [v20] كسّر على حدود الكلمات الإحصائية
    String processed = trimmed;

    // Split before stat keywords mid-sentence
    processed = processed.replaceAllMapped(
      RegExp(
        r'([.،])\s+(Mean|Median|Variance|Std|Correlation|Regression|'
        r'المتوسط|الوسيط|التباين|الانحراف)',
        caseSensitive: false,
      ),
      (m) => '${m[1]}\n\n**${m[2]}**',
    );

    // [v20] كسّر على "→ y = value" و "→ نتيجة"
    processed = processed.replaceAllMapped(
      RegExp(r'([→⟹])\s*(\w[^.،\n]{2,}?=\s*[\d.]+)'),
      (m) => '\n\$\$${(m[2] ?? '').trim()}\$\$\n',
    );

    // [v20] كسّر على "= numeric_expression = value"
    processed = processed.replaceAllMapped(
      RegExp(r'=\s*([\d\(\[\{][^.،\n]{3,}?=\s*[\d.]+)'),
      (m) {
        final expr = (m[0] ?? '').trim();
        return '\n\$\$$expr\$\$\n';
      },
    );

    // [v20] لف الأجزاء الحسابية المتبقية في $$
    final parts = processed.split('\n');
    for (final part in parts) {
      final p = part.trim();
      if (p.isEmpty) continue;

      final isEquation = RegExp(r'^[=\s]*[\d\(\[\{\\]').hasMatch(p) &&
          RegExp(r'[=+\-*/^]').hasMatch(p) &&
          !RegExp(r'[\u0600-\u06FF]{3,}').hasMatch(p);

      if (isEquation && !p.startsWith(r'$$')) {
        result.add('\$\$$p\$\$');
      } else {
        result.add(p);
      }
    }
    continue;
  }
  return result.join('\n');
}

// ─────────────────────────────────────────────────────────────
//  [v20] _autoWrapPlainMath — يتعامل مع أنماط Qwen الإضافية
// ─────────────────────────────────────────────────────────────

String _autoWrapPlainMath(String text) {
  final lines  = text.split('\n');
  final result = <String>[];
  bool inFence = false;

  for (final line in lines) {
    final trimmed = line.trim();

    if (trimmed.startsWith('```')) {
      inFence = !inFence;
      result.add(line);
      continue;
    }
    if (inFence) { result.add(line); continue; }

    if (trimmed.startsWith(r'$$') || trimmed.startsWith(r'$') ||
        trimmed.startsWith('|') || trimmed.startsWith('#')) {
      result.add(line); continue;
    }

    final arCount = RegExp(r'[\u0600-\u06FF]').allMatches(trimmed).length;
    if (arCount > 4) { result.add(line); continue; }

    // نمط: "= expr → y = val"
    final arrowMathPattern = RegExp(
      r'^=\s*[\d\(\[\\][^→\n]*[→⟹]\s*\w+\s*=\s*[\d.]+\s*$',
    );

    // نمط: statistical label = calculation
    final statPattern = RegExp(
      r'^(Mean|Variance|Std|Median|Correlation|Sum|Range|Mode|'
      r'المتوسط|الوسيط|التباين)\s*[:=]'
      r'\s*[\d\(\[\{+\-*/^.,\s\\]+[\d\).\]]+\s*$',
      caseSensitive: false,
    );

    // [v22] نمط: pure arithmetic — يشمل:
    //   • (a+b+c)/n = x/n = result
    //   • a*b = result
    //   • (expr) = result
    // السطر ممكن يبدأ بـ ( أو رقم أو [
    final arithmeticPattern = RegExp(
      r'^[\d\(\[/]'                          // يبدأ بـ رقم أو ( أو [ أو /
      r'[\d+\-*/^.,\(\)\[\]/\s]+'            // محتوى العملية
      r'(=\s*[\d\(\[/][\d+\-*/^.,\(\)\[\]/\s]*)*'  // = نتيجة (ممكن تتكرر)
      r'[\d.]+\s*$',                         // ينتهي برقم
    );

    // نمط: superscripts/subscripts
    final superPattern = RegExp(r'\w+[\^_]\w+|\([^)]+\)\^2');

    // [v22] نمط: "= رقم_عشري → letter = رقم_عشري"
    final regressionArrowPattern = RegExp(
      r'^=\s*[\d.]+\s*[→⟹]\s*[a-zA-Z]\s*=\s*[\d.]+',
    );

    bool shouldWrap = arrowMathPattern.hasMatch(trimmed) ||
        regressionArrowPattern.hasMatch(trimmed) ||
        statPattern.hasMatch(trimmed) ||
        (arithmeticPattern.hasMatch(trimmed) && trimmed.length > 5) ||
        (superPattern.hasMatch(trimmed) && arCount == 0 &&
         RegExp(r'[=+\-*/^]').hasMatch(trimmed));

    if (shouldWrap && !trimmed.startsWith(r'$$')) {
      result.add('\$\$$trimmed\$\$');
    } else {
      result.add(line);
    }
  }
  return result.join('\n');
}

// ─────────────────────────────────────────────────────────────
//  [fix] تحويل أسطر [n] [n] المتتالية لـ LaTeX matrix
// ─────────────────────────────────────────────────────────────
String _wrapPlainMatrices(String text) {
  final lines  = text.split('\n');
  final result = <String>[];
  bool inFence = false;
  final matrixRowPattern = RegExp(r'^(\[[\-\d.]+\]\s*)+$');

  int i = 0;
  while (i < lines.length) {
    final line = lines[i];
    final trimmed = line.trim();

    if (trimmed.startsWith('```')) { inFence = !inFence; result.add(line); i++; continue; }
    if (inFence) { result.add(line); i++; continue; }

    if (matrixRowPattern.hasMatch(trimmed)) {
      final rows = <String>[];
      int j = i;
      while (j < lines.length && matrixRowPattern.hasMatch(lines[j].trim())) {
        rows.add(lines[j].trim());
        j++;
      }
      if (rows.length >= 1) {
        final latexRows = rows.map((r) {
          final nums = RegExp(r'\[([\-\d.]+)\]')
              .allMatches(r)
              .map((m) => m.group(1) ?? '')
              .join(' & ');
          return nums;
        }).join(r' \\ ');
        result.add('\$\$\\begin{pmatrix}$latexRows\\end{pmatrix}\$\$');
        i = j;
        continue;
      }
    }
    result.add(line);
    i++;
  }
  return result.join('\n');
}

// ─────────────────────────────────────────────────────────────
//  Master pre-processing pipeline
// ─────────────────────────────────────────────────────────────

String _preprocess(String raw) {
  raw = _convertUnicodeScripts(raw);
  raw = _normalizeDelimiters(raw);
  raw = _normalizeBaremath(raw);
  raw = _wrapEmbeddedMathClauses(raw);
  raw = _wrapPlainMatrices(raw);
  raw = _reformatStatisticsOutput(raw);
  raw = _autoWrapPlainMath(raw);
  raw = _fixOptionsLineBreaks(raw);
  raw = _fixCodeFences(raw);

  raw = raw.replaceAllMapped(
    RegExp(r'(الكود\s*[:：])\s*(.+?)\s*(الشرح\s*[:：])', dotAll: false),
    (m) => '${m[1]}\n\n${m[2]}\n\n${m[3]}',
  );
  raw = raw.replaceAllMapped(
    RegExp(r'(النتيجة\s*[:：])\s*(.+?)(\n|$)', dotAll: false),
    (m) => '\n\n${m[1]}\n\n${m[2]}${m[3]}',
  );

  final lines = raw.split('\n');
  raw = lines.map(_extractInlineCode).join('\n');
  raw = _wrapPureCodeBlocks(raw);
  raw = _mergeConsecutiveCodeBlocks(raw);
  raw = _mergeOrphanLines(raw);
  raw = raw.replaceAll(RegExp(r'\n{3,}'), '\n\n');
  return raw.trim();
}

// ─────────────────────────────────────────────────────────────
//  Token model & tokeniser
// ─────────────────────────────────────────────────────────────

enum _TokType { text, inlineMath, blockMath }
class _Tok { final _TokType type; final String content; const _Tok(this.type, this.content); }

List<_Tok> _tokenize(String input) {
  final toks = <_Tok>[];
  final pattern = RegExp(r'\$\$([\s\S]+?)\$\$|\$([^\$\n]{1,80}?)\$', dotAll: true);
  int cursor = 0;
  for (final m in pattern.allMatches(input)) {
    final before = m.start > 0 ? input[m.start - 1] : ' ';
    final candidate = m.group(2) ?? '';
    if (candidate.isNotEmpty && RegExp(r'^[A-Za-z_]\w*$').hasMatch(candidate.trim())) {
      final afterPos = m.end;
      final after = afterPos < input.length ? input[afterPos] : ' ';
      final isPhpLike = RegExp(r'[A-Za-z0-9_]').hasMatch(before);
      if (isPhpLike) {
        if (m.start > cursor) {
          toks.add(_Tok(_TokType.text, input.substring(cursor, m.end)));
        }
        cursor = m.end;
        continue;
      }
    }

    if (m.start > cursor) {
      final t = input.substring(cursor, m.start);
      if (t.isNotEmpty) toks.add(_Tok(_TokType.text, t));
    }
    final block  = m.group(1);
    final inline = m.group(2);
    if (block != null && block.trim().isNotEmpty)
      toks.add(_Tok(_TokType.blockMath, block.trim()));
    else if (inline != null && inline.trim().isNotEmpty)
      toks.add(_Tok(_TokType.inlineMath, inline.trim()));
    cursor = m.end;
  }
  if (cursor < input.length) {
    final r = input.substring(cursor);
    if (r.isNotEmpty) toks.add(_Tok(_TokType.text, r));
  }
  return toks;
}

// ─────────────────────────────────────────────────────────────
//  Line builder & orphan merger
// ─────────────────────────────────────────────────────────────

typedef _Line = List<_Tok>;

List<_Line> _buildLines(List<_Tok> toks) {
  final lines   = <_Line>[];
  var   current = <_Tok>[];
  void flush() {
    final m = current.where((t) => t.type != _TokType.text || t.content.trim().isNotEmpty).toList();
    if (m.isNotEmpty) lines.add(m);
    current = [];
  }
  for (final tok in toks) {
    if (tok.type == _TokType.blockMath) { flush(); lines.add([tok]); continue; }
    if (tok.type == _TokType.text) {
      final parts = tok.content.split('\n');
      for (int i = 0; i < parts.length; i++) {
        if (parts[i].isNotEmpty) current.add(_Tok(_TokType.text, parts[i]));
        if (i < parts.length - 1) flush();
      }
      continue;
    }
    current.add(tok);
  }
  flush();
  return lines;
}

bool _isBlockMathLine(_Line l) => l.length == 1 && l[0].type == _TokType.blockMath;
bool _isOrphanedMath(_Line l) {
  final ne = l.where((t) => t.type != _TokType.text || t.content.trim().isNotEmpty).toList();
  return ne.isNotEmpty && ne.every((t) => t.type == _TokType.inlineMath);
}
bool _isPunctuationOnly(_Line l) {
  final t = l.where((t) => t.type == _TokType.text).map((t) => t.content.trim()).join('');
  return !l.any((t) => t.type != _TokType.text) && RegExp(r'^[.,;:\s]+$').hasMatch(t);
}

List<_Line> _mergeOrphanedLines(List<_Line> lines) {
  if (lines.isEmpty) return lines;
  bool changed = true;
  var result = List<_Line>.from(lines);
  while (changed) {
    changed = false;
    final next = <_Line>[];
    int i = 0;
    while (i < result.length) {
      final line = result[i];
      if (_isBlockMathLine(line)) { next.add(line); i++; continue; }
      if ((_isOrphanedMath(line) || _isPunctuationOnly(line)) &&
          next.isNotEmpty && !_isBlockMathLine(next.last)) {
        next.last.addAll(line); changed = true; i++; continue;
      }
      if (i + 1 < result.length && !_isBlockMathLine(result[i + 1]) &&
          (_isOrphanedMath(result[i + 1]) || _isPunctuationOnly(result[i + 1]))) {
        final m = List<_Tok>.from(line)..addAll(result[i + 1]);
        next.add(m); changed = true; i += 2; continue;
      }
      next.add(line); i++;
    }
    result = next;
  }
  return result;
}

// ─────────────────────────────────────────────────────────────
//  RTL/LTR detector
// ─────────────────────────────────────────────────────────────
TextDirection _detectDirection(String text) {
  String clean = text;

  // [v23] شيل code fences بالكامل
  clean = clean.replaceAll(RegExp(r'```[\s\S]*?```', multiLine: true), '');
  
  // [v23] شيل inline code
  clean = clean.replaceAll(RegExp(r'`[^`\n]+`'), '');
  
  // [v23] شيل block math
  clean = clean.replaceAll(RegExp(r'\$\$[\s\S]*?\$\$', multiLine: true), '');
  
  // [v23] شيل inline math
  clean = clean.replaceAll(RegExp(r'\$[^\$\n]{1,80}?\$'), '');
  
  // [v23] شيل LaTeX commands
  clean = clean.replaceAll(RegExp(r'\\[a-zA-Z]+'), '');
  clean = clean.replaceAll(RegExp(r'[{}^_]'), '');

  // [v23] شيل URLs
  clean = clean.replaceAll(RegExp(r'https?://\S+'), '');

  // [v23] شيل programming keywords الشائعة
  // دي بتبقى فاضية بعد ما نشيل الكود، بس لو فضلت في النص
  clean = clean.replaceAll(
    RegExp(
      r'\b(for|while|if|else|return|print|printf|scanf|cout|cin|'
      r'int|float|double|char|void|bool|string|'
      r'function|const|let|var|import|export|require|'
      r'class|def|lambda|async|await|'
      r'public|private|protected|static|'
      r'true|false|null|undefined|'
      r'loop|inner|outer|table|array|index|length|size|'
      r'new|delete|this|super|extends|implements|'
      r'try|catch|finally|throw|'
      r'SELECT|INSERT|UPDATE|DELETE|FROM|WHERE|JOIN)\b',
      caseSensitive: false,
    ),
    '',
  );

  // [v23] شيل الأرقام والرموز البرمجية
  clean = clean.replaceAll(RegExp(r'[\d+\-*/=<>!&|%^~@#]+'), '');
  clean = clean.replaceAll(RegExp(r'[()[\]{};:,.]'), '');

  // [v23] بعد كل الـ cleaning، احسب النسبة
  final arCount = RegExp(r'[\u0600-\u06FF]').allMatches(clean).length;
  final enCount = RegExp(r'[A-Za-z]').allMatches(clean).length;

  // [v23] لو مفيش حروف خالص → LTR default
  if (arCount == 0 && enCount == 0) return TextDirection.ltr;

  // [v23] رفعنا الـ threshold من 0.30 لـ 0.45
  // عشان نكون أكيدين إن النص عربي فعلاً مش مجرد شرح مختلط
  return (arCount / (arCount + enCount)) >= 0.45
      ? TextDirection.rtl
      : TextDirection.ltr;
}
// ─────────────────────────────────────────────────────────────
//  MathMarkdown widget
// ─────────────────────────────────────────────────────────────

class MathMarkdown extends StatelessWidget {
  final String data;
  final TextStyle? style;
  final MarkdownStyleSheet? styleSheet;
  const MathMarkdown({Key? key, required this.data, this.style, this.styleSheet}) : super(key: key);

  Color _resolveAccentColor(BuildContext context) {
    final c = styleSheet?.strong?.color;
    if (c != null) return c;
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFA78BFA)
        : const Color(0xFF7C3AED);
  }

  @override
  Widget build(BuildContext context) {
    final theme     = Theme.of(context);
    final baseStyle = style ?? theme.textTheme.bodyMedium ?? const TextStyle(fontSize: 14);
    final sheet     = styleSheet ?? MarkdownStyleSheet.fromTheme(theme);
    final accent    = _resolveAccentColor(context);
    final processed = _preprocess(data);
    final paragraphs = processed
        .split(RegExp(r'\n\n+'))
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();

    return Directionality(
      textDirection: _detectDirection(processed),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: paragraphs
            .map((p) => _buildParagraph(p, baseStyle, sheet, accent))
            .toList(),
      ),
    );
  }

  Widget _buildParagraph(String para, TextStyle baseStyle, MarkdownStyleSheet sheet, Color accent) {
    final paraDir   = _detectDirection(para);
    final crossAxis = paraDir == TextDirection.rtl ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final toks      = _tokenize(para);
    final hasBlock  = toks.any((t) => t.type == _TokType.blockMath);

    if (hasBlock) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Directionality(
          textDirection: paraDir,
          child: Column(
            crossAxisAlignment: crossAxis,
            mainAxisSize: MainAxisSize.min,
            children: toks.map((tok) {
              switch (tok.type) {
                case _TokType.blockMath:
                  return _BlockMathWidget(latex: tok.content, baseStyle: baseStyle);
                case _TokType.inlineMath:
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: _mathWidget(tok.content, MathStyle.text, baseStyle),
                  );
                case _TokType.text:
                  final t = tok.content.trim();
                  if (t.isEmpty) return const SizedBox.shrink();
                  return _directedMarkdown(t, sheet, baseStyle, accent);
              }
            }).toList(),
          ),
        ),
      );
    }

    if (!toks.any((t) => t.type == _TokType.inlineMath)) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: _directedMarkdown(para, sheet, baseStyle, accent),
      );
    }

    final mergedLines = _mergeOrphanedLines(_buildLines(toks));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Directionality(
        textDirection: paraDir,
        child: Column(
          crossAxisAlignment: crossAxis,
          mainAxisSize: MainAxisSize.min,
          children: mergedLines.map((line) {
            if (_isBlockMathLine(line)) {
              return _BlockMathWidget(latex: line[0].content, baseStyle: baseStyle);
            }
            final lineText = line.where((t) => t.type == _TokType.text).map((t) => t.content).join(' ');
            final lineDir  = _detectDirection(lineText);
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Directionality(
                textDirection: lineDir,
                child: Wrap(
                  textDirection: lineDir,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  runSpacing: 6,
                  spacing: 4,
                  children: line.map((tok) {
                    if (tok.type == _TokType.inlineMath) {
                      return _mathWidget(tok.content, MathStyle.text, baseStyle);
                    }
                    final cleaned = tok.content.replaceAll('\n', ' ').trim();
                    if (cleaned.isEmpty) return const SizedBox.shrink();
                    return Directionality(
                      textDirection: _detectDirection(cleaned),
                      child: MarkdownBody(
                        data: cleaned,
                        styleSheet: sheet,
                        shrinkWrap: true,
                        selectable: true,
                        builders: {
                          'code': _CodeBlockBuilder(baseStyle: baseStyle, accentColor: accent),
                          'pre':  _CodeBlockBuilder(baseStyle: baseStyle, accentColor: accent),
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _mathWidget(String latex, MathStyle mathStyle, TextStyle base) {
    try {
      return Directionality(
        textDirection: TextDirection.ltr,
        child: Math.tex(
          latex,
          mathStyle: mathStyle,
          textStyle: base,
          onErrorFallback: (e) => SelectableText(
            latex,
            style: base.copyWith(fontFamily: 'monospace', color: Colors.red.shade400),
          ),
        ),
      );
    } catch (_) {
      return SelectableText(latex, style: base.copyWith(fontFamily: 'monospace'));
    }
  }
}

// ─────────────────────────────────────────────────────────────
//  Block math widget
// ─────────────────────────────────────────────────────────────

class _BlockMathWidget extends StatelessWidget {
  final String latex;
  final TextStyle baseStyle;
  const _BlockMathWidget({required this.latex, required this.baseStyle});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF6366F1).withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF6366F1).withOpacity(0.20)),
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Math.tex(
            latex,
            mathStyle: MathStyle.display,
            textStyle: baseStyle.copyWith(fontSize: (baseStyle.fontSize ?? 14) + 2),
            onErrorFallback: (e) => SelectableText(
              latex,
              style: baseStyle.copyWith(fontFamily: 'monospace', color: Colors.red.shade400),
            ),
          ),
        ),
      ),
    );
  }
}