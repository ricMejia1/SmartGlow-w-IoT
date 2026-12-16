
        AREA SmartGlow, CODE, READONLY
        EXPORT __main

__main  PROC
        ; Enable GPIOA, USART1, TIM2
        LDR R0, =0x40023830
        LDR R1, =0x1
        STR R1, [R0]
        LDR R0, =0x40023844
        LDR R1, =0x10
        STR R1, [R0]
        LDR R0, =0x40023840
        LDR R1, =0x1
        STR R1, [R0]

        ; Configure GPIO MODER
        LDR R0, =0x40020000
        LDR R1, [R0]
        MOV R2, #(0x3 << 0)
        ORR R2, R2, #(0x3 << 2)
        ORR R2, R2, #(0x3 << 8)
        ORR R2, R2, #(0x3 << 10)
        ORR R2, R2, #(0x3 << 20)
        BIC R1, R1, R2
        MOV R2, #(0x2 << 0)
        ORR R2, R2, #(0x2 << 10)
        ORR R2, R2, #(0x2 << 20)
        ORR R1, R1, R2
        STR R1, [R0]

        ; Set AF for PA0 (AF1), PA5 (AF1), PA10 (AF7)
        LDR R0, =0x40020020
        LDR R1, [R0]
        BIC R1, R1, #(0xF << 0)
        ORR R1, R1, #(0x1 << 0)
        STR R1, [R0]

        LDR R0, =0x40020024
        LDR R1, [R0]
        BIC R1, R1, #(0xF << 8)
        ORR R1, R1, #(0x7 << 8)
        STR R1, [R0]

        ; Pull-up PA1 and PA4
        LDR R0, =0x4002000C
        LDR R1, [R0]
        BIC R1, R1, #(0x3 << 2)
        ORR R1, R1, #(0x1 << 2)
        BIC R1, R1, #(0x3 << 8)
        ORR R1, R1, #(0x1 << 8)
        STR R1, [R0]

        ; TIM2 PWM on PA0 and PA5
        LDR R0, =0x40000000
        LDR R1, =83
        STR R1, [R0, #0x28]
        LDR R1, =1000
        STR R1, [R0, #0x2C]
        MOV R1, #100
        STR R1, [R0, #0x34]
        MOV R1, #1000
        STR R1, [R0, #0x38]
        LDR R1, =0x6060
        STR R1, [R0, #0x18]
        MOV R1, #0x11
        STR R1, [R0, #0x20]
        LDR R1, [R0]
        ORR R1, R1, #0x81
        STR R1, [R0]

        ; USART1 Init
        LDR R0, =0x40011008
        LDR R1, =0x683
        STR R1, [R0]
        LDR R0, =0x4001100C
        LDR R1, =0x4
        STR R1, [R0]
        LDR R1, [R0]
        ORR R1, R1, #0x2000
        STR R1, [R0]

        ; Init vars
        MOV R4, #1
        MOV R5, #1
        MOV R6, #0
        MOV R7, #30
        MOV R8, #0
        MOV R9, #0
        MOV R10, #0

main_loop
        LDR R0, =0x40011000
        LDR R1, [R0]
        TST R1, #0x20
        BEQ check_ir
        LDR R0, =0x40011004
        LDRB R2, [R0]
        CMP R2, #'o'
        BEQ light_on
        CMP R2, #'f'
        BEQ light_off
        CMP R2, #'b'
        BEQ begin_brightness
        CMP R2, #'t'
        BEQ begin_timer
        CMP R9, #1
        BNE check_ir
        SUB R2, R2, #'0'
        CMP R2, #10
        BCS check_ir
        MOV R3, #10
        MUL R10, R10, R3
        ADD R10, R10, R2
        B check_ir

begin_brightness
        MOV R9, #1
        MOV R10, #0
        B check_ir

begin_timer
        MOV R9, #2
        MOV R10, #0
        B check_ir

light_on
        MOV R6, #1
        LDR R0, =0x40000000
        LDR R1, =150
        STR R1, [R0, #0x34]
        B check_ir

light_off
        MOV R6, #0
        LDR R0, =0x40000000
        LDR R1, =100
        STR R1, [R0, #0x34]
        B check_ir

check_ir
        CMP R9, #1
        BNE check_timer
        LDR R0, =0x40000000
        MOV R3, #10
        MUL R10, R10, R3
        STR R10, [R0, #0x38]
        MOV R9, #0
        B check_timer

check_timer
        CMP R9, #2
        BNE read_gpio
        MOV R7, R10
        MOV R9, #0
        B read_gpio

read_gpio
        LDR R1, =0x40020010
        LDR R2, [R1]
        TST R2, #0x02
        BEQ door_blocked
        CMP R4, #0
        BNE check_motion
        CMP R6, #0
        BNE skip_door
        MOV R6, #1
        LDR R0, =0x40000000
        LDR R1, =150
        STR R1, [R0, #0x34]
        BL delay

skip_door
        MOV R4, #1
        B check_motion

door_blocked
        MOV R4, #0
        B check_motion

check_motion
        TST R2, #0x10
        BNE motion_detected
        ADD R8, R8, #1
        CMP R8, R7
        BLT end_loop
        MOV R6, #0
        LDR R0, =0x40000000
        LDR R1, =100
        STR R1, [R0, #0x34]
        MOV R8, #0
        B end_loop

motion_detected
        MOV R5, #0
        MOV R8, #0

end_loop
        B main_loop

        ENDP

delay   PROC
        MOV R7, #0x10000
wait_lp SUBS R7, R7, #1
        BNE wait_lp
        BX LR
        ENDP

        END
