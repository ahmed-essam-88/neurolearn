import 'dart:math';
import '../data/content.dart';
import '../models.dart';

/// Bayesian Knowledge Tracing: updates P(mastered) after each answer.
/// Parameters are fixed textbook defaults (not fitted to data) and are
/// shown to the student in the "How it works" screen.
class Bkt {
  static const pLearn = 0.15, pGuess = 0.2, pSlip = 0.1;

  static double update(double p, bool correct, {int choices = 4}) {
    final guess = choices <= 0 ? 0.05 : (choices == 2 ? 0.5 : pGuess);
    final double post;
    if (correct) {
      post = p * (1 - pSlip) / (p * (1 - pSlip) + (1 - p) * guess);
    } else {
      post = p * pSlip / (p * pSlip + (1 - p) * (1 - guess));
    }
    return (post + (1 - post) * pLearn).clamp(0.01, 0.99);
  }
}

/// Picks the next question difficulty from mastery and recent runs.
class Adaptive {
  static int difficulty(TopicStat s) {
    int d = s.mastery < 0.45 ? 1 : (s.mastery < 0.75 ? 2 : 3);
    if (s.rightRun >= 3 && d < 3) d++;
    if (s.wrongRun >= 2 && d > 1) d--;
    return d;
  }

  static String why(TopicStat s, bool ar) {
    final d = difficulty(s);
    final m = (s.mastery * 100).round();
    if (ar) {
      return 'مستوى إتقانك المقدّر $m%، لذلك الصعوبة الآن ${['', 'سهلة', 'متوسطة', 'صعبة'][d]}.';
    }
    return 'Your estimated mastery is $m%, so difficulty is now ${['', 'easy', 'medium', 'hard'][d]}.';
  }
}

/// SM-2 style spaced repetition. quality 0..5; we map correct/incorrect.
class Srs {
  static void review(SrsCard c, bool correct, int nowMs) {
    if (!correct) {
      c.reps = 0;
      c.intervalDays = 1;
      c.ease = max(1.3, c.ease - 0.2);
    } else {
      c.reps++;
      if (c.reps == 1) {
        c.intervalDays = 1;
      } else if (c.reps == 2) {
        c.intervalDays = 3;
      } else {
        c.intervalDays = (c.intervalDays * c.ease).round();
      }
      c.ease = min(2.8, c.ease + 0.05);
    }
    c.due = nowMs + c.intervalDays * 86400000;
  }
}

class Rec {
  final String topicId;
  final String kind; // lesson | practice | review | prereq
  final String reasonEn, reasonAr;
  final double score;
  Rec(this.topicId, this.kind, this.reasonEn, this.reasonAr, this.score);
  String reason(bool ar) => ar ? reasonAr : reasonEn;
}

/// Rule-based recommender: every item carries the rule that produced it.
class Recommender {
  static List<Rec> recommend(Profile p, Map<String, TopicStat> stats,
      Map<String, SrsCard> srs, List<Question> bank, int nowMs) {
    final out = <Rec>[];
    for (final t in topics) {
      if (p.subjects.isNotEmpty && !p.subjects.contains(t.subject)) continue;
      final s = stats[t.id] ?? TopicStat();
      final weakPrereq = t.prereqs.where((id) => (stats[id]?.mastery ?? 0.3) < 0.6);
      if (weakPrereq.isNotEmpty && s.mastery < 0.6) {
        final pre = weakPrereq.first;
        final n = topicById(pre);
        out.add(Rec(
            pre,
            'prereq',
            '${t.nameEn} builds on ${n.nameEn}, and your mastery there is ${((stats[pre]?.mastery ?? 0.3) * 100).round()}%.',
            '${t.nameAr} يعتمد على ${n.nameAr}، وإتقانك فيه ${((stats[pre]?.mastery ?? 0.3) * 100).round()}%.',
            2.0 + (0.6 - (stats[pre]?.mastery ?? 0.3))));
        continue;
      }
      if (!s.lessonDone && s.attempts == 0) {
        out.add(Rec(t.id, 'lesson', 'You have not started ${t.nameEn} yet.',
            'لم تبدأ ${t.nameAr} بعد.', 1.0 + (p.subjects.contains(t.subject) ? 0.3 : 0)));
      } else if (s.mastery < 0.7) {
        out.add(Rec(
            t.id,
            'practice',
            'Mastery of ${t.nameEn} is ${(s.mastery * 100).round()}% (target 70%+). More practice will raise it.',
            'إتقان ${t.nameAr} ${(s.mastery * 100).round()}% (الهدف 70% فأكثر). التدريب سيرفعه.',
            1.5 + (0.7 - s.mastery)));
      }
    }
    final dueByTopic = <String, int>{};
    for (final q in bank) {
      final c = srs[q.id];
      if (c != null && c.due <= nowMs) {
        dueByTopic[q.topic] = (dueByTopic[q.topic] ?? 0) + 1;
      }
    }
    dueByTopic.forEach((tid, n) {
      final t = topicById(tid);
      out.add(Rec(tid, 'review', '$n question(s) in ${t.nameEn} are due for spaced review.',
          '$n سؤال في ${t.nameAr} حان موعد مراجعته.', 2.5 + n * 0.1));
    });
    out.sort((a, b) => b.score.compareTo(a.score));
    return out;
  }

  /// Ordered learning path: prerequisites first, then by lowest mastery.
  static List<String> path(Profile p, Map<String, TopicStat> stats) {
    final ids = topics
        .where((t) => p.subjects.isEmpty || p.subjects.contains(t.subject))
        .map((t) => t.id)
        .toList();
    final done = <String>{};
    final order = <String>[];
    var guard = 0;
    while (order.length < ids.length && guard++ < 50) {
      final ready = ids
          .where((id) => !done.contains(id))
          .where((id) => topicById(id).prereqs.every((r) => done.contains(r) || !ids.contains(r)))
          .toList();
      if (ready.isEmpty) break;
      ready.sort((a, b) => (stats[a]?.mastery ?? 0.3).compareTo(stats[b]?.mastery ?? 0.3));
      order.add(ready.first);
      done.add(ready.first);
    }
    return order;
  }
}

/// Parametric math question generator. Every generated answer is checked
/// by an independent method before the question is returned.
class QGen {
  static int _n = 0;

  static Question? generate(String topic, int diff, Random r) {
    for (var i = 0; i < 20; i++) {
      final q = _make(topic, diff, r);
      if (q != null && _validate(q)) return q;
    }
    return null;
  }

  static bool canGenerate(String topic) =>
      const {'math_frac', 'math_pct', 'math_lin', 'math_geo'}.contains(topic);

  static Question? _make(String topic, int diff, Random r) {
    final id = 'gen${_n++}';
    int rn(int a, int b) => a + r.nextInt(b - a + 1);
    switch (topic) {
      case 'math_lin':
        final x = rn(-9, 15), a = rn(2, diff == 1 ? 5 : 9), b = rn(1, 20);
        final c = a * x + b;
        return Question(id, topic, diff, 'Solve for x: ${a}x + $b = $c', [], '$x',
            'Subtract $b: ${a}x = ${c - b}. Divide by $a: x = $x.',
            generated: true);
      case 'math_pct':
        final p = [5, 10, 15, 20, 25, 30, 40, 50, 75][r.nextInt(9)];
        final n = rn(2, 30) * 20;
        final ans = n * p ~/ 100;
        if (n * p % 100 != 0) return null;
        return Question(id, topic, diff, 'What is $p% of $n?', [], '$ans',
            '$n × $p / 100 = $ans.',
            generated: true);
      case 'math_geo':
        final l = rn(3, 20), w = rn(2, 15);
        if (r.nextBool()) {
          return Question(id, topic, diff, 'Area of a rectangle $l by $w?', [], '${l * w}',
              '$l × $w = ${l * w}.',
              generated: true);
        }
        return Question(id, topic, diff, 'Perimeter of a rectangle $l by $w?', [], '${2 * (l + w)}',
            '2 × ($l + $w) = ${2 * (l + w)}.',
            generated: true);
      case 'math_frac':
        final d = rn(3, 12), a = rn(1, d - 1), b = rn(1, d - 1);
        if (a + b >= d * 2) return null;
        final sum = a + b;
        final g = _gcd(sum, d);
        final ans = g == d ? '${sum ~/ g}' : '${sum ~/ g}/${d ~/ g}';
        return Question(id, topic, diff, 'Add and simplify: $a/$d + $b/$d (write as a/b, or a whole number)',
            [], ans, 'Same denominator: ${a + b}/$d, then divide top and bottom by $g.',
            generated: true);
    }
    return null;
  }

  static int _gcd(int a, int b) => b == 0 ? a : _gcd(b, a % b);

  /// Independent check: re-derive the answer by brute force.
  static bool _validate(Question q) {
    final t = q.text;
    final lin = RegExp(r'^Solve for x: (\d+)x \+ (\d+) = (-?\d+)$').firstMatch(t);
    if (lin != null) {
      final a = int.parse(lin[1]!), b = int.parse(lin[2]!), c = int.parse(lin[3]!);
      for (var x = -50; x <= 50; x++) {
        if (a * x + b == c) return '$x' == q.answer;
      }
      return false;
    }
    final pct = RegExp(r'^What is (\d+)% of (\d+)\?$').firstMatch(t);
    if (pct != null) {
      final p = int.parse(pct[1]!), n = int.parse(pct[2]!);
      return (n / 100 * p).round() == int.parse(q.answer) && n * p % 100 == 0;
    }
    final area = RegExp(r'^Area of a rectangle (\d+) by (\d+)\?$').firstMatch(t);
    if (area != null) {
      var s = 0;
      for (var i = 0; i < int.parse(area[1]!); i++) {
        s += int.parse(area[2]!);
      }
      return '$s' == q.answer;
    }
    final per = RegExp(r'^Perimeter of a rectangle (\d+) by (\d+)\?$').firstMatch(t);
    if (per != null) {
      final l = int.parse(per[1]!), w = int.parse(per[2]!);
      return '${l + w + l + w}' == q.answer;
    }
    final fr = RegExp(r'^Add and simplify: (\d+)/(\d+) \+ (\d+)/(\d+)').firstMatch(t);
    if (fr != null) {
      final a = int.parse(fr[1]!), d = int.parse(fr[2]!), b = int.parse(fr[3]!);
      // compare by cross-multiplication with the stated answer
      final m = RegExp(r'^(\d+)(?:/(\d+))?$').firstMatch(q.answer);
      if (m == null) return false;
      final num = int.parse(m[1]!), den = m[2] == null ? 1 : int.parse(m[2]!);
      if (den != 1 && _gcd(num, den) != 1) return false;
      return num * d == (a + b) * den;
    }
    return false;
  }
}

/// Tiny arithmetic parser: + - * / ^ and parentheses.
class MathEval {
  final String s;
  int i = 0;
  MathEval(this.s);

  static double? tryEval(String src) {
    try {
      final e = MathEval(src.replaceAll(' ', '').replaceAll('×', '*').replaceAll('÷', '/'));
      final v = e._expr();
      if (e.i != e.s.length || v.isNaN || v.isInfinite) return null;
      return v;
    } catch (_) {
      return null;
    }
  }

  double _expr() {
    var v = _term();
    while (i < s.length && (s[i] == '+' || s[i] == '-')) {
      final op = s[i++];
      final t = _term();
      v = op == '+' ? v + t : v - t;
    }
    return v;
  }

  double _term() {
    var v = _pow();
    while (i < s.length && (s[i] == '*' || s[i] == '/')) {
      final op = s[i++];
      final t = _pow();
      v = op == '*' ? v * t : v / t;
    }
    return v;
  }

  double _pow() {
    final b = _unary();
    if (i < s.length && s[i] == '^') {
      i++;
      return pow(b, _pow()).toDouble();
    }
    return b;
  }

  double _unary() {
    if (i < s.length && s[i] == '-') {
      i++;
      return -_unary();
    }
    if (i < s.length && s[i] == '(') {
      i++;
      final v = _expr();
      if (i >= s.length || s[i] != ')') throw const FormatException('paren');
      i++;
      return v;
    }
    final st = i;
    while (i < s.length && (RegExp(r'[0-9.]').hasMatch(s[i]))) {
      i++;
    }
    if (st == i) throw const FormatException('num');
    return double.parse(s.substring(st, i));
  }
}

String fmtNum(double v) =>
    v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(4).replaceFirst(RegExp(r'0+$'), '');

/// Rule-based tutor. It does not generate free text with a language model:
/// it solves arithmetic and linear equations step by step, explains the
/// built-in lessons in several styles, and says so when it cannot help.
class Tutor {
  static String reply(String input, String style, bool ar, Map<String, TopicStat> stats) {
    final text = input.trim();
    if (text.isEmpty) return ar ? 'اكتب سؤالك أولاً.' : 'Type a question first.';

    // 1. Linear equation: ax + b = c  (also with spaces, minus)
    final lin = RegExp(r'^(-?\d*\.?\d*)\s*x\s*(?:([+-])\s*(\d+\.?\d*))?\s*=\s*(-?\d+\.?\d*)$')
        .firstMatch(text.replaceAll(' ', ''));
    if (lin != null) {
      final aStr = lin[1]!;
      final a = aStr.isEmpty ? 1.0 : (aStr == '-' ? -1.0 : double.parse(aStr));
      final b = lin[3] == null ? 0.0 : (lin[2] == '-' ? -1 : 1) * double.parse(lin[3]!);
      final c = double.parse(lin[4]!);
      if (a == 0) return ar ? 'المعامل صفر، لا يمكن الحل.' : 'The coefficient of x is zero, so there is no single solution.';
      final x = (c - b) / a;
      final steps = StringBuffer();
      if (ar) {
        steps.writeln('الخطوة 1: انقل الحد الثابت: ${fmtNum(a)}x = ${fmtNum(c)} − (${fmtNum(b)}) = ${fmtNum(c - b)}');
        steps.writeln('الخطوة 2: اقسم على ${fmtNum(a)}: x = ${fmtNum(x)}');
        steps.write('تحقق: ${fmtNum(a)} × ${fmtNum(x)} + (${fmtNum(b)}) = ${fmtNum(a * x + b)} ✓');
      } else {
        steps.writeln('Step 1: move the constant: ${fmtNum(a)}x = ${fmtNum(c)} − (${fmtNum(b)}) = ${fmtNum(c - b)}');
        steps.writeln('Step 2: divide by ${fmtNum(a)}: x = ${fmtNum(x)}');
        steps.write('Check: ${fmtNum(a)} × ${fmtNum(x)} + (${fmtNum(b)}) = ${fmtNum(a * x + b)} ✓');
      }
      if (style == 'simple') {
        return ar ? 'الحل: x = ${fmtNum(x)}. اضغط "خطوة بخطوة" لتراها.' : 'x = ${fmtNum(x)}. Choose "Step-by-step" to see how.';
      }
      return steps.toString();
    }

    // 2. Plain arithmetic
    final v = MathEval.tryEval(text.replaceAll('=', '').replaceAll('?', ''));
    if (v != null && RegExp(r'[0-9]').hasMatch(text) && RegExp(r'[-+*/^×÷]').hasMatch(text)) {
      return ar
          ? 'الناتج: ${fmtNum(v)}\nالترتيب: الأقواس ثم الأسس ثم الضرب والقسمة ثم الجمع والطرح.'
          : 'Result: ${fmtNum(v)}\nOrder of operations: brackets, powers, multiply/divide, then add/subtract.';
    }

    // 3. Lesson concept lookup
    final low = text.toLowerCase();
    Topic? hit;
    var best = 0;
    for (final t in topics) {
      var score = 0;
      for (final w in [...t.nameEn.toLowerCase().split(RegExp(r'\W+')), ...t.nameAr.split(' ')]) {
        if (w.length > 2 && low.contains(w)) score += 2;
      }
      for (final f in t.flash) {
        for (final w in f[0].toLowerCase().split(RegExp(r'\W+'))) {
          if (w.length > 4 && low.contains(w)) score++;
        }
      }
      if (score > best) {
        best = score;
        hit = t;
      }
    }
    if (hit != null && best >= 2) {
      final mastery = ((stats[hit.id]?.mastery ?? 0.3) * 100).round();
      final lesson = hit.lesson(ar);
      final paras = lesson.split('\n\n');
      final head = ar ? 'عن "${hit.nameAr}" (إتقانك الحالي $mastery%):' : 'About "${hit.nameEn}" (your current mastery $mastery%):';
      switch (style) {
        case 'simple':
          return '$head\n${paras.first.split('. ').first}.';
        case 'detailed':
          return '$head\n$lesson';
        case 'example':
          return '$head\n${paras.length > 1 ? paras.last : paras.first}';
        case 'steps':
          final sents = paras.first.split(RegExp(r'(?<=[.؟!])\s+'));
          final b = StringBuffer(head);
          for (var k = 0; k < sents.length; k++) {
            b.write('\n${k + 1}. ${sents[k]}');
          }
          return b.toString();
        default: // practice
          return '$head\n${ar ? 'جرّب هذا السؤال بنفسك من قسم التدريب. ' : 'Try practice questions on this topic in the Practice tab. '}'
              '${ar ? 'سؤال توجيهي: ' : 'Guiding question: '}${hit.flash.first[0]}';
      }
    }
    return ar
        ? 'لا أستطيع الإجابة على هذا بدقة. أستطيع: حل العمليات الحسابية والمعادلات الخطية (مثل 2x+5=17) وشرح دروس الرياضيات والعلوم والبرمجة الموجودة في التطبيق. هذا المساعد يعمل بقواعد وليس نموذج لغة، ولن يخمّن إجابات.'
        : 'I can\'t answer that reliably. I can solve arithmetic and linear equations (like 2x+5=17) and explain the maths, science and programming lessons in this app. This tutor is rule-based, not a language model, and it will not guess answers.';
  }
}
