# SmartGlow expansion review

This local branch preserves firmware and web-interface snapshots from the Texas A&M ESET 349 SmartGlow team project. The public firmware snapshot and its review branch are separate from these unpublished additions.

- The early and v2 dashboard directories each contain the archived Flask application and companion HTML.
- The early and v2 firmware directories preserve alternative STM32 assembly snapshots for UART, timing and dimming.
- The mkr1000 firmware directory contains the Arduino sketch and companion assembly from the separate bridge experiment.

The Python snapshots use Flask and pySerial and try to open hardware serial during startup. The v2 snapshot is configured to listen on all interfaces and has no application authentication. Treat the archive as local lab source. Do not expose the dashboard to a network. The archived variants are not claimed to work as a single tested stack.

Static checks verified Python syntax, companion HTML files, and source hashes. No Flask server was started against a serial device and no firmware was flashed. Confirm matching variants, team credit, licensing, and hardware assumptions before any broader distribution. Classroom diagrams, photos, IDE and vendor files, and generated binaries remain outside this branch.
