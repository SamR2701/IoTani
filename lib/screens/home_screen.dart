import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/mqtt_service.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthService authService = AuthService();
  final MqttService mqtt = MqttService();

  double suhu = 0;
  double kelembapanUdara = 0;
  double kelembapanTanah = 0;

  @override
  void initState() {
    super.initState();

    // Listener MQTT
    mqtt.onSuhu = (val) => setState(() => suhu = val);
    mqtt.onKelembapanUdara = (val) => setState(() => kelembapanUdara = val);
    mqtt.onKelembapanTanah = (val) => setState(() => kelembapanTanah = val);

    // Connect ke broker MQTT
    mqtt.connect();
  }

  @override
  void dispose() {
    super.dispose();
  }

  // Logout method aman
  void _logout() async {
    await authService.signOut();
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Monitoring SmartFarm"),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: _logout, // panggil method logout
          )
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            children: [
              sensorBox("Suhu Ruangan (°C)", suhu.toStringAsFixed(1), Icons.thermostat),
              sensorBox("Kelembapan Udara (%)", kelembapanUdara.toStringAsFixed(1), Icons.water),
              sensorBox("Kelembapan Tanah (%)", kelembapanTanah.toStringAsFixed(1), Icons.grass),
              SizedBox(height: 30),
              Text(
                "Kontrol SmartFarm",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 15),
              controlButtons(label: "Pompa Air", topic: "smartfarm/kontrol/pompa"),
              controlButtons(label: "Kipas", topic: "smartfarm/kontrol/kipas"),
              controlButtons(label: "Humidifier", topic: "smartfarm/kontrol/humidifier"),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      mqtt.publishControl("smartfarm/kontrol/mode", "otomatis");
                    },
                    child: Text("AUTO"),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      mqtt.publishControl("smartfarm/kontrol/mode", "manual");
                    },
                    child: Text("MANUAL"),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget sensorBox(String label, String value, IconData icon) {
    return Container(
      margin: EdgeInsets.only(bottom: 20),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, size: 40, color: Colors.blue),
          SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              Text(value,
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black87))
            ],
          )
        ],
      ),
    );
  }

  Widget controlButtons({required String label, required String topic}) {
    return Container(
      margin: EdgeInsets.only(bottom: 15),
      padding: EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          Row(
            children: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                onPressed: () => mqtt.publishControl(topic, "ON"),
                child: Text("ON"),
              ),
              SizedBox(width: 10),
              ElevatedButton(
                onPressed: () => mqtt.publishControl(topic, "OFF"),
                child: Text("OFF"),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
