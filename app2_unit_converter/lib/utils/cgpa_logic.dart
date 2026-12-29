
class Course {
  final String name;
  final int creditUnit;
  final String grade;

  const Course({
    required this.name,
    required this.creditUnit,
    required this.grade,
  });
}

class CgpaLogic {
  static const Map<String, double> gradePoints = {
    'A': 5,
    'B': 4,
    'C': 3,
    'D': 2,
    'E': 1,
    'F': 0,
  };

  static double calculateGPA(List<Course> courses) {
    if (courses.isEmpty) return 0;

    double totalGradePoints = 0;
    int totalCreditUnits = 0;

    for (final course in courses) {
      final point = gradePoints[course.grade];

      if (point == null || course.creditUnit <= 0) {
        throw ArgumentError('Invalid course information');
      }

      totalGradePoints += course.creditUnit * point;
      totalCreditUnits += course.creditUnit;
    }

    if (totalCreditUnits == 0) return 0;

    return totalGradePoints / totalCreditUnits;
  }
}
