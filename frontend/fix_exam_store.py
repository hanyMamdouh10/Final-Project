path = "lib/pages/exam_models.dart"

with open(path, "r", encoding="utf-8") as f:
    content = f.read()

old = """  static void addQuestion(ExamQuestion q) {
    final list = activeOrNull?.questions;
    if (list == null) return;
    final alreadyExists =
    list.any((e) => _normalize(e.question) == _normalize(q.question));
    if (!alreadyExists) list.add(q);
  }"""

new = """  static void addQuestion(ExamQuestion q) {
    // ✅ لو مفيش active sheet نعمل واحدة جديدة تلقائيًا
    final sheet = activeOrNull ?? newSheet();
    final alreadyExists =
        sheet.questions.any((e) => _normalize(e.question) == _normalize(q.question));
    if (!alreadyExists) sheet.questions.add(q);
  }"""

if old not in content:
    print("⚠️  مالقيتش الكود بنفس الصيغة بالظبط - افتح الملف وعدل يدوي")
else:
    content = content.replace(old, new)
    with open(path, "w", encoding="utf-8") as f:
        f.write(content)
    print("✅ اتعدلت addQuestion في " + path)
