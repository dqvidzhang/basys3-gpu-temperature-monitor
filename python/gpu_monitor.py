import subprocess
import time
import serial

ser = serial.Serial("COM4", 115200, timeout=1)

while True:
    result = subprocess.run(
        [
            "nvidia-smi",
            "--query-gpu=temperature.gpu",
            "--format=csv,noheader,nounits"
        ],
        capture_output=True,
        text=True
    )

    temperature = result.stdout.strip()

    print(f"GPU Temperature: {temperature} C")

    ser.write((temperature + "\n").encode())

    time.sleep(1)