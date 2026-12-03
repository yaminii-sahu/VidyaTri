import 'package:flutter/material.dart';
import 'package:vidyatri/main.dart';
import '../services/app_data.dart';

class UsernamePage extends StatefulWidget {
  const UsernamePage({super.key});

  @override
  State<UsernamePage> createState() => _UsernamePageState();
}

class _UsernamePageState extends State<UsernamePage> {
  final TextEditingController usernameController = TextEditingController();

  String? selectedClass;
  String? selectedMedium;

  

  @override
  void dispose() {
    usernameController.dispose();
    super.dispose();
  }

  Future<void> continueToHome() async {
    final username = usernameController.text.trim();

    if (username.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a username'),
        ),
      );
      return;
    }

    if (selectedClass == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select your class'),
        ),
      );
      return;
    }

    if (selectedMedium == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select your medium'),
        ),
      );
      return;
    }

    AppData.updateStudent(
      name: username,
      studentClass: int.parse(selectedClass!),
      medium: selectedMedium!,
    );
    await AppData.setLoggedIn(true);

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const MainNavigation(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FF),
      body: SafeArea(
         child: SingleChildScrollView(
          keyboardDismissBehavior:
              ScrollViewKeyboardDismissBehavior.onDrag,

          padding: const EdgeInsets.symmetric(
            horizontal: 28,
            vertical: 30,
          ),
       
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
          

              // VT Logo
              Center(
                child: Container(
                  width: 90,
                  height: 90,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F1E35),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Image.asset(
                    'icon.png',
                    width: 90,
                    height: 90,
                    fit: BoxFit.cover,
                  ),
                ),
              ),

              const SizedBox(height: 30),

              const Text(
                'Welcome to VidyaTri!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF0F1E35),
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Tell us a little about yourself',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.amberAccent,
                  fontSize: 16,
                ),
              ),

              const SizedBox(height: 28),

              // Username
              TextField(
                controller: usernameController,
                style: const TextStyle(
                  color: Colors.black,
                ),
                decoration: InputDecoration(
                  hintText: 'Enter your username',
                  hintStyle: const TextStyle(
                    color: Colors.black54,
                  ),
                  prefixIcon: const Icon(
                    Icons.person_outline,
                    color: Color(0xFF0F1E35),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),

              const SizedBox(height: 15),

              // Class Dropdown
              DropdownButtonFormField<String>(
  initialValue: selectedClass,
  isExpanded: true,

  decoration: InputDecoration(
      labelText: 'Class',
        labelStyle: const TextStyle(
                    color: Colors.black54,
                  ),
    prefixIcon: const Icon(
      Icons.school_outlined,
      color: Color(0xFF142B52),
    ),

    filled: true,
    fillColor: Colors.white,

    

    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(24),
      borderSide: const BorderSide(
        color: Color(0xFFD0D5E2),
        width: 1.5,
      ),
    ),

    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(24),
      borderSide: const BorderSide(
        color: Color(0xFFB8A8FF),
        width: 2,
      ),
    ),

    contentPadding: const EdgeInsets.symmetric(
      horizontal: 20,
      vertical: 20,
    ),
  ),

  dropdownColor: Colors.white,

  icon: const Icon(
    Icons.keyboard_arrow_down,
    color: Color(0xFF142B52),
  ),

  style: const TextStyle(
    color: Color(0xFF142B52),
    fontSize: 18,
    fontWeight: FontWeight.w500,
  ),

  items: const [
     DropdownMenuItem(
      value: '1',
      child: Text('Class 1'),
    ),
     DropdownMenuItem(
      value: '2',
      child: Text('Class 2'),
    ),
     DropdownMenuItem(
      value: '3',
      child: Text('Class 3'),
    ),
     DropdownMenuItem(
      value: '4',
      child: Text('Class 4'),
    ),
     DropdownMenuItem(
      value: '5',
      child: Text('Class 5'),
    ),
    DropdownMenuItem(
      value: '6',
      child: Text('Class 6'),
    ),
    DropdownMenuItem(
      value: '7',
      child: Text('Class 7'),
    ),
    DropdownMenuItem(
      value: '8',
      child: Text('Class 8'),
    ),
    DropdownMenuItem(
      value: '9',
      child: Text('Class 9'),
    ),
    DropdownMenuItem(
      value: '10',
      child: Text('Class 10'),
    ),
    DropdownMenuItem(
      value: '11',
      child: Text('Class 11'),
    ),
    DropdownMenuItem(
      value: '12',
      child: Text('Class 12'),
    ),
  ],

  onChanged: (String? value) {
    setState(() {
      selectedClass = value;
    });
  },
),
              const SizedBox(height: 15),

            
             // Medium
InputDecorator(
  decoration: InputDecoration(
    prefixIcon: const Icon(
      Icons.language,
      color: Color(0xFF0F1E35),
    ),
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
    ),
  ),
  child: RadioGroup<String>(
    groupValue: selectedMedium,
    onChanged: (value) {
      setState(() {
        selectedMedium = value;
      });
    },
    child: Row(
      children: [
        Expanded(
          child: RadioListTile<String>(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'English',
              style: TextStyle(
                color: Colors.black,
              ),
            ),
            value: 'English',
            activeColor: const Color(0xFF0F1E35),
          ),
        ),
        Expanded(
          child: RadioListTile<String>(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Hindi',
              style: TextStyle(
                color: Colors.black,
              ),
            ),
            value: 'Hindi',
            activeColor: const Color(0xFF0F1E35),
          ),
        ),
      ],
    ),
  ),
),
              // Continue Button
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: continueToHome,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    foregroundColor: const Color(0xFF0F1E35),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: const Text(
                    'Continue',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}