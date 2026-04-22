class Grade {
  final int gradeID;
  final String studentID;
  final String subjectCode;
  final String semester;
  final String academicYear;
  final double score;
  final String? letterGrade;
  final double gpa;
  final String? teacherRemarks;

  Grade({
    required this.gradeID,
    required this.studentID,
    required this.subjectCode,
    required this.semester,
    required this.academicYear,
    required this.score,
    this.letterGrade,
    this.gpa = 0.0,
    this.teacherRemarks,
  });

  // Factory: Chuyển Map JSON → Grade object
  factory Grade.fromJson(Map<String, dynamic> json) {
    return Grade(
      gradeID: json['gradeID'] ?? 0,
      studentID: json['studentID'] ?? '',
      subjectCode: json['subjectCode'] ?? '',
      semester: json['semester'] ?? '',
      academicYear: json['academicYear'] ?? '',
      score: (json['score'] as num?)?.toDouble() ?? 0.0,
      letterGrade: json['letterGrade'],
      gpa: (json['gpa'] as num?)?.toDouble() ?? 0.0,
      teacherRemarks: json['teacherRemarks'],
    );
  }

  // Chuyển Grade → Map JSON để gửi lên server
  Map<String, dynamic> toJson() {
    return {
      'studentID': studentID,
      'subjectCode': subjectCode,
      'semester': semester,
      'academicYear': academicYear,
      'score': score,
      'letterGrade': letterGrade ?? '',
      'gpa': gpa,
      'teacherRemarks': teacherRemarks ?? '',
    };
  }
}
