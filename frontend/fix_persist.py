path = "lib/pages/exam_models.dart"

with open(path, "r", encoding="utf-8") as f:
    content = f.read()

changes = []

# 1) الـ import
old1 = "import 'package:flutter/material.dart';"
new1 = "import 'package:flutter/material.dart';\nimport '../services/exam_service.dart';"
if new1 in content:
    changes.append("ℹ️  الـ import موجود بالفعل")
elif old1 in content:
    content = content.replace(old1, new1, 1)
    changes.append("✅ اتضاف import لـ exam_service.dart")
else:
    changes.append("⚠️ مالقيتش مكان الـ import")

# 2) instance من ExamService
old2 = """  static final List<ExamSheet> sheets = [];
  // ── الورقة النشطة حالياً ──
  static ExamSheet? _active;"""
new2 = """  static final List<ExamSheet> sheets = [];
  static final ExamService _service = ExamService();
  // ── الورقة النشطة حالياً ──
  static ExamSheet? _active;"""
if "static final ExamService _service" in content:
    changes.append("ℹ️  _service موجودة بالفعل")
elif old2 in content:
    content = content.replace(old2, new2)
    changes.append("✅ اتضافت _service instance")
else:
    changes.append("⚠️ مالقيتش مكان الـ _service instance")

# 3) persistActiveSheet بعد addQuestion
old3 = """  static void addQuestion(ExamQuestion q) {
    // ✅ لو مفيش active sheet نعمل واحدة جديدة تلقائيًا
    final sheet = activeOrNull ?? newSheet();
    final alreadyExists =
        sheet.questions.any((e) => _normalize(e.question) == _normalize(q.question));
    if (!alreadyExists) sheet.questions.add(q);
  }"""
new3 = old3 + """

  // ✅ يحفظ الـ sheet النشطة في السيرفر — create لو معندهاش dbId، وإلا update
  static Future<void> persistActiveSheet({
    String? fileId,
    String? fileName,
    int? pageCount,
  }) async {
    final sheet = activeOrNull;
    if (sheet == null) return;

    if (sheet.dbId == null) {
      final created = await _service.create(
        title: sheet.title,
        fileId: fileId ?? sheet.fileId,
        fileName: fileName ?? sheet.fileName,
        pageCount: pageCount ?? sheet.pageCount,
      );
      if (created != null) {
        sheet.dbId = (created['id'] ?? created['_id'])?.toString();
      }
    }

    if (sheet.dbId != null) {
      await _service.update(
        sheet.dbId!,
        sheet.questions.map((q) => q.toMap()).toList(),
      );
    }
  }"""
if "static Future<void> persistActiveSheet" in content:
    changes.append("ℹ️  persistActiveSheet موجودة بالفعل")
elif old3 in content:
    content = content.replace(old3, new3)
    changes.append("✅ اتضافت persistActiveSheet")
else:
    changes.append("⚠️ مالقيتش addQuestion بنفس الصيغة")

with open(path, "w", encoding="utf-8") as f:
    f.write(content)

print("\n".join(changes))
