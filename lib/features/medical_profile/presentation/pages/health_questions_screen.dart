import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:digl/features/medical_profile/models/health_profile_model.dart';
import 'package:digl/features/medical_profile/services/diagnosis_service.dart';
import 'package:digl/features/medical_profile/presentation/pages/diagnosis_result_screen.dart';

class HealthQuestionsScreen extends StatefulWidget {
  const HealthQuestionsScreen({super.key});

  @override
  State<HealthQuestionsScreen> createState() => _HealthQuestionsScreenState();
}

class _HealthQuestionsScreenState extends State<HealthQuestionsScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  int _currentStep = 0;

  // متغيرات الأسئلة
  late int _age;
  String _gender = 'ذكر';
  bool _hasChronicDisease = false;
  String _chronicDiseaseDetails = '';
  String _symptoms = '';
  DateTime? _symptomStartDate;
  int _painLevel = 5;

  final List<String> _genderOptions = ['ذكر', 'أنثى'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ملفك الصحي'),
        centerTitle: true,
        backgroundColor: const Color(0xFF3A86FF),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                children: [
                  _buildProgressBar(),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildCurrentQuestion(),
                          const SizedBox(height: 32),
                          _buildNavigationButtons(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildProgressBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: const Color(0xFF3A86FF).withOpacity(0.1),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(6, (index) {
              return Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: index <= _currentStep
                      ? const Color(0xFF3A86FF)
                      : Colors.grey[300],
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      color: index <= _currentStep ? Colors.white : Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 8),
          Text(
            'السؤال ${_currentStep + 1} من 6',
            style: const TextStyle(fontSize: 14, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentQuestion() {
    switch (_currentStep) {
      case 0:
        return _buildAgeQuestion();
      case 1:
        return _buildGenderQuestion();
      case 2:
        return _buildChronicDiseaseQuestion();
      case 3:
        return _buildSymptomsQuestion();
      case 4:
        return _buildSymptomStartDateQuestion();
      case 5:
        return _buildPainLevelQuestion();
      default:
        return const SizedBox();
    }
  }

  Widget _buildAgeQuestion() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '1. ما عمرك؟',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        TextFormField(
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: 'أدخل عمرك',
            prefixIcon: const Icon(Icons.cake),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'الرجاء إدخال عمرك';
            }
            final age = int.tryParse(value);
            if (age == null || age < 1 || age > 150) {
              return 'الرجاء إدخال عمر صحيح';
            }
            return null;
          },
          onSaved: (value) => _age = int.parse(value!),
        ),
      ],
    );
  }

  Widget _buildGenderQuestion() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '2. ما جنسك؟',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButton<String>(
            value: _gender,
            isExpanded: true,
            underline: const SizedBox(),
            items: _genderOptions.map((gender) {
              return DropdownMenuItem(
                value: gender,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(gender),
                ),
              );
            }).toList(),
            onChanged: (value) {
              setState(() => _gender = value ?? 'ذكر');
            },
          ),
        ),
      ],
    );
  }

  Widget _buildChronicDiseaseQuestion() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '3. هل تعاني من مرض مزمن؟',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _hasChronicDisease = true),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: _hasChronicDisease
                          ? const Color(0xFF3A86FF)
                          : Colors.grey,
                      width: _hasChronicDisease ? 2 : 1,
                    ),
                    borderRadius: BorderRadius.circular(8),
                    color: _hasChronicDisease
                        ? const Color(0xFF3A86FF).withOpacity(0.1)
                        : Colors.transparent,
                  ),
                  child: const Text(
                    'نعم',
                    style: TextStyle(fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _hasChronicDisease = false),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: !_hasChronicDisease
                          ? const Color(0xFF3A86FF)
                          : Colors.grey,
                      width: !_hasChronicDisease ? 2 : 1,
                    ),
                    borderRadius: BorderRadius.circular(8),
                    color: !_hasChronicDisease
                        ? const Color(0xFF3A86FF).withOpacity(0.1)
                        : Colors.transparent,
                  ),
                  child: const Text(
                    'لا',
                    style: TextStyle(fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ],
        ),
        if (_hasChronicDisease) ...[
          const SizedBox(height: 16),
          TextFormField(
            initialValue: _chronicDiseaseDetails,
            decoration: InputDecoration(
              hintText: 'اذكر نوع المرض المزمن',
              prefixIcon: const Icon(Icons.health_and_safety),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onChanged: (value) => _chronicDiseaseDetails = value,
          ),
        ],
      ],
    );
  }

  Widget _buildSymptomsQuestion() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '4. ما الأعراض الحالية؟',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        TextFormField(
          initialValue: _symptoms,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: 'صف الأعراض التي تشعر بها (مثل: سعال، حمى، ألم في الرأس)',
            prefixIcon: const Icon(Icons.format_align_left),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'الرجاء وصف الأعراض';
            }
            return null;
          },
          onChanged: (value) => _symptoms = value,
        ),
      ],
    );
  }

  Widget _buildSymptomStartDateQuestion() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '5. منذ متى بدأت الأعراض؟',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        GestureDetector(
          onTap: _selectDate,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today, color: Color(0xFF3A86FF)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _symptomStartDate == null
                        ? 'اختر التاريخ'
                        : DateFormat('yyyy-MM-dd', 'ar_SA')
                            .format(_symptomStartDate!),
                    style: TextStyle(
                      fontSize: 16,
                      color: _symptomStartDate == null
                          ? Colors.grey
                          : Colors.black,
                    ),
                  ),
                ),
                const Icon(Icons.arrow_forward_ios, color: Colors.grey),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPainLevelQuestion() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '6. درجة الألم أو التعب (1-10)',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('بدون ألم'),
                Text(
                  '$_painLevel',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF3A86FF),
                  ),
                ),
                const Text('ألم شديد جداً'),
              ],
            ),
            const SizedBox(height: 16),
            Slider(
              value: _painLevel.toDouble(),
              min: 1,
              max: 10,
              divisions: 9,
              label: _painLevel.toString(),
              activeColor: const Color(0xFF3A86FF),
              onChanged: (value) {
                setState(() => _painLevel = value.toInt());
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildNavigationButtons() {
    return Row(
      children: [
        if (_currentStep > 0)
          Expanded(
            child: ElevatedButton(
              onPressed: () => setState(() => _currentStep--),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey[300],
                foregroundColor: Colors.black,
              ),
              child: const Text('السابق'),
            ),
          ),
        if (_currentStep > 0) const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: _handleNext,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3A86FF),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: Text(
              _currentStep == 5 ? 'إرسال' : 'التالي',
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  void _handleNext() {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    if (_currentStep < 5) {
      setState(() => _currentStep++);
    } else {
      _submitHealthProfile();
    }
  }

  Future<void> _selectDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
    );

    if (pickedDate != null) {
      setState(() => _symptomStartDate = pickedDate);
    }
  }

  Future<void> _submitHealthProfile() async {
    if (_symptomStartDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء اختيار تاريخ بدء الأعراض')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('لم يتم العثور على المستخدم');

      // حفظ الملف الصحي
      final healthProfile = HealthProfile(
        id: '',
        patientId: user.uid,
        age: _age,
        gender: _gender,
        hasChronicDisease: _hasChronicDisease,
        chronicDiseaseDetails: _hasChronicDisease ? _chronicDiseaseDetails : null,
        symptoms: _symptoms,
        symptomStartDate: _symptomStartDate!.toIso8601String(),
        painLevel: _painLevel,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // حفظ في Firestore
      final docRef = await FirebaseFirestore.instance
          .collection('patients')
          .doc(user.uid)
          .collection('medical_profile')
          .add(healthProfile.toFirestore());

      // إجراء التشخيص المبدئي
      final diagnosis = DiagnosisService.analyzeSymptons(
        age: _age,
        gender: _gender,
        hasChronicDisease: _hasChronicDisease,
        chronicDiseaseDetails: _chronicDiseaseDetails,
        symptoms: _symptoms,
        symptomStartDate: _symptomStartDate!.toIso8601String(),
        painLevel: _painLevel,
      );

      // حفظ نتيجة التشخيص
      await FirebaseFirestore.instance
          .collection('patients')
          .doc(user.uid)
          .collection('diagnosis_results')
          .add(diagnosis.toFirestore());

      if (!mounted) return;

      // الانتقال إلى شاشة النتائج
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => DiagnosisResultScreen(
            diagnosis: diagnosis,
            healthProfile: healthProfile,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}
