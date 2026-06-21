path = "lib/pages/exam_page.dart"

with open(path, "r", encoding="utf-8") as f:
    lines = f.readlines()

idx = 37  # 0-indexed يعني سطر 38

if lines[idx].strip() == "final ExamService _examService = ExamService();":
    del lines[idx]
    with open(path, "w", encoding="utf-8") as f:
        f.writelines(lines)
    print(f"✅ اتمسح السطر {idx + 1} (غير المستخدم في _ExamPageState)")
else:
    print(f"⚠️ السطر {idx + 1} مش زي المتوقع، النص الفعلي:")
    print(repr(lines[idx]))
