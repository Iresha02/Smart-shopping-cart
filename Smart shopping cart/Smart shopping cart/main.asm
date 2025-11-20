;
; Smart shopping cart.asm
;
; Created: 1/28/2025 2:16:09 PM
; Author : irana
;


; Assumptions:
;   - Left IR sensor: PINB0
;   - Center IR sensor: PINB1
;   - Right IR sensor: PINB2
;   - Left motor: PORTD0 (forward) and PORTD1 (backward)
;   - Right motor: PORTD2 (forward) and PORTD3 (backward)

.include "m328Pdef.inc"

.def temp = r16          ; Temporary register
.def sensor_state = r17  ; Register to hold sensor state

; Initialize ports
init:
    ldi temp, 0b00000111 ; Set PINB0, PINB1, PINB2 as input for sensors
    out DDRB, temp       ; Rest are inputs (0)
    ldi temp, 0b00001111 ; Set PORTD0-PORTD3 as outputs for motors
    out DDRD, temp
    clr temp             ; Clear temp register
    out PORTD, temp      ; Ensure motors are off initially
    rjmp main_loop       ; Jump to main loop

; Main control loop
main_loop:
    in sensor_state, PINB        ; Read sensor values from PINB
    andi sensor_state, 0b00000111 ; Mask only PINB0, PINB1, PINB2

	 ; Sensor state cases
    cpi sensor_state, 0b00000001      ; Left sensor detects the line
    breq turn_left

    cpi sensor_state, 0b00000010      ; Center sensor detects the line
    breq move_forward

    cpi sensor_state, 0b00000100      ; Right sensor detects the line
    breq turn_right

    cpi sensor_state, 0b00000011      ; Left sensors detects a count
    breq stop_and_count

    cpi sensor_state, 0b00000111      ; Both sensors detect the count
    breq stop_and_count

    cpi sensor_state, 0b00000110      ; Left sensors detects a count
    breq stop_and_count

    rjmp stop_motors             ; Otherwise, stop motors

; Subroutine: Move forward
move_forward:
    ldi temp, 0b00000101         ; Both motors forward
    out PORTD, temp
    rjmp main_loop

; Subroutine: Turn left
turn_left:
    ldi temp, 0b00000110         ; Left motor backward, right motor forward
    out PORTD, temp
    rjmp main_loop

; Subroutine: Turn right
turn_right:
    ldi temp, 0b00001001         ; Right motor backward, left motor forward
    out PORTD, temp
    rjmp main_loop

; Subroutine: Stop motors
stop_motors:
    clr temp                     ; Stop all motor signals
    out PORTD, temp
    rjmp main_loop

; Subroutine: Stop motors and count stops
stop_and_count:
    clr temp                     ; Clear the temp register (set it to 0)
    out PORTD, temp              ; Write 0 to PORTD to stop all motors

	; Increment the stopped count
	inc stopped_count         ; Increment by 1
	sts 0x0100, r18    ; Store r18 into SRAM at address 0x0100


		   ; inc temp                     ; Increment the count
		   ; sts stopped_count, temp      ; Store the updated count back to memory

	; Compare the count to the target number
 ;   lds temp, stopped_count      ; Load the stop count again
 ;   cpi temp, shopping_list       ; Compare it to the target value
 ;   breq move_arm        ; If equal, start the moving arm

	rjmp move_forward               ; Return to the main loop

; Define variables
.def stopped_count = r18  ; Define r16 as stopped_count
ldi stopped_count, 0      ; Initialize it to 0

; End of program