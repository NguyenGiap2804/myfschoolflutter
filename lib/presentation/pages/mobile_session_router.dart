import 'package:flutter/material.dart';
import 'package:myfschools/data/datasources/auth_controller.dart';
import 'package:myfschools/presentation/pages/home_wrapper_screen.dart';
import 'package:myfschools/presentation/pages/parent_wrapper_screen.dart';

bool supportsMobileRole(AuthSession session) {
  return session.isStudent || session.isParent;
}

bool hasActiveMobileRole(AuthSession session) {
  return session.activeRole == 'STUDENT' || session.activeRole == 'PARENT';
}

Widget buildMobileHome(AuthSession session) {
  switch (session.activeRole) {
    case 'STUDENT':
      return HomeWrapperScreen(
        studentId: session.studentReference,
        fullName: session.fullName,
        email: session.email,
      );
    case 'PARENT':
      return ParentWrapperScreen(
        userId: session.userId,
        fullName: session.fullName,
        email: session.email,
      );
    default:
      throw ArgumentError('Unsupported mobile role: ${session.activeRole}');
  }
}
