abstract final class AcademicCatalog {
  static const String defaultUniversity = 'Addis Ababa University';

  static const List<String> universities = [
    'Addis Ababa University',
    'Adama Science & Technology University',
    'Bahir Dar University',
    'Jimma University',
    'Hawassa University',
    'Mekelle University',
  ];

  static const List<String> defaultDepartments = [
    'Computer Science',
    'Information Technology',
    'Software Engineering',
    'Electrical Engineering',
    'Mechanical Engineering',
    'Business Administration',
    'Applied Mathematics',
  ];

  static const List<String> academicYears = [
    '1st Year',
    '2nd Year',
    '3rd Year',
    '4th Year',
    '5th Year',
  ];

  static const List<String> semesters = ['Semester 1', 'Semester 2'];

  static String shortDepartmentName(String department) {
    final lower = department.toLowerCase();
    if (lower == 'computer science') return 'CS';
    if (lower == 'information technology') return 'IT';
    if (lower == 'software engineering') return 'SE';
    if (lower == 'electrical engineering') return 'EE';
    if (lower == 'mechanical engineering') return 'ME';
    final words = department.trim().split(RegExp(r'\s+'));
    if (words.length >= 2) {
      return words.map((w) => w.isEmpty ? '' : w[0].toUpperCase()).join();
    }
    return department;
  }
}
