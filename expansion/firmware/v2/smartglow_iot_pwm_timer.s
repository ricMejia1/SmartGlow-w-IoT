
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

        ; Set PA0 = AF (TIM2_CH1), PA5 = AF (TIM2_CH2), PA1/PA4 = input, PA10 = AF (USART1_RX)
        LDR R0, =0x40020000
        LDR R1, [R0]
        BIC R1, R1, #(0x3 << 0) | (0x3 << 10) | (0x3 << 2) | (0x3 << 8) | (0x3 << 20)
        ORR R1, R1, #(0x2 << 0) | (0x2 << 10) | (0x2 << 20)
        STR R1, [R0]

        ; Set AFs: PA0 = AF1, PA5 = AF1, PA10 = AF7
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

        ; Pull-up PA1, PA4
        LDR R0, =0x4002000C
        LDR R1, [R0]
        BIC R1, R1, #(0x3 << 2) | (0x3 << 8)
        ORR R1, R1, #(0x1 << 2) | (0x1 << 8)
        STR R1, [R0]

        ; TIM2 PWM Setup
        LDR R0, =0x40000000
        LDR R1, =83
        STR R1, [R0, #0x28]
        LDR R1, =1000
        STR R1, [R0, #0x2C]
        MOV R1, #100
        STR R1, [R0, #0x34] ; CCR1 - servo
        MOV R1, #1000
        STR R1, [R0, #0x38] ; CCR2 - LED full brightness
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
        MOV R4, #1     ; prev_door
        MOV R5, #1     ; prev_motion
        MOV R6, #0     ; light_state
        MOV R7, #30    ; default timeout in seconds
        MOV R8, #0     ; motionless counter
        MOV R9, #0     ; parsing flag
        MOV R10, #0    ; temp value

main_loop
        ; UART handling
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
        ; parse numeric byte
        SUB R2, R2, #'0'
        CMP R2, #10
        BCS check_ir
        MUL R10, R10, #10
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
        ; set brightness
        LDR R0, =0x40000000
        MOV R1, #10
        MUL R10, R10, R1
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

        ; Door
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
