import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

class MqttService {
  late MqttServerClient client;

  Function(double suhu)? onSuhu;
  Function(double kelembapanUdara)? onKelembapanUdara;
  Function(double kelembapanTanah)? onKelembapanTanah;

  Future<void> connect() async {
    const host = '7725eeb26d7c4f02a4531ab2571d6c05.s1.eu.hivemq.cloud';

    client = MqttServerClient(host, 'flutter_client_007');
    client.secure = true;
    client.port = 8883;

    client.onBadCertificate = (dynamic _) => true;

    final message = MqttConnectMessage()
        .withClientIdentifier('flutter_client_007')
        .startClean();

    client.connectionMessage = message;

    try {
      await client.connect('tkk24836', 'T@ufik836');

      if (client.connectionStatus?.state == MqttConnectionState.connected) {
        print("🔥 Flutter terhubung ke HiveMQ Cloud!");

        // Subscribe topic ESP
        client.subscribe("smartfarm/suhu", MqttQos.atLeastOnce);
        client.subscribe("smartfarm/kelembapan_udara", MqttQos.atLeastOnce);
        client.subscribe("smartfarm/kelembapan_tanah", MqttQos.atLeastOnce);

        client.updates!.listen((messages) {
          final msg = messages[0];
          final payload = MqttPublishPayload.bytesToStringAsString(
              (msg.payload as MqttPublishMessage).payload.message);

          print("📩 Topic: ${msg.topic}, Payload: $payload");

          switch (msg.topic) {
            case "smartfarm/suhu":
              if (onSuhu != null) onSuhu!(double.tryParse(payload) ?? 0);
              break;

            case "smartfarm/kelembapan_udara":
              if (onKelembapanUdara != null) {
                onKelembapanUdara!(double.tryParse(payload) ?? 0);
              }
              break;

            case "smartfarm/kelembapan_tanah":
              if (onKelembapanTanah != null) {
                onKelembapanTanah!(double.tryParse(payload) ?? 0);
              }
              break;
          }
        });
      } else {
        print("❌ Gagal Connect: ${client.connectionStatus}");
      }
    } catch (e) {
      print("❌ MQTT ERROR: $e");
      client.disconnect();
    }
  }

  void publishControl(String topic, String message) {
    final builder = MqttClientPayloadBuilder();
    builder.addString(message);

    client.publishMessage(topic, MqttQos.atLeastOnce, builder.payload!);

    print("🚀 Publish ke $topic : $message");
  }

}
