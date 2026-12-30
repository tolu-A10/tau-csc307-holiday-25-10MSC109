import 'package:material_ui/material_ui.dart';
import 'unit_converter.dart';
import 'cgpa_calculator.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.blue,
          title: const Text(
            'Smart Student Utility',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          bottom: const
          TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.black87,
            indicatorColor: Colors.white,
            indicatorWeight: 3,
            tabs: [
              Tab(text: 'Unit Converter'),
              Tab(text: 'CGPA Calculator'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            UnitConverterScreen(),
            CgpaCalculatorScreen(),
          ],
        ),
      ),
    );
  }
}

