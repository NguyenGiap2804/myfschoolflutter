class Attendance {
  final int attendanceID;
  final String studentID;
  final String subjectCode;
  final String classCode;
  final String attendDate;
  final String status; // 'Present', 'Absent', 'Late'
  final String note;

  Attendance({
    required this.attendanceID,
    required this.studentID,
    required this.subjectCode,
    this.classCode = '',
    required this.attendDate,
    required this.status,
    this.note = '',
  });
}

class AttendanceClassInfo {
  final String classCode;
  final String className;
  final String subjectCode;
  final String subjectName;
  final String teacher;
  final String room;
  final String semester;
  final String academicYear;
  final int studentCount;

  AttendanceClassInfo({
    required this.classCode,
    required this.className,
    required this.subjectCode,
    required this.subjectName,
    required this.teacher,
    required this.room,
    required this.semester,
    required this.academicYear,
    required this.studentCount,
  });
}

class StudentInClass {
  final String studentID;
  final String fullName;
  final String email;

  StudentInClass({
    required this.studentID,
    required this.fullName,
    this.email = '',
  });
}
