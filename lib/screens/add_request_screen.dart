
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';

class AddRequestScreen extends StatefulWidget {
  const AddRequestScreen({super.key});

  @override
  AddRequestScreenState createState() => AddRequestScreenState();
}

class AddRequestScreenState extends State<AddRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _patientNameController = TextEditingController();
  final _hospitalNameController = TextEditingController();
  final _contactNumberController = TextEditingController();
  String? _selectedBloodType;
  String? _selectedMunicipality;

  final List<String> _bloodTypes = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];
  final List<String> _municipalities = [
    'وهران', 'بئر الجير', 'السانية', 'عين الترك', 'أرزيو', 'بطيوة', 'قديل', 'سيدي الشحمي', // Add all municipalities
  ];

  Future<void> _submitRequest() async {
    if (_formKey.currentState!.validate()) {
      try {
        await FirebaseFirestore.instance.collection('blood_requests').add({
          'patient_name': _patientNameController.text,
          'hospital_name': _hospitalNameController.text,
          'contact_number': _contactNumberController.text,
          'blood_type': _selectedBloodType,
          'municipality': _selectedMunicipality,
          'state': 'وهران',
          'timestamp': FieldValue.serverTimestamp(),
        });
        if (!mounted) return;
        context.pop(); // Go back to home screen
      } catch (e) {
        // Handle error
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إضافة طلب تبرع'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _patientNameController,
                decoration: const InputDecoration(labelText: 'اسم المريض'),
                validator: (value) => value!.isEmpty ? 'الرجاء إدخال اسم المريض' : null,
              ),
              DropdownButtonFormField<String>(
                initialValue: _selectedBloodType,
                decoration: const InputDecoration(labelText: 'فصيلة الدم'),
                items: _bloodTypes.map((String type) {
                  return DropdownMenuItem<String>(
                    value: type,
                    child: Text(type),
                  );
                }).toList(),
                onChanged: (newValue) => setState(() => _selectedBloodType = newValue),
                validator: (value) => value == null ? 'الرجاء اختيار فصيلة الدم' : null,
              ),
              DropdownButtonFormField<String>(
                initialValue: _selectedMunicipality,
                decoration: const InputDecoration(labelText: 'البلدية'),
                items: _municipalities.map((String municipality) {
                  return DropdownMenuItem<String>(
                    value: municipality,
                    child: Text(municipality),
                  );
                }).toList(),
                onChanged: (newValue) => setState(() => _selectedMunicipality = newValue),
                validator: (value) => value == null ? 'الرجاء اختيار البلدية' : null,
              ),
              TextFormField(
                controller: _hospitalNameController,
                decoration: const InputDecoration(labelText: 'اسم المستشفى'),
                validator: (value) => value!.isEmpty ? 'الرجاء إدخال اسم المستشفى' : null,
              ),
              TextFormField(
                controller: _contactNumberController,
                decoration: const InputDecoration(labelText: 'رقم هاتف للتواصل'),
                keyboardType: TextInputType.phone,
                validator: (value) => value!.isEmpty ? 'الرجاء إدخال رقم الهاتف' : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submitRequest,
                child: const Text('إرسال الطلب'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
