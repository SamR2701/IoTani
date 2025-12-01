import 'package:flutter/material.dart';
import '../services/mqtt_service.dart';

class DashboardScreen extends StatefulWidget {
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final MqttService mqttService = MqttService();

  double suhu = 0;
  double kelembapanUdara = 0;
  double kelembapanTanah = 0;

  @override
  void initState() {
    super.initState();

    mqttService.onSuhu = (value) {
      setState(() => suhu = value);
    };
    mqttService.onKelembapanUdara = (value) {
      setState(() => kelembapanUdara = value);
    };
    mqttService.onKelembapanTanah = (value) {
      setState(() => kelembapanTanah = value);
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFE8F5E9), // hijau daun soft
      appBar: AppBar(
        title: Text("Home"),
        centerTitle: true,
        backgroundColor: Color(0xFF2F7E3F), // hijau daun
      ),
      body: Center(
        child: Text(
          "Ini halaman home",
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: Color(0xFF2F7E3F), // hijau daun
          ),
        ),
      ),
    );
  }
}
