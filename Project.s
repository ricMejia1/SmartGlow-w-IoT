;;;; None IoT
;;;;        AREA SmartGlow, CODE, READONLY
;;;;        EXPORT __main

;;;;__main  PROC
;;;;        ; Enable GPIOA and TIM2 clocks
;;;;        LDR R0, =0x40023830      ; RCC_AHB1ENR
;;;;        LDR R1, =0x00000001      ; Enable GPIOA
;;;;        STR R1, [R0]

;;;;        LDR R0, =0x40023840      ; RCC_APB1ENR
;;;;        LDR R1, =0x00000001      ; Enable TIM2
;;;;        STR R1, [R0]

;;;;        ; ================================
;;;;        ; Configure PA0 as AF (PWM), PA1 & PA4 as Input (IR), PA5 as Output (LED)
;;;;        LDR R0, =0x40020000      ; GPIOA base address
;;;;        LDR R1, [R0]
;;;;        BIC R1, R1, #(0x3 << 0)      ; PA0 = AF
;;;;        ORR R1, R1, #(0x2 << 0)
;;;;        BIC R1, R1, #(0x3 << 2)      ; PA1 = input
;;;;        BIC R1, R1, #(0x3 << 8)      ; PA4 = input
;;;;        BIC R1, R1, #(0x3 << 10)     ; PA5 = output
;;;;        ORR R1, R1, #(0x1 << 10)
;;;;        STR R1, [R0]

;;;;        ; Set AFRL for PA0 = AF1
;;;;        LDR R0, =0x40020020
;;;;        LDR R1, [R0]
;;;;        BIC R1, R1, #(0xF << 0)
;;;;        ORR R1, R1, #(0x1 << 0)
;;;;        STR R1, [R0]

;;;;        ; Pull-up for PA1 and PA4
;;;;        LDR R0, =0x4002000C
;;;;        LDR R1, [R0]
;;;;        BIC R1, R1, #(0x3 << 2)
;;;;        ORR R1, R1, #(0x1 << 2)
;;;;        BIC R1, R1, #(0x3 << 8)
;;;;        ORR R1, R1, #(0x1 << 8)
;;;;        STR R1, [R0]

;;;;        ; ================================
;;;;        ; Configure TIM2 for PWM on PA0
;;;;        LDR R0, =0x40000000
;;;;        LDR R1, =83
;;;;        STR R1, [R0, #0x28]      ; PSC
;;;;        LDR R1, =1000
;;;;        STR R1, [R0, #0x2C]      ; ARR
;;;;        MOV R1, #100
;;;;        STR R1, [R0, #0x34]      ; CCR1 = 0°
;;;;        LDR R1, =0x0060
;;;;        ORR R1, R1, #0x08
;;;;        STR R1, [R0, #0x18]
;;;;        MOV R1, #1
;;;;        STR R1, [R0, #0x20]
;;;;        LDR R1, [R0]
;;;;        ORR R1, R1, #0x81
;;;;        STR R1, [R0]

;;;;        ; Init state vars
;;;;        MOV R4, #1      ; prev_door
;;;;        MOV R5, #1      ; prev_motion
;;;;        MOV R6, #0      ; light_state

;;;;main_loop
;;;;        ; Read GPIOA_IDR
;;;;        LDR R1, =0x40020010
;;;;        LDR R2, [R1]

;;;;        ; === PA1 Door Sensor ===
;;;;        TST R2, #0x02
;;;;        BEQ door_blocked
;;;;        CMP R4, #0
;;;;        BNE check_motion

;;;;        ; Door was blocked, now unblocked ? trigger light/servo ON
;;;;        CMP R6, #0
;;;;        BNE skip_door_action
;;;;        MOV R6, #1
;;;;        LDR R0, =0x40020014
;;;;        LDR R1, [R0]
;;;;        ORR R1, R1, #(1 << 5)
;;;;        STR R1, [R0]
;;;;        LDR R0, =0x40000000
;;;;        LDR R1, =150
;;;;        STR R1, [R0, #0x34]
;;;;        BL delay

;;;;skip_door_action
;;;;        MOV R4, #1
;;;;        B check_motion

;;;;door_blocked
;;;;        MOV R4, #0
;;;;        B check_motion

;;;;        ; === PA4 Motion Sensor ===
;;;;check_motion
;;;;        TST R2, #0x10
;;;;        BNE motion_blocked
;;;;        CMP R5, #0
;;;;        BNE end_loop

;;;;        ; Motion just became unblocked ? turn OFF LED and reset servo
;;;;        CMP R6, #1
;;;;        BNE motion_uncovered_exit
;;;;        MOV R6, #0
;;;;        LDR R0, =0x40020014
;;;;        LDR R1, [R0]
;;;;        BIC R1, R1, #(1 << 5)
;;;;        STR R1, [R0]
;;;;        LDR R0, =0x40000000
;;;;        LDR R1, =100
;;;;        STR R1, [R0, #0x34]
;;;;        BL delay

;;;;motion_uncovered_exit
;;;;        MOV R5, #1
;;;;        B end_loop

;;;;motion_blocked
;;;;        MOV R5, #0

;;;;end_loop
;;;;        B main_loop

;;;;        ENDP

;;;;delay   PROC
;;;;        MOV R7, #0x10000
;;;;wait_lp SUBS R7, R7, #1
;;;;        BNE wait_lp
;;;;        BX LR
;;;;        ENDP

;;;;        END

;;;;SmartGlow with IoT (only turn on and off)
;
; Description:
; This program controls an automated light system using:
; - A door sensor (IR sensor)
; - A motion sensor (IR sensor)
; - Manual IoT control over UART ('o' to turn ON, 'f' to turn OFF)
; It configures GPIOs, PWM generation on PA0 to control servo movements, 
; and reads sensor states from PA1 (door) and PA4 (motion).
; A servo motor toggles a light switch based on sensor readings and 
; commands received over UART (USART1).
;
; Peripherals Used:
; - GPIOA (inputs/outputs)
; - TIM2 (PWM generation on PA0)
; - USART1 (receive IoT commands on PA10)
;
; Inputs:
; - PA1 = Door Sensor (active low when covered)
; - PA4 = Motion Sensor (active low when covered)
;
; Outputs:
; - PA5 = Output to control LED/light (ON/OFF)
; - PA0 = PWM signal to control servo brightness level
;
; By: Ricardo Mejia
; ********************************************************************

        AREA SmartGlow, CODE, READONLY
        EXPORT __main

__main  PROC
        ; Enable GPIOA clock
        LDR R0, =0x40023830      ; RCC_AHB1ENR
        LDR R1, =0x00000001
        STR R1, [R0]

        ; Enable USART1 clock
        LDR R0, =0x40023844      ; RCC_APB2ENR
        LDR R1, =0x00000010      ; USART1 enable
        STR R1, [R0]

        ; Enable TIM2 clock
        LDR R0, =0x40023840      ; RCC_APB1ENR
        LDR R1, =0x00000001
        STR R1, [R0]

        ; Configure GPIOA pins
        LDR R0, =0x40020000      ; GPIOA MODER
        LDR R1, [R0]
        ; Set PA0 as Alternate Function (PWM output)
        BIC R1, R1, #(0x3 << 0)
        ORR R1, R1, #(0x2 << 0)
        ; Set PA1 as input (door sensor)
        BIC R1, R1, #(0x3 << 2)
        ; Set PA4 as input (motion sensor)
        BIC R1, R1, #(0x3 << 8)
        ; Set PA5 as output (light control)
        BIC R1, R1, #(0x3 << 10)
        ORR R1, R1, #(0x1 << 10)
        ; Set PA10 as Alternate Function (USART1 RX)
        BIC R1, R1, #(0x3 << 20)
        ORR R1, R1, #(0x2 << 20)
        STR R1, [R0]

        ; Configure Alternate Function for PA0 and PA10
        LDR R0, =0x40020020      ; GPIOA AFRL
        LDR R1, [R0]
        BIC R1, R1, #(0xF << 0)  ; Clear
        ORR R1, R1, #(0x1 << 0)  ; PA0 AF1 (TIM2)
        STR R1, [R0]

        LDR R0, =0x40020024      ; GPIOA AFRH
        LDR R1, [R0]
        BIC R1, R1, #(0xF << 8)
        ORR R1, R1, #(0x7 << 8)  ; PA10 AF7 (USART1)
        STR R1, [R0]

        ; Enable pull-up resistors for PA1 and PA4
        LDR R0, =0x4002000C      ; GPIOA PUPDR
        LDR R1, [R0]
        BIC R1, R1, #(0x3 << 2)
        ORR R1, R1, #(0x1 << 2)  ; Pull-up PA1
        BIC R1, R1, #(0x3 << 8)
        ORR R1, R1, #(0x1 << 8)  ; Pull-up PA4
        STR R1, [R0]

        ; TIM2 PWM setup (PA0 PWM signal)
        LDR R0, =0x40000000      ; TIM2 base address
        LDR R1, =83              ; Prescaler
        STR R1, [R0, #0x28]
        LDR R1, =1000            ; Auto-reload register (period)
        STR R1, [R0, #0x2C]
        MOV R1, #100             ; Compare value (initial duty cycle)
        STR R1, [R0, #0x34]
        LDR R1, =0x0060          ; PWM mode 1, enable output
        ORR R1, R1, #0x08
        STR R1, [R0, #0x18]
        MOV R1, #1
        STR R1, [R0, #0x20]      ; Enable channel 1
        LDR R1, [R0]
        ORR R1, R1, #0x81        ; Enable TIM2 counter
        STR R1, [R0]

        ; USART1 Initialization (only RX)
        LDR R0, =0x40011008      ; USART1 BRR (baudrate setting)
        LDR R1, =0x683           ; Baud rate for 9600bps approx
        STR R1, [R0]
        LDR R0, =0x4001100C      ; USART1 CR1
        LDR R1, =0x0004          ; Enable receiver
        STR R1, [R0]
        LDR R0, =0x4001100C
        LDR R1, [R0]
        ORR R1, R1, #0x2000      ; Enable USART1
        STR R1, [R0]

        ; Initialize flags
        MOV R4, #1               ; Door state
        MOV R5, #1               ; Motion state
        MOV R6, #0               ; Light control state

main_loop
        ; Check UART receive
        LDR R0, =0x40011000      ; USART1 SR
        LDR R1, [R0]
        TST R1, #0x20            ; RXNE flag
        BEQ check_ir             ; No data -> check IR sensors

        ; Data received
        LDR R0, =0x40011004      ; USART1 DR
        LDRB R2, [R0]            ; Read received byte
        CMP R2, #'o'             ; 'o' = turn ON light
        BNE check_off
        MOV R6, #1               ; Light ON
        LDR R0, =0x40020014      ; GPIOA ODR
        LDR R1, [R0]
        ORR R1, R1, #(1 << 5)    ; Set PA5 high (light ON)
        STR R1, [R0]
        LDR R0, =0x40000000
        LDR R1, =150             ; Higher brightness (PWM duty)
        STR R1, [R0, #0x34]
        BL delay
        B check_ir

check_off
        CMP R2, #'f'             ; 'f' = turn OFF light
        BNE check_ir
        MOV R6, #0               ; Light OFF
        LDR R0, =0x40020014
        LDR R1, [R0]
        BIC R1, R1, #(1 << 5)    ; Clear PA5 (light OFF)
        STR R1, [R0]
        LDR R0, =0x40000000
        LDR R1, =100             ; Lower brightness (PWM duty)
        STR R1, [R0, #0x34]
        BL delay

check_ir
        ; Read sensor GPIO inputs
        LDR R1, =0x40020010      ; GPIOA IDR
        LDR R2, [R1]

        ; Check Door Sensor (PA1)
        TST R2, #0x02
        BEQ door_blocked         ; Door covered (active low)
        CMP R4, #0
        BNE check_motion
        CMP R6, #0
        BNE skip_door_action
        MOV R6, #1               ; Turn light ON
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

check_motion
        ; Check Motion Sensor (PA4)
        TST R2, #0x10
        BNE motion_blocked
        CMP R5, #0
        BNE end_loop
        CMP R6, #1
        BNE motion_uncovered_exit
        MOV R6, #0               ; Turn light OFF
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
        B main_loop              ; Repeat forever

        ENDP

; Simple delay subroutine
delay   PROC
        MOV R7, #0x10000
wait_lp SUBS R7, R7, #1
        BNE wait_lp
        BX LR
        ENDP

        END


;;IoT with timer and on and off

