void setup() {
  Serial.begin(9600);
}

void loop() {
  Serial.write('O');  // Send 'F' to turn off
  delay(2000);
}
