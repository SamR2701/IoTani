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

    // Set listener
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
      appBar: AppBar(title: Text("Home")),
      body: Center(
        child: Text("Ini halaman home"),
      ),
    );
  }
}




    // Conn
