;Laboratorio de prueba 7
    
; PIC16F877A Configuration Bit Settings

; Assembly source line config statements

#include "p16f877a.inc"

; CONFIG
; __config 0x3F3A
 __CONFIG _FOSC_HS & _WDTE_OFF & _PWRTE_OFF & _BOREN_OFF & _LVP_OFF & _CPD_OFF & _WRT_OFF & _CP_OFF
; TODO INSERT CONFIG CODE HERE USING CONFIG BITS GENERATOR
;LABORATORIO 7
 ; HANS PIERRI SEMPÉ 1083920
 ;Jhonathan Velasquez 1137521
 ;Nelly Ajcip 1098519
 ;********************* DEFINICIÓN DE VARIABLES *************************
;Variables compartidas entre bancos
UDATA_SHR 0x70

W_TEMP	    RES 1
STATUS_TEMP RES 1
FSRTEMP	    RES 1
CONTTMR0_0  RES 1
CONTTMR0_1  RES 1
 
ROWCONTROL  RES 1
COLCONTROL  RES 1
CHNGCONTROL RES 1

RNUM1	RES 1
RNUM2	RES 1
RNUM3	RES 1
	
;Variables del banco 0 (no compartidas)
UDATA 0x20    
RES_VECT  CODE    0x0000            ; processor reset vector
    GOTO    SETUP                   ; go to beginning of program

INT_VECT CODE	  0x0004    
    
PUSH    MOVWF	    W_TEMP
        SWAPF	    STATUS, W
        MOVWF	    STATUS_TEMP
	SWAPF	    FSR,W
	MOVWF	    FSRTEMP	
	
Interrupciones
				    ; La interrupción solamente se puede disparar por la interrupción del
				    ; timer entonces solo se ejecuta su interrupción.
	;MOVLW	    D'60'	    ;Reiniciar el valor del timer a los valores iniciales
	MOVLW	    D'215'
	MOVWF	    TMR0	    ;Limpiar la bandera para que vuelva a disparar la interrupcion
        BCF	    INTCON, T0IF
	
	;DECFSZ	    CONTTMR0_0
	;GOTO	    POP
	;MOVLW	    D'200'
	;MOVWF	    CONTTMR0_0
	CLRF    PORTB
	CLRF    PORTC
	
	;Aquí va la configuración de las salidas de la matriz, dentro de la interrupción
	;Se configura para cada figura
	
    COLTEST
	    BTFSC   ROWCONTROL, 7   ;Revisando que el 0 no llegue al bit7
	    GOTO    ROTATECOL
	    MOVLW   0XFF
	    MOVWF   ROWCONTROL
	    BCF	    ROWCONTROL,0
	    GOTO    OUTPUT
    ROTATECOL
	    BSF	    STATUS, C
	    RLF	    ROWCONTROL
    OUTPUT
	    
	    BTFSS      PORTD,1
	    GOTO  FIG1
	    BTFSS      PORTD,2
	    GOTO  FIG2
	    BTFSS      PORTD,3
	    GOTO FIG3
	    GOTO POP
	    
	FIG3
	    BTFSS   ROWCONTROL, 0
	    MOVLW   B'11100111'
	    BTFSS   ROWCONTROL, 1
	    MOVLW   B'11000011'
	    BTFSS   ROWCONTROL, 2
	    MOVLW    B'10000001'
	    BTFSS   ROWCONTROL, 3
	    MOVLW    B'00000000'
	    BTFSS   ROWCONTROL, 4
	    MOVLW    B'00000000'
	    BTFSS   ROWCONTROL, 5
	    MOVLW    B'10000001'
	    BTFSS   ROWCONTROL, 6
	    MOVLW   B'11000011'
	    BTFSS   ROWCONTROL, 7
	    MOVLW   B'11100111'
	    GOTO DISPLAY
	FIG2
	    BTFSS   ROWCONTROL, 0
	    MOVLW   B'00000000'
	    BTFSS   ROWCONTROL, 1
	    MOVLW   B'00011000'
	    BTFSS   ROWCONTROL, 2
	    MOVLW   B'00111100'
	    BTFSS   ROWCONTROL, 3
	    MOVLW   B'01111110'
	    BTFSS   ROWCONTROL, 4
	    MOVLW   B'11111111'
	    BTFSS   ROWCONTROL, 5
	    MOVLW   B'11111111'
	    BTFSS   ROWCONTROL, 6
	    MOVLW   B'11111111'
	    BTFSS   ROWCONTROL, 7
	    MOVLW   B'01100110'
	    GOTO DISPLAY

	FIG1
	    BTFSS   ROWCONTROL, 0
	    MOVLW   B'00011000'
	    BTFSS   ROWCONTROL, 1
	    MOVLW   B'01111110'
	    BTFSS   ROWCONTROL, 2
	    MOVLW   B'11111111'
	    BTFSS   ROWCONTROL, 3
	    MOVLW   B'11111111'
	    BTFSS   ROWCONTROL, 4
	    MOVLW   B'11111111'
	    BTFSS   ROWCONTROL, 5
	    MOVLW   B'11111111'
	    BTFSS   ROWCONTROL, 6
	    MOVLW   B'01111110'
	    BTFSS   ROWCONTROL, 7
	    MOVLW   B'00011000'
	    GOTO DISPLAY
	    
	DISPLAY 
	    MOVWF   COLCONTROL
	    MOVFW   ROWCONTROL
	    MOVWF   PORTC
	    MOVFW   COLCONTROL
	    MOVWF   PORTB
	    GOTO POP

    
POP     SWAPF	    FSRTEMP,W
	MOVWF	    FSR
	SWAPF	    STATUS_TEMP, W
	MOVWF	    STATUS
	MOVFW	    W_TEMP
	

        RETFIE 	
    
; TODO ADD INTERRUPTS HERE IF USED

MAIN_PROG CODE                      ; let linker place main program

;Vamos a usar PORTB para controlar las filas y PORTC para las columnas
SETUP
 BANKSEL	    OPTION_REG
	BCF	    OPTION_REG, T0CS     	;Limpia el pin TOCS para utilizarlo
	BCF	    OPTION_REG, PSA			;Limpia el pin PSA 
	MOVLW	    B'00000111' 		;Configurando para que se dispare cada 10. MILI segundos
	IORWF	    OPTION_REG			;porque hacer un OR (IORWF) con el 00000111, porque funciona para forzar unos
	
	;Configurando como salidas y entradas los puertos correspondientes
	BANKSEL TRISA
	CLRF    TRISB
	CLRF    TRISC
	;MOVLW	    0XFF
	MOVLW	    B'11111111'	;
	MOVWF	    TRISD		; todo el puerto D sera la entrada para los botones

	BANKSEL	    TMR0
	MOVLW	    D'60'				; Valor inicial de 60, aplicar ecuacion 
	MOVWF	    TMR0
	MOVLW	    D'200'				; Valor incial de 100, aplicar ecuacion
	MOVWF	    CONTTMR0_0			
	BSF	    INTCON, GIE				;Encinede las interrupciones globales
	BSF	    INTCON, TMR0IE			;Encinede las interrupciones globales	
	;CLRF PORTB
 

	BANKSEL TMR0
	;Valor inicial de las filas
	MOVLW  b'00000001'
	MOVWF   COLCONTROL
	;VALOR INICIAL DE LAS COLUMNAS, SOLO LA COLUMNA EN 0 ENCIENDE LOS LED
	MOVLW   B'11111110'
	MOVWF   ROWCONTROL
MAIN
   
    GOTO MAIN                          ; loop forever
    
    END
