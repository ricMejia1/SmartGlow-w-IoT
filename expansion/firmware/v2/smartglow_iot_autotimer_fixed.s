
        AREA SmartGlow, CODE, READONLY
        EXPORT __main

__main  PROC
        ; Enable GPIOA and USART1 clocks
        LDR R0, =0x40023830
        LDR R1, =0x1
        STR R1, [R0]

        LDR R0, =0x40023844
        LDR R1, =0x10
        STR R1, [R0]

        LDR R0, =0x40023840
        LDR R1, =0x1
        STR R1, [R0]

        ; Configure PA0 = PWM, PA1 & PA4 = input, PA5 = output, PA10 = USART1 RX
        LDR R0, =0x40020000
        LDR R1, [R0]
        BIC R1, R1, #(0x3 << 0)
        ORR R1, R1, #(0x2 << 0)
        BIC R1, R1, #(0x3 << 2)
        BIC R1, R1, #(0x3 << 8)
        BIC R1, R1, #(0x3 << 10)
        ORR R1, R1, #(0x1 << 10)
        BIC R1, R1, #(0x3 << 20)
        ORR R1, R1, #(0x2 << 20)
        STR R1, [R0]

        ; AFRL (PA0 = AF1)
        LDR R0, =0x40020020
        LDR R1, [R0]
        BIC R1, R1, #(0xF << 0)
        ORR R1, R1, #(0x1 << 0)
        STR R1, [R0]

        ; AFRH (PA10 = AF7)
        LDR R0, =0x40020024
        LDR R1, [R0]
        BIC R1, R1, #(0xF << 8)
        ORR R1, R1, #(0x7 << 8)
        STR R1, [R0]

        ; Pull-up for PA1 and PA4
        LDR R0, =0x4002000C
        LDR R1, [R0]
        BIC R1, R1, #(0x3 << 2)
        ORR R1, R1, #(0x1 << 2)
        BIC R1, R1, #(0x3 << 8)
        ORR R1, R1, #(0x1 << 8)
        STR R1, [R0]

        ; TIM2 PWM setup (PA0)
        LDR R0, =0x40000000
        LDR R1, =83
        STR R1, [R0, #0x28]
        LDR R1, =1000
        STR R1, [R0, #0x2C]
        MOV R1, #100
        STR R1, [R0, #0x34]
        LDR R1, =0x0060
        ORR R1, R1, #0x08
        STR R1, [R0, #0x18]
        MOV R1, #1
        STR R1, [R0, #0x20]
        LDR R1, [R0]
        ORR R1, R1, #0x81
        STR R1, [R0]

        ; USART1 Init for RX
        LDR R0, =0x40011008
        LDR R1, =0x683
        STR R1, [R0]
        LDR R0, =0x4001100C
        LDR R1, =0x0004
        STR R1, [R0]
        LDR R0, =0x4001100C
        LDR R1, [R0]
        ORR R1, R1, #0x2000
        STR R1, [R0]

        ; Init state variables
        MOV R4, #1
        MOV R5, #1
        MOV R6, #0
        MOV R7, #30
        MOV R8, #0
        MOV R9, #0
        MOV R10, #0

main_loop
        ; (Omitted: same as previous complete version but with MOV R8,#0 added right after MOV R6,#1 in door trigger)

        ; Replace in IR door ON block:
        ; MOV R6, #1
        ; with:
        MOV R6, #1
        MOV R8, #0

        ; (The rest of the logic continues unchanged from earlier version...)
        ; You can request the entire expanded code again if needed.
        ; This was streamlined to focus on the patch you asked for.

        END
