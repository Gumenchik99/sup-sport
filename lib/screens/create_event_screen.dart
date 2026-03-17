import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../providers/app_state.dart';

class CreateEventScreen extends StatefulWidget {
  const CreateEventScreen({super.key});

  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final _formKey = GlobalKey<FormState>();
  String _title = '';
  String _description = '';
  SportType _selectedSport = SportType.football;
  SkillLevel _selectedLevel = SkillLevel.intermediate;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 18, minute: 0);
  int _maxParticipants = 10;
  String? _selectedCourtId;

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Створити гру', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0D1B2A))),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0D1B2A)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('Основна інформація'),
              _buildGlassCard(
                child: Column(
                  children: [
                    TextFormField(
                      decoration: const InputDecoration(labelText: 'Назва події', border: InputBorder.none),
                      validator: (val) => val == null || val.isEmpty ? 'Введіть назву' : null,
                      onSaved: (val) => _title = val!,
                    ),
                    const Divider(height: 1),
                    TextFormField(
                      decoration: const InputDecoration(labelText: 'Опис', border: InputBorder.none),
                      maxLines: 2,
                      onSaved: (val) => _description = val ?? '',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),
              
              _buildSectionTitle('Деталі гри'),
              _buildGlassCard(
                child: Column(
                  children: [
                    DropdownButtonFormField<SportType>(
                      value: _selectedSport,
                      decoration: const InputDecoration(labelText: 'Вид спорту', border: InputBorder.none),
                      items: SportType.values.map((s) => DropdownMenuItem(value: s, child: Text(s.name.toUpperCase()))).toList(),
                      onChanged: (val) => setState(() => _selectedSport = val!),
                    ),
                    const Divider(height: 1),
                    DropdownButtonFormField<SkillLevel>(
                      value: _selectedLevel,
                      decoration: const InputDecoration(labelText: 'Рівень підготовки', border: InputBorder.none),
                      items: SkillLevel.values.map((l) => DropdownMenuItem(value: l, child: Text(l.name.toUpperCase()))).toList(),
                      onChanged: (val) => setState(() => _selectedLevel = val!),
                    ),
                    const Divider(height: 1),
                    TextFormField(
                      decoration: const InputDecoration(labelText: 'Макс. гравців', border: InputBorder.none),
                      keyboardType: TextInputType.number,
                      initialValue: '10',
                      onSaved: (val) => _maxParticipants = int.parse(val ?? '10'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),
              
              _buildSectionTitle('Локація та Час'),
              _buildGlassCard(
                child: Column(
                  children: [
                    DropdownButtonFormField<String>(
                      value: _selectedCourtId,
                      decoration: const InputDecoration(labelText: 'Оберіть майданчик', border: InputBorder.none),
                      items: appState.courts.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
                      onChanged: (val) => setState(() => _selectedCourtId = val),
                      validator: (val) => val == null ? 'Обов\'язково' : null,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Дата'),
                      trailing: Text(DateFormat('dd MMM yyyy').format(_selectedDate), style: const TextStyle(fontWeight: FontWeight.bold)),
                      onTap: () async {
                        final picked = await showDatePicker(context: context, initialDate: _selectedDate, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 30)));
                        if (picked != null) setState(() => _selectedDate = picked);
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Час'),
                      trailing: Text(_selectedTime.format(context), style: const TextStyle(fontWeight: FontWeight.bold)),
                      onTap: () async {
                        final picked = await showTimePicker(context: context, initialTime: _selectedTime);
                        if (picked != null) setState(() => _selectedTime = picked);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      _formKey.currentState!.save();
                      final combinedDateTime = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day, _selectedTime.hour, _selectedTime.minute);
                      
                      final newEvent = SportEvent(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        courtId: _selectedCourtId!,
                        title: _title,
                        description: _description,
                        dateTime: combinedDateTime,
                        sport: _selectedSport,
                        skillLevel: _selectedLevel,
                        organizerId: 'me',
                        participants: ['me'],
                        maxParticipants: _maxParticipants,
                      );
                      
                      appState.addEvent(newEvent);
                      Navigator.pop(context);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0D1B2A),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    elevation: 10,
                    shadowColor: Colors.black.withOpacity(0.3),
                  ),
                  child: const Text('СТВОРИТИ ГРУ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 1)),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0, left: 5.0),
      child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1B263B))),
    );
  }

  Widget _buildGlassCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 5))],
      ),
      child: child,
    );
  }
}
