# Dashboard interface review

Both archived dashboards served their HTML in Flask test-client checks. A fake serial device recorded the expected on/off bytes from the early dashboard and the expected on/off, brightness and timer strings from v2. Empty commands did not reach the fake serial device. No listening server or physical serial device was used.

| Archived artifact | Compatibility finding |
| --- | --- |
| Early dashboard | Forwards lowercase on/off commands. |
| v2 dashboard | Forwards colon-separated brightness and timer commands directly. It does not add a terminator. |
| STM32 final timer example | Recognizes lowercase on/off and a timer prefix, collects digits and uses a non-digit to apply the timer. It has no brightness command. The v2 timer string has a separator before the digits and lacks an ending delimiter. |
| STM32 dimming and timer example | Recognizes both numeric command prefixes and accumulates digits. Exact end-of-command handling and the intended v2 pairing need a hardware bench check before a combined release. |
| MKR1000 bridge sketch | Writes an uppercase command character. The inspected STM32 UART handlers use lowercase commands. A working bridge pairing has not been verified. |

The public SmartGlow repository still contains its original assembly snapshot only. Before proposing a public expansion, confirm which firmware was demonstrated, agree the serial protocol with the team, check package licenses and ownership, and validate the command path on hardware. The archived Flask programs bind to all interfaces without application authentication and should stay in an isolated lab environment.
