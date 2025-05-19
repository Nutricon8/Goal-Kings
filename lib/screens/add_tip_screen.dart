import 'package:flutter/material.dart';
import 'package:goalgenius/models/tip.dart';
import 'package:goalgenius/screens/tip_detail.dart';
import 'package:goalgenius/utils/tip_service.dart';
import 'package:goalgenius/widgets/custom_filled_button.dart';
import 'package:intl/intl.dart';

class AddTipScreen extends StatefulWidget {
  const AddTipScreen({super.key});

  @override
  State<AddTipScreen> createState() => _AddTipScreenState();
}

class _AddTipScreenState extends State<AddTipScreen> {
  final _formKey = GlobalKey<FormState>();
  final TipService _tipService = TipService();

  final TextEditingController homeController = TextEditingController();
  final TextEditingController awayController = TextEditingController();
  final TextEditingController oddController = TextEditingController();
  final TextEditingController pickController = TextEditingController();
  final TextEditingController resultsController = TextEditingController();

  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  bool isPremium = false;
  String? selectedType;
  String? selectedStatus;
  String? selectedWon;

  final List<String> statusOptions = ['Finished', 'Pending', 'Live'];
  final List<String> wonOptions = ['Pending', 'Won', 'Lost'];
  final List<Map<String, String>> gameTypes = [
    {'label': 'WDW (1X2)', 'value': '1X2'},
    {'label': 'Goals (CS)', 'value': 'CS'},
    {'label': 'BTTS (GG/NG)', 'value': 'GG'},
    {'label': 'TOTAL (OV/UN)', 'value': 'OV_UN'},
    {'label': 'DC 1X2', 'value': 'DC'},
  ];

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2023),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: selectedTime ?? TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        selectedTime = picked;
      });
    }
  }

  String _formatDate(DateTime date) {
    return DateFormat('M/d/yyyy').format(date);
  }

  String _formatTime(TimeOfDay time) {
    return time.format(context); // Shows in "22:00" format in 24hr locales
  }

  void _submitTip() async {
    if (_formKey.currentState!.validate() &&
        selectedDate != null &&
        selectedTime != null &&
        selectedType != null &&
        selectedWon != null) {
      final String home = homeController.text.trim();
      final String away = awayController.text.trim();
      final String date = _formatDate(selectedDate!);
      final String time = selectedTime!.format(context);
      final String id = 'tips${home}${away}${date.replaceAll('/', '')}';

      Tip tip = Tip(
        id: id,
        home: home,
        away: away,
        date: date,
        time: time,
        odd: oddController.text.trim(),
        pick: pickController.text.trim(),
        type: selectedType!,
        results: resultsController.text.trim(),
        status: selectedStatus!.toLowerCase(),
        won: selectedWon!.toLowerCase(),
        premium: isPremium,
      );

      //await _tipService.addTip(tip);

      final newTip = await _tipService.addTip(tip);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Tip added successfully"),
          backgroundColor: Colors.green,
        ),
      );

      if (newTip != null && context.mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => TipDetail(tip: newTip)),
        );
      }
      //Navigator.pop(context); // Or redirect somewhere
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Please complete all fields"),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Add Tip'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              SizedBox(height: 12),
              _buildTextField(homeController, 'Home Team'),
              _buildTextField(awayController, 'Away Team'),
              _buildTextField(oddController, 'Odd'),
              _buildTextField(pickController, 'Pick'),
              _buildDropdown('Status', statusOptions, selectedStatus, (val) {
                setState(() => selectedStatus = val);
              }),
              _buildDropdown('Game Type', gameTypes, selectedType, (val) {
                setState(() {
                  selectedType = val;
                });
              }),
              _buildTextField(resultsController, 'Results', required: false),
              _buildDropdown(
                'Won (Won/Pending/Lost)',
                wonOptions,
                selectedWon,
                (val) {
                  setState(() => selectedWon = val);
                },
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.only(bottom: 12, left: 8, right: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        selectedDate != null
                            ? 'Date: ${_formatDate(selectedDate!)}'
                            : 'Select Date',
                      ),
                    ),
                    TextButton(
                      onPressed: () => _selectDate(context),
                      child: const Text('Pick Date'),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 12, left: 8, right: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        selectedTime != null
                            ? 'Time: ${_formatTime(selectedTime!)}'
                            : 'Select Time',
                      ),
                    ),
                    TextButton(
                      onPressed: () => _selectTime(context),
                      child: const Text('Pick Time'),
                    ),
                  ],
                ),
              ),
              SwitchListTile(
                value: isPremium,
                onChanged: (val) {
                  setState(() => isPremium = val);
                },
                title: const Text('Premium Tip'),
              ),
              const SizedBox(height: 12),
              CustomFilledButton(text: "Submit Tip", onPressed: _submitTip),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label, {
    bool required = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(labelText: label),
        validator: (value) {
          if (required && (value == null || value.trim().isEmpty)) {
            return 'Required';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildDropdown(
    String label,
    List<dynamic>
    options, // Accept both List<String> or List<Map<String, String>>
    String? selectedValue,
    Function(String?) onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 4,
          ),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            isExpanded: true,
            value: selectedValue,
            hint: Text('Select $label'),
            items:
                options.map<DropdownMenuItem<String>>((option) {
                  if (option is Map<String, String>) {
                    return DropdownMenuItem<String>(
                      value: option['value'],
                      child: Text(option['label'] ?? option['value']!),
                    );
                  } else if (option is String) {
                    return DropdownMenuItem<String>(
                      value: option,
                      child: Text(option),
                    );
                  } else {
                    throw Exception('Unsupported option type');
                  }
                }).toList(),
            onChanged: onChanged,
          ),
        ),
      ),
    );
  }
}
