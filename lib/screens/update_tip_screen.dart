import 'package:flutter/material.dart';
import 'package:goalgenius/models/tip.dart';
import 'package:goalgenius/screens/tip_detail.dart';
import 'package:goalgenius/utils/tip_service.dart';
import 'package:goalgenius/widgets/custom_filled_button.dart';
import 'package:intl/intl.dart';

class UpdateTipScreen extends StatefulWidget {
  final Tip tip;
  const UpdateTipScreen({super.key, required this.tip});

  @override
  State<UpdateTipScreen> createState() => _UpdateTipScreenState();
}

class _UpdateTipScreenState extends State<UpdateTipScreen> {
  final _formKey = GlobalKey<FormState>();
  final TipService _tipService = TipService();

  late TextEditingController homeController;
  late TextEditingController awayController;
  late TextEditingController oddController;
  late TextEditingController pickController;
  late TextEditingController resultsController;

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

  @override
  void initState() {
    super.initState();
    final tip = widget.tip;

    homeController = TextEditingController(text: tip.home);
    awayController = TextEditingController(text: tip.away);
    oddController = TextEditingController(text: tip.odd);
    pickController = TextEditingController(text: tip.pick);
    resultsController = TextEditingController(text: tip.results);

    selectedDate = DateFormat('M/d/yyyy').parse(tip.date);
    final timeParts = tip.time.split(':');
    selectedTime = TimeOfDay(
      hour: int.tryParse(timeParts[0]) ?? 0,
      minute: int.tryParse(timeParts[1]) ?? 0,
    );

    selectedType = tip.type;
    selectedStatus = _capitalize(tip.status);
    selectedWon = _capitalize(tip.won);
    isPremium = tip.premium;
  }

  String _capitalize(String value) =>
      value.isNotEmpty
          ? value[0].toUpperCase() + value.substring(1).toLowerCase()
          : value;

  String _formatDate(DateTime date) {
    return DateFormat('M/d/yyyy').format(date);
  }

  String _formatTime(TimeOfDay time) {
    return time.format(context);
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2023),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => selectedDate = picked);
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: selectedTime ?? TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() => selectedTime = picked);
    }
  }

  void _updateTip() async {
    if (_formKey.currentState!.validate() &&
        selectedDate != null &&
        selectedTime != null &&
        selectedType != null &&
        selectedWon != null) {
      final String home = homeController.text.trim();
      final String away = awayController.text.trim();
      final String date = _formatDate(selectedDate!);
      final String time = selectedTime!.format(context);

      Tip updatedTip = Tip(
        id: widget.tip.id,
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

      final updated = await _tipService.updateTip(updatedTip);

      if (updated != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Tip updated successfully"),
            backgroundColor: Colors.green,
          ),
        );

        if (context.mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => TipDetail(tip: updatedTip)),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Failed to update tip"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please complete all fields"),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Update Tip'), centerTitle: true),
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
                setState(() => selectedType = val);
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
              Row(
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
              Row(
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
              SwitchListTile(
                value: isPremium,
                onChanged: (val) => setState(() => isPremium = val),
                title: const Text('Premium Tip'),
              ),
              const SizedBox(height: 12),
              CustomFilledButton(text: "Update Tip", onPressed: _updateTip),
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
    List<dynamic> options,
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
