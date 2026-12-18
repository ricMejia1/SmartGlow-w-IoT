# Firmware and dashboard archive

The early and v2 [STM32 snapshots](firmware/) cover UART, timing and dimming experiments. The MKR1000 directory preserves a separate Arduino bridge experiment. Rebuilding the assembly requires the target project and startup configuration.

Both [dashboard versions](dashboard/) require Python, Flask, pySerial and access to /dev/serial0 at 9600 baud during startup. Run python app.py in the chosen version directory and open http://127.0.0.1:5000 on the same machine. The dashboards have no application authentication.

The [manifest](source-manifest.json) records SHA-256 hashes for the original course files and release copies. Both app.py files were edited to bind to loopback. See the [bench review](dashboard/bench-review.md) for protocol details and hardware verification limits.
