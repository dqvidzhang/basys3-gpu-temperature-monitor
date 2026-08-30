import subprocess
import time
import serial
import re

# Basys3 serial connection
ser = serial.Serial("COM4", 115200, timeout=1)

# Server used for ping testing
PING_TARGET = "8.8.8.8"


def get_gpu_temperature():
    result = subprocess.run(
        [
            "nvidia-smi",
            "--query-gpu=temperature.gpu",
            "--format=csv,noheader,nounits"
        ],
        capture_output=True,
        text=True
    )

    try:
        return int(result.stdout.strip())
    except ValueError:
        return -1


def get_ping():
    result = subprocess.run(
        ["ping", "-n", "1", "-w", "1000", PING_TARGET],
        capture_output=True,
        text=True
    )

    # Look for something like:
    # time=24ms
    # or time<1ms
    match = re.search(r"time[=<](\d+)ms", result.stdout)

    if match:
        return int(match.group(1))

    # -1 means ping failed / timeout
    return -1


while True:
    gpu_temp = get_gpu_temperature()
    ping = get_ping()

    if ping == -1:
        print(f"GPU: {gpu_temp} C | Ping: TIMEOUT")
    else:
        print(f"GPU: {gpu_temp} C | Ping: {ping} ms")

    # Packet sent to Basys3
    # Example:
    # G65,P24
    packet = f"G{gpu_temp},P{ping}\n"

    ser.write(packet.encode())

    time.sleep(1)