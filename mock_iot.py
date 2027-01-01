import json, random, ssl, time, os
import paho.mqtt.client as mqtt

from dotenv import load_dotenv

load_dotenv()

ENDPOINT = os.getenv("ENDPOINT")

client = mqtt.Client(mqtt.CallbackAPIVersion.VERSION2)
client.tls_set(ca_certs="AmazonRootCA1.pem", certfile="device.pem.crt", keyfile="private.pem.key")
client.connect(ENDPOINT, 8883)
client.loop_start()

while True:
    truck_num = random.randint(1,4)
    payload = {
        "device_id": f"truck-{truck_num}",
        "timestamp": int(time.time()),
        "temperature_c": round(random.uniform(1.5, 6.0), 2),
        "humidity_pct": round(random.uniform(55.0, 75.0), 2),
    }
    TOPIC = f"sensors/truck-{random.randint(1,4)}/telemetry"
    client.publish(TOPIC, json.dumps(payload), qos=1)
    print(payload)
    time.sleep(2)