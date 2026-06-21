path = "lib/pages/questions_page.dart"

with open(path, "r", encoding="utf-8") as f:
    content = f.read()

changes = []

# 1) زرار "Add all"
old1 = """                                              );
                                            }
                                            setState(() {});
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar("""
new1 = """                                              );
                                            }
                                            ExamStore.persistActiveSheet(
                                              fileId: _activeFileId,
                                              fileName: _activeFileName,
                                              pageCount: _totalPages,
                                            );
                                            setState(() {});
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar("""

if "ExamStore.persistActiveSheet" in content and old1 not in content:
    changes.append("ℹ️  زرار Add all متعدل بالفعل")
elif old1 in content:
    content = content.replace(old1, new1)
    changes.append("✅ اتعدل زرار Add all")
else:
    changes.append("⚠️ مالقيتش زرار Add all بنفس الصيغة")

# 2) onAddToExam الفردي
old2 = """                                              difficulty:
                                                  question['difficulty'] ?? '',
                                            ),
                                          );
                                          setState(() {});
                                        },"""
new2 = """                                              difficulty:
                                                  question['difficulty'] ?? '',
                                            ),
                                          );
                                          ExamStore.persistActiveSheet(
                                            fileId: _activeFileId,
                                            fileName: _activeFileName,
                                            pageCount: _totalPages,
                                          );
                                          setState(() {});
                                        },"""

if old2 in content:
    content = content.replace(old2, new2)
    changes.append("✅ اتعدل onAddToExam الفردي")
elif "persistActiveSheet" in content and old2 not in content:
    changes.append("ℹ️  onAddToExam متعدل بالفعل أو مش لاقيه - افحص يدوي")
else:
    changes.append("⚠️ مالقيتش onAddToExam بنفس الصيغة")

with open(path, "w", encoding="utf-8") as f:
    f.write(content)

print("\n".join(changes))
