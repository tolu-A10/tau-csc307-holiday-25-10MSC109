
import 'package:material_ui/material_ui.dart';
import '../utils/cgpa_logic.dart';

class CgpaCalculatorScreen extends StatefulWidget {
  const CgpaCalculatorScreen({super.key});

  @override
  State<CgpaCalculatorScreen> createState() =>
      _CgpaCalculatorScreenState();
}

class _CgpaCalculatorScreenState
    extends State<CgpaCalculatorScreen> {
  final TextEditingController courseController =
  TextEditingController();

  final TextEditingController unitController =
  TextEditingController();

  final GlobalKey<FormState> formKey =
  GlobalKey<FormState>();

  final List<Course> courses = [];

  String selectedGrade = 'A';

  double gpa = 0;

  void addCourse() {
    if (!formKey.currentState!.validate()) return;

    final courseName = courseController.text.trim();
    final units = int.parse(unitController.text.trim());

    setState(() {
      courses.add(
        Course(
          name: courseName,
          creditUnit: units,
          grade: selectedGrade,
        ),
      );

      calculateResult();

      courseController.clear();
      unitController.clear();
      selectedGrade = 'A';
    });
  }

  void calculateResult() {
    gpa = CgpaLogic.calculateGPA(courses);
  }

  void removeCourse(int index) {
    setState(() {
      courses.removeAt(index);
      calculateResult();
    });
  }

  @override
  void dispose() {
    courseController.dispose();
    unitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quick CGPA Calculator',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Add your courses and calculate your GPA.',
            style: TextStyle(color: Colors.grey),
          ),

          const SizedBox(height: 25),

          Card(
            elevation: 1,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Add Course',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 18),

                    TextFormField(
                      controller: courseController,
                      decoration: const InputDecoration(
                        labelText: 'Course name / code',
                        hintText: 'e.g. CSC301',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.book),
                      ),
                      validator: (value) {
                        if (value == null ||
                            value.trim().isEmpty) {
                          return 'Enter course name';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 15),

                    TextFormField(
                      controller: unitController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Credit units',
                        hintText: 'e.g. 3',
                        border: OutlineInputBorder(),
                        prefixIcon:
                        Icon(Icons.confirmation_number),
                      ),
                      validator: (value) {
                        if (value == null ||
                            value.trim().isEmpty) {
                          return 'Enter credit units';
                        }

                        final units =
                        int.tryParse(value.trim());

                        if (units == null || units <= 0) {
                          return 'Enter a positive whole number';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 15),

                    DropdownButtonFormField<String>(
                      initialValue: selectedGrade,
                      decoration: const InputDecoration(
                        labelText: 'Select Grade',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.grade),
                      ),
                      items: CgpaLogic.gradePoints.keys
                          .map((grade) {
                        return DropdownMenuItem(
                          value: grade,
                          child: Text(
                            '$grade - ${CgpaLogic.gradePoints[grade]!.toInt()} points',
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() {
                          selectedGrade = value;
                        });
                      },
                    ),

                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: addCourse,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Course'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                          const Color(0xFF2457C5),
                          foregroundColor: Colors.white,
                          padding:
                          const EdgeInsets.symmetric(
                            vertical: 15,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 25),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Added Courses',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${courses.length} courses',
                style: const TextStyle(
                  color: Colors.grey,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          if (courses.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Center(
                  child: Column(
                    children: const [
                      Icon(
                        Icons.library_books_outlined,
                        size: 40,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 10),
                      Text(
                        'No courses added yet.',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            ...courses.asMap().entries.map((entry) {
              final index = entry.key;
              final course = entry.value;

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor:
                    const Color(0xFF2457C5),
                    child: Text(
                      course.grade,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    course.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    '${course.creditUnit} Credit Units',
                  ),
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.red,
                    ),
                    tooltip: 'Remove course',
                    onPressed: () => removeCourse(index),
                  ),
                ),
              );
            }),

          const SizedBox(height: 20),

          Card(
            color: const Color(0xFF2457C5),
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                children: [
                  const Icon(
                    Icons.school,
                    color: Colors.white,
                    size: 35,
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'Your GPA',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    gpa.toStringAsFixed(2),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 38,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Calculated from your added courses',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),

                  const SizedBox(height: 15),

                  Text(
                    'Total Credit Units: ${courses.fold<int>(0, (sum, course) => sum + course.creditUnit)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 15),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: courses.isEmpty
                  ? null
                  : () {
                setState(() {
                  courses.clear();
                  gpa = 0;
                });
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Clear All Courses'),
            ),
          ),
        ],
      ),
    );
  }
}

