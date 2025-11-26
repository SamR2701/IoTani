import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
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

  // === DATA GRAFIK ===
  List<FlSpot> suhuData = [];
  List<FlSpot> udaraData = [];
  List<FlSpot> tanahData = [];
  int indexCounter = 0;

  // === FASE TANAMAN ===
  String selectedFase = "vegetatif";

  @override
  void initState() {
    super.initState();

    // Listener MQTT
    mqtt.onSuhu = (val) {
      setState(() {
        suhu = val;
        if (suhuData.length >= 30) suhuData.removeAt(0);
        suhuData.add(FlSpot(indexCounter.toDouble(), val));
        indexCounter++;
      });
    };

    mqtt.onKelembapanUdara = (val) {
      setState(() {
        kelembapanUdara = val;
        if (udaraData.length >= 30) udaraData.removeAt(0);
        udaraData.add(FlSpot(indexCounter.toDouble(), val));
      });
    };

    mqtt.onKelembapanTanah = (val) {
      setState(() {
        kelembapanTanah = val;
        if (tanahData.length >= 30) tanahData.removeAt(0);
        tanahData.add(FlSpot(indexCounter.toDouble(), val));
      });
    };

    mqtt.connect();
  }

  @override
  void dispose() {
    super.dispose();
  }

  // Logout aman
  void _logout() async {
    await authService.signOut();
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  // ================= GRAFIK WIDGET ==================
  Widget lineChart(String title, List<FlSpot> data) {
    return Container(
      margin: EdgeInsets.only(bottom: 25),
      padding: EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 10),
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                minX: data.isNotEmpty ? data.first.x : 0,
                maxX: data.isNotEmpty ? data.last.x : 10,
                lineBarsData: [
                  LineChartBarData(
                    spots: data,
                    isCurved: false,
                    barWidth: 3,
                    dotData: FlDotData(show: false),
                  ),
                ],
                gridData: FlGridData(show: true),
                borderData: FlBorderData(show: true),
              ),
            ),
          ),
        ],
      ),
    );
  }
  // ===================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Monitoring SmartFarm"),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            children: [
              // ================= DATA SENSOR =================
              sensorBox(
                "Suhu Ruangan (°C)",
                suhu.toStringAsFixed(1),
                Icons.thermostat,
              ),
              sensorBox(
                "Kelembapan Udara (%)",
                kelembapanUdara.toStringAsFixed(1),
                Icons.water_drop,
              ),
              sensorBox(
                "Kelembapan Tanah (%)",
                kelembapanTanah.toStringAsFixed(1),
                Icons.grass,
              ),

              SizedBox(height: 25),

              // ================== GRAFIK ===================
              lineChart("Grafik Suhu (°C)", suhuData),
              lineChart("Grafik Kelembapan Udara (%)", udaraData),
              lineChart("Grafik Kelembapan Tanah (%)", tanahData),

              SizedBox(height: 20),

              // ================== FASE TANAMAN ==============
              Container(
                padding: EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 6,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Fase Tanaman",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    DropdownButton<String>(
                      value: selectedFase,
                      items: ["vegetatif", "generatif"].map((fase) {
                        return DropdownMenuItem(
                            value: fase, child: Text(fase));
                      }).toList(),
                      onChanged: (value) {
                        setState(() => selectedFase = value!);
                        mqtt.publishControl("smartfarm/fase", value!);
                      },
                    ),
                  ],
                ),
              ),

              SizedBox(height: 30),

              // ================= KONTROL =================
              Text(
                "Kontrol SmartFarm",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 15),
              controlButtons(
                label: "Pompa Air",
                topic: "smartfarm/kontrol/pompa",
              ),
              controlButtons(label: "Kipas", topic: "smartfarm/kontrol/kipas"),
              controlButtons(
                label: "Humidifier",
                topic: "smartfarm/kontrol/humidifier",
              ),

              SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () =>
                        mqtt.publishControl("smartfarm/kontrol/mode", "otomatis"),
                    child: Text("AUTO"),
                  ),
                  ElevatedButton(
                    onPressed: () =>
                        mqtt.publishControl("smartfarm/kontrol/mode", "manual"),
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

  // ================== WIDGET SENSOR ===================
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
              Text(label,
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w600)),
              Text(
                value,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ================== WIDGET KONTROL ===================
  Widget controlButtons({required String label, required String topic}) {
    return Container(
      margin: EdgeInsets.only(bottom: 15),
      padding: EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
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
