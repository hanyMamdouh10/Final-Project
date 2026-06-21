path = "lib/pages/exam_page.dart"

with open(path, "r", encoding="utf-8") as f:
    content = f.read()

changes = []

# 1) _removeQuestion
old1 = """  void _removeQuestion(ExamQuestion target) async {
    setState(() {
      ExamStore.questions.removeWhere((q) => q.id == target.id);
    });
    final activeSheet = ExamStore.activeOrNull;
    if (activeSheet?.dbId != null) {
      await _examService.update(
        activeSheet!.dbId!,
        ExamStore.questions.map((q) => q.toMap()).toList(),
      );
    }
  }"""
new1 = """  void _removeQuestion(ExamQuestion target) async {
    setState(() {
      ExamStore.questions.removeWhere((q) => q.id == target.id);
    });
    await ExamStore.persistActiveSheet(
      fileId: _activeFileId,
      fileName: _activeFileName,
      pageCount: widget.pageCount,
    );
  }"""
if old1 in content:
    content = content.replace(old1, new1)
    changes.append("✅ اتعدلت _removeQuestion")
elif "persistActiveSheet" in content.split("_removeQuestion")[1][:600] if "_removeQuestion" in content else False:
    changes.append("ℹ️  _removeQuestion متعدلة بالفعل")
else:
    changes.append("⚠️ مالقيتش _removeQuestion بنفس الصيغة")

# 2) _clearAll button
old2 = """                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        setState(() => ExamStore.clear());
                        Navigator.pop(ctx);
                        final activeSheet = ExamStore.activeOrNull;
                        if (activeSheet?.dbId != null) {
                          await _examService.update(activeSheet!.dbId!, []);
                        }
                      },"""
new2 = """                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        setState(() => ExamStore.clear());
                        Navigator.pop(ctx);
                        await ExamStore.persistActiveSheet(
                          fileId: _activeFileId,
                          fileName: _activeFileName,
                          pageCount: widget.pageCount,
                        );
                      },"""
if old2 in content:
    content = content.replace(old2, new2)
    changes.append("✅ اتعدل زرار Clear All")
else:
    changes.append("⚠️ مالقيتش زرار Clear All بنفس الصيغة")

# 3) _generate() في _GenerateQuestionsPanelState
old3 = """      final activeSheet = ExamStore.activeOrNull;
      if (activeSheet?.dbId != null) {
        final questionsToSave = ExamStore.questions.map((q) => q.toMap()).toList();
        await _examService.update(activeSheet!.dbId!, questionsToSave);
      }"""
new3 = """      await ExamStore.persistActiveSheet(
        fileId: widget.fileId,
        fileName: widget.fileName,
        pageCount: _totalPages,
      );"""
if old3 in content:
    content = content.replace(old3, new3)
    changes.append("✅ اتعدلت _generate()")
else:
    changes.append("⚠️ مالقيتش _generate() بنفس الصيغة")

with open(path, "w", encoding="utf-8") as f:
    f.write(content)

print("\n".join(changes))
