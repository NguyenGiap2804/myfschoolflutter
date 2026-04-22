import 'package:myfschools/domain/entities/attendance.dart';

class AttendanceModel extends Attendance {
  AttendanceModel({
    required super.attendanceID,
    required super.studentID,
    required super.subjectCode,
    super.classCode,
    required super.attendDate,
    required super.status,
    super.note,
  });

  factory AttendanceModel.fromJson(Map<String, dynamic> json) => AttendanceModel(
        attendanceID: json['attendanceID'] ?? 0,
        studentID: json['studentID'] ?? '',
        subjectCode: json['subjectCode'] ?? '',
        classCode: json['classCode'] ?? '',
        attendDate: json['attendDate'] ?? '',
        status: json['status'] ?? 'Present',
        note: json['note'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'studentID': studentID,
        'subjectCode': subjectCode,
        'classCode': classCode,
        'attendDate': attendDate,
        'status': status,
        'note': note,
      };
}

class ClassInfoModel extends AttendanceClassInfo {
  ClassInfoModel({
    required super.classCode,
    required super.className,
    required super.subjectCode,
    required super.subjectName,
    required super.teacher,
    required super.room,
    required super.semester,
    required super.academicYear,
    required super.studentCount,
  });

  factory ClassInfoModel.fromJson(Map<String, dynamic> json) => ClassInfoModel(
        classCode: json['classCode'] ?? '',
        className: json['className'] ?? '',
        subjectCode: json['subjectCode'] ?? '',
        subjectName: json['subjectName'] ?? '',
        teacher: json['teacher'] ?? '',
        room: json['room'] ?? '',
        semester: json['semester'] ?? '',
        academicYear: json['academicYear'] ?? '',
        studentCount: json['studentCount'] ?? 0,
      );
}

class StudentInClassModel extends StudentInClass {
  StudentInClassModel({
    required super.studentID,
    required super.fullName,
    super.email,
  });

  factory StudentInClassModel.fromJson(Map<String, dynamic> json) => StudentInClassModel(
        studentID: json['studentID'] ?? '',
        fullName: json['fullName'] ?? '',
        email: json['email'] ?? '',
      );
}
