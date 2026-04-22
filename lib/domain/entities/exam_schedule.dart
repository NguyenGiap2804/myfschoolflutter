class ExamScheduleModel {
  final int examID;
  final String userEmail;
  final String subjectCode;
  final String subjectName;
  final String examDate;
  final String examTime;
  final String room;
  final String examFormat;

  ExamScheduleModel({
    required this.examID,
    required this.userEmail,
    required this.subjectCode,
    required this.subjectName,
    required this.examDate,
    required this.examTime,
    required this.room,
    required this.examFormat,
  });

  factory ExamScheduleModel.fromJson(Map<String, dynamic> json) {
    return ExamScheduleModel(
      examID: json['examID'] ?? 0,
      userEmail: json['userEmail'] ?? '',
      subjectCode: json['subjectCode'] ?? '',
      subjectName: json['subjectName'] ?? '',
      examDate: json['examDate'] ?? '',
      examTime: json['examTime'] ?? '',
      room: json['room'] ?? '',
      examFormat: json['examFormat'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'examID': examID,
      'userEmail': userEmail,
      'subjectCode': subjectCode,
      'subjectName': subjectName,
      'examDate': examDate,
      'examTime': examTime,
      'room': room,
      'examFormat': examFormat,
    };
  }
}
