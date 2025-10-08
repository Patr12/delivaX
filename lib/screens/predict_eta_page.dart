import 'package:flutter/material.dart';
import '../services/api_service.dart';

class PredictEtaPage extends StatefulWidget {
  const PredictEtaPage({super.key});

  @override
  State<PredictEtaPage> createState() => _PredictEtaPageState();
}

class _PredictEtaPageState extends State<PredictEtaPage> {
  List predictions = [];
  bool loading = false;

  final TextEditingController _orderIdController = TextEditingController();
  final TextEditingController _fromCityController = TextEditingController();
  final TextEditingController _poiLatController = TextEditingController();
  final TextEditingController _poiLngController = TextEditingController();
  final TextEditingController _receiptLatController = TextEditingController();
  final TextEditingController _receiptLngController = TextEditingController();
  final TextEditingController _typeCodeController = TextEditingController();
  final TextEditingController _aoiIdController = TextEditingController();
  DateTime? _receiptTime;
  DateTime? _signTime;

  void predictETA() async {
    final orderId = _orderIdController.text.trim();
    if (orderId.isEmpty || _receiptTime == null || _signTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please fill all required fields including times"),
        ),
      );
      return;
    }

    setState(() {
      loading = true;
      predictions = [];
    });

    final order = {
      "order_id": orderId,
      "from_city_name": _fromCityController.text.trim(),
      "poi_lat": double.tryParse(_poiLatController.text) ?? 0.0,
      "poi_lng": double.tryParse(_poiLngController.text) ?? 0.0,
      "receipt_lat": double.tryParse(_receiptLatController.text) ?? 0.0,
      "receipt_lng": double.tryParse(_receiptLngController.text) ?? 0.0,
      "typecode": _typeCodeController.text.trim(),
      "aoi_id": int.tryParse(_aoiIdController.text) ?? 0,
      "receipt_time": _receiptTime!.toIso8601String(),
      "sign_time": _signTime!.toIso8601String(),
    };

    try {
      final result = await ApiService.getPredictETA([order]);
      setState(() {
        predictions = result["predictions"] ?? [];
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  Future<void> pickDateTime(bool isReceipt) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time == null) return;

    final dateTime = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );

    setState(() {
      if (isReceipt) {
        _receiptTime = dateTime;
      } else {
        _signTime = dateTime;
      }
    });
  }

  Widget buildTextField(
    String label,
    TextEditingController controller, {
    TextInputType type = TextInputType.text,
    String? hint,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        controller: controller,
        keyboardType: type,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          filled: true,
          fillColor: Colors.grey[100],
        ),
      ),
    );
  }

  Widget buildDateTimePicker(String label, DateTime? dateTime, bool isReceipt) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: InkWell(
        onTap: () => pickDateTime(isReceipt),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            filled: true,
            fillColor: Colors.grey[100],
          ),
          child: Text(
            dateTime != null
                ? "${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}"
                : "Pick Date & Time",
            style: const TextStyle(fontSize: 16),
          ),
        ),
      ),
    );
  }

  Widget buildPredictionCard(Map p) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: const Icon(Icons.timer, color: Colors.blue),
        title: Text(
          "Order: ${p["order_id"]}",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          "ETA: ${p["eta_minutes"]} mins\nDistance: ${p["trip_km"] ?? 'N/A'} km",
        ),
        isThreeLine: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Predict ETA",
          style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: screenHeight - 80),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                buildTextField("Order ID", _orderIdController),
                buildTextField("From City", _fromCityController),
                buildTextField(
                  "POI Latitude",
                  _poiLatController,
                  type: TextInputType.number,
                ),
                buildTextField(
                  "POI Longitude",
                  _poiLngController,
                  type: TextInputType.number,
                ),
                buildTextField(
                  "Receipt Latitude",
                  _receiptLatController,
                  type: TextInputType.number,
                ),
                buildTextField(
                  "Receipt Longitude",
                  _receiptLngController,
                  type: TextInputType.number,
                ),
                buildTextField("Type Code", _typeCodeController),
                buildTextField(
                  "AOI ID",
                  _aoiIdController,
                  type: TextInputType.number,
                ),
                buildDateTimePicker("Receipt Time", _receiptTime, true),
                buildDateTimePicker("Sign Time", _signTime, false),
                const SizedBox(height: 16),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    backgroundColor: Colors.blue,
                  ),
                  onPressed: predictETA,
                  child: const Text(
                    "Predict ETA",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 20),
                if (loading)
                  const Center(child: CircularProgressIndicator())
                else if (predictions.isEmpty)
                  const Center(
                    child: Text(
                      "No predictions yet",
                      style: TextStyle(fontSize: 16),
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: predictions.length,
                    itemBuilder: (context, index) =>
                        buildPredictionCard(predictions[index]),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
