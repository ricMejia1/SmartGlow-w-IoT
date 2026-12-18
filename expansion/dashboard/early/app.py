from flask import Flask, request, send_file
import serial

app = Flask(__name__)
ser = serial.Serial('/dev/serial0', 9600, timeout=1)

@app.route('/')
def home():
    return send_file('iot_control.html')

@app.route('/send')
def send():
    cmd = request.args.get('cmd')
    if cmd in ['o', 'f']:
        ser.write(cmd.encode())
        return f"Sent '{cmd}' to STM32"
    return "Invalid command"

if __name__ == '__main__':
    app.run(host='127.0.0.1', port=5000)
