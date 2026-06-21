path = "lib/pages/exam_models.dart"

with open(path, "r", encoding="utf-8") as f:
    lines = f.readlines()

full_text = "".join(lines)

if "static final ExamService _service" in full_text:
    print("ℹ️  _service موجودة بالفعل - مفيش حاجة هتتعمل")
else:
    idx = None
    for i, line in enumerate(lines):
        if line.strip() == "static final List<ExamSheet> sheets = [];":
            idx = i
            break

    if idx is None:
        print("⚠️ مالقيتش سطر 'static final List<ExamSheet> sheets = [];' - ابعتلي output دي:")
        print(repr(full_text[2000:2400]))
    else:
        lines.insert(idx + 1, "  static final ExamService _service = ExamService();\n")
        with open(path, "w", encoding="utf-8") as f:
            f.writelines(lines)
        print(f"✅ اتضافت _service instance بعد السطر {idx + 1}")
