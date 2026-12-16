        AREA SmartGlow, CODE, READONLY
        EXPORT __main

__main  PROC
        ; Enable GPIOA and USART2 clocks
        LDR R0, =0x40023830      ; RCC_AHB1ENR
        LDR R1, =0x00000001
        STR R1, [R0]

        LDR R0, =0x40023840      ; RCC_APB1ENR
        LDR R1, =0x20001         ; USART2 + TIM2
        STR R1, [R0]

        ; Configure PA0 as AF (PWM), PA1 & PA4 as Input (IR), PA5 as Output (LED), PA2/PA3 as USART2
        LDR R0, =0x40020000      ; GPIOA_MODER
        LDR R1, [R0]
        BIC R1, R1, #(0x3 << 0)      ; PA0 = AF
        ORR R1, R1, #(0x2 << 0)
        BIC R1, R1, #(0x3 << 2)      ; PA1 = Input
        BIC R1, R1, #(0x3 << 8)      ; PA4 = Input
        BIC R1, R1, #(0x3 << 10)     ; PA5 = Output
        ORR R1, R1, #(0x1 << 10)
        BIC R1, R1, #(0x3 << 4)      ; PA2 = AF
        ORR R1, R1, #(0x2 << 4)
        BIC R1, R1, #(0x3 << 6)      ; PA3 = AF
        ORR R1, R1, #(0x2 << 6)
        STR R1, [R0]

        ; AFRL settings
        LDR R0, =0x40020020
        LDR R1, [R0]
        BIC R1, R1, #(0xF << 0)      ; PA0 = AF1
        ORR R1, R1, #(0x1 << 0)
        BIC R1, R1, #(0xF << 8)      ; PA2 = AF7
        ORR R1, R1, #(0x7 << 8)
        BIC R1, R1, #(0xF << 12)     ; PA3 = AF7
        ORR R1, R1, #(0x7 << 12)
        STR R1, [R0]

        ; Pull-up for PA1 and PA4
        LDR R0, =0x4002000C
        LDR R1, [R0]
        BIC R1, R1, #(0x3 << 2)
        ORR R1, R1, #(0x1 << 2)
        BIC R1, R1, #(0x3 << 8)
        ORR R1, R1, #(0x1 << 8)
        STR R1, [R0]

        ; TIM2 PWM Setup on PA0
        LDR R0, =0x40000000
        LDR R1, =83
        STR R1, [R0, #0x28]      ; TIM2_PSC
        LDR R1, =1000
        STR R1, [R0, #0x2C]      ; TIM2_ARR
        MOV R1, #100
        STR R1, [R0, #0x34]      ; TIM2_CCR1
        LDR R1, =0x0060
        ORR R1, R1, #0x08
        STR R1, [R0, #0x18]      ; CCMR1
        MOV R1, #1
        STR R1, [R0, #0x20]      ; CCER
        LDR R1, [R0]
        ORR R1, R1, #0x81
        STR R1, [R0]

        ; USART2 config (baud = 9600)
        LDR R0, =0x4000440C
        LDR R1, =0x683
        STR R1, [R0]             ; USART2_BRR

        LDR R0, =0x4000440C
        LDR R1, =0x200C
        STR R1, [R0]             ; UE + RE + TE

        ; Init state vars
        MOV R4, #1      ; prev_door
        MOV R5, #1      ; prev_motion
        MOV R6, #0      ; light_state

main_loop
        ; === Check UART input ===
        LDR R0, =0x4000441C
        LDR R1, [R0]
        TST R1, #0x20
        BEQ check_ir

        LDR R0, =0x40004404
        LDRB R2, [R0]
        CMP R2, #'o'
        BNE check_off
        MOV R6, #1
        LDR R0, =0x40020014
        LDR R1, [R0]
        ORR R1, R1, #(1 << 5)
        STR R1, [R0]
        LDR R0, =0x40000000
        LDR R1, =150
        STR R1, [R0, #0x34]
        BL delay
        B check_ir

check_off
        CMP R2, #'f'
        BNE check_ir
        MOV R6, #0
        LDR R0, =0x40020014
        LDR R1, [R0]
        BIC R1, R1, #(1 << 5)
        STR R1, [R0]
        LDR R0, =0x40000000
        LDR R1, =100
        STR R1, [R0, #0x34]
        BL delay

check_ir
        ; Read GPIOA_IDR
        LDR R1, =0x40020010
        LDR R2, [R1]

        ; PA1 = Door Sensor
        TST R2, #0x02
        BEQ door_blocked
        CMP R4, #0
        BNE check_motion
        CMP R6, #0
        BNE skip_door_action
        MOV R6, #1
        LDR R0, =0x40020014
        LDR R1, [R0]
        ORR R1, R1, #(1 << 5)
        STR R1, [R0]
        LDR R0, =0x40000000
        LDR R1, =150
        STR R1, [R0, #0x34]
        BL delay

skip_door_action
        MOV R4, #1
        B check_motion

door_blocked
        MOV R4, #0
        B check_motion

check_motion
        TST R2, #0x10
        BNE motion_blocked
        CMP R5, #0
        BNE end_loop
        CMP R6, #1
        BNE motion_uncovered_exit
        MOV R6, #0
        LDR R0, =0x40020014
        LDR R1, [R0]
        BIC R1, R1, #(1 << 5)
        STR R1, [R0]
        LDR R0, =0x40000000
        LDR R1, =100
        STR R1, [R0, #0x34]
        BL delay

motion_uncovered_exit
        MOV R5, #1
        B end_loop

motion_blocked
        MOV R5, #0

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
