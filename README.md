# SmartGlow IoT light system

This repository preserves the ARM assembly firmware from the SmartGlow team project. [Project.s](Project.s) contains initialization and control logic for the embedded light prototype, including GPIO, timing, and USART. The source uses ARM assembler directives. The original target project and startup configuration are required to rebuild and flash it.

The published tree contains the firmware snapshot. The separate dashboard, camera-side work, and course diagrams are held for review. See the [engineering portfolio project library](https://ricardomejia.dev/#projects) for project context.

[Local expansion review](expansion/README.md) covers the recovered dashboard and firmware variants.
