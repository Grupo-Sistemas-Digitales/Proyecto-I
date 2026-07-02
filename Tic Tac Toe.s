.data 

GANAX: .string "GANADOR: X\n"
GANAO: .string "GANADOR: O\n"

.text
MAIN:
li t0 0xf0000014    #LED_MATRIX_0_BASE
li a1 0x23          #LED_MATRIX_0_WIDTH
li a2 0x19          #LED_MATRIX_0_HEIGHT
li a3 0xf0000004    #D_PAD_0_BASE
li a4 0xf0000000    #SWITCHES_0_BASE

INITIALIZE:
    #Colores (Negro, Cian, Azul, Blanco)
    li s0, 0x00000000 
    li s1, 0x0000FFFF
    li s2, 0x000000FF
    li s3, 0x00FFFFFF    
    #Contadores
    addi t1, zero, 2        #Para armar las columnas   
    addi t2, zero, 25       #Conteo de filas
    addi t3, zero, 35       #Conteo de columnas  
    addi t4, zero, 1        #Contador para el D_PAD
    addi t5, zero, 1        #Contador para el switch
    #Variables
    mv s4, t0  
    mv tp, zero  
    mv s10, zero
    mv s11, zero  
    addi s4, s4, 44  
    addi a5, zero, 17       #Iteracion de las lineas horizontales        
    addi a6, zero, 1        #True
    addi tp, zero, 2
    mv s6, t0
    sw s3, 0(s6)

#SECCION 1: Se dibujan las lineas 
marco_columnas:
    sw s2, 0(s4)
    addi t1, t1, -1
    addi s4, s4, 48
    bnez t1, marco_columnas
    addi t1, t1, 2
    addi t2, t2, -1
    beq t2, a5, marco_filas 
    addi s4, s4, 44 
    bnez t2, marco_columnas
    j Presionar_D_Pad
    
marco_filas:
    sw s2, 0(s4)
    addi t3, t3, -1
    addi s4, s4, 4
    bnez t3, marco_filas
    addi t3, t3, 35
    addi s4, s4, 44
    addi a5, zero, 9
    j marco_columnas

#SECCION 2: control del juego con el D-PAD y switches
Presionar_D_Pad:
    lw s5, 0(a3)
    beq s5, a6, BUTTON_UP
    lw s5, 4(a3)
    beq s5, a6, BUTTON_DOWN
    lw s5, 8(a3)
    beq s5, a6, BUTTON_LEFT
    lw s5, 12(a3)
    beq s5, a6, BUTTON_RIGHT
    lw s5, 0(a4)
    beq s5, a6, COMPROBANTE_DE_MARCAS
    beq s5, tp, Reiniciar_Juego
    j Presionar_D_Pad
    
#identica que boton se esta presionando 
BUTTON_UP:
    addi s7, zero, 3
    bge s7, t4, LIMITE_ESPACIO
    addi t4, t4, -3
    sw s0, 0(s6)
    addi s6, s6, -1260 
    sw s3, 0(s6)
    j UP_BUTTON_NOT_PRESSED
    
BUTTON_DOWN:
    addi s7, zero, 7
    bge t4, s7, LIMITE_ESPACIO
    addi t4, t4, 3
    sw s0, 0(s6)
    addi s6, s6, 1260 
    sw s3, 0(s6)
    j DOWN_BUTTON_NOT_PRESSED

BUTTON_RIGHT:
    addi s7, zero, 3
    beq s7, t4, LIMITE_ESPACIO
    addi s7, zero, 6
    beq s7, t4, LIMITE_ESPACIO
    addi s7, zero, 9
    beq s7, t4, LIMITE_ESPACIO
    addi t4, t4, 1
    sw s0, 0(s6)
    addi s6, s6, 48
    sw s3, 0(s6)
    j RIGHT_BUTTON_NOT_PRESSED

BUTTON_LEFT:
    addi s7, zero, 1
    beq s7, t4, LIMITE_ESPACIO
    addi s7, zero, 4
    beq s7, t4, LIMITE_ESPACIO
    addi s7, zero, 7
    beq s7, t4, LIMITE_ESPACIO
    addi t4, t4, -1
    sw s0, 0(s6)
    addi s6, s6, -48
    sw s3, 0(s6)
    j LEFT_BUTTON_NOT_PRESSED
    
#Identifica cuando el usuario deja de precionar el D-PAD
UP_BUTTON_NOT_PRESSED:
    lw s5, 0(a3)
    beq s5, zero, Presionar_D_Pad
    beq s5, a6, UP_BUTTON_NOT_PRESSED

DOWN_BUTTON_NOT_PRESSED:
    lw s5, 4(a3)
    beq s5, zero, Presionar_D_Pad
    beq s5, a6, DOWN_BUTTON_NOT_PRESSED

LEFT_BUTTON_NOT_PRESSED:
    lw s5, 8(a3)
    beq s5, zero, Presionar_D_Pad
    beq s5, a6, LEFT_BUTTON_NOT_PRESSED

RIGHT_BUTTON_NOT_PRESSED:
    lw s5, 12(a3)
    beq s5, zero, Presionar_D_Pad
    beq s5, a6, RIGHT_BUTTON_NOT_PRESSED

#Evita que el ususario intente salir de los 9 espacios
LIMITE_ESPACIO:
    j Presionar_D_Pad
 
 
#SECCION 3: Controla el switch 0
SWITCH_UP:
    bnez t5, START_DRAWING_X
    beqz t5, START_DRAWING_O
    
#identifica cuando el usuario desactiva el switch
SWITCH_DOWN:
    lw s5, 0(a4)
    beq s5, zero, Presionar_D_Pad
    beq s5, a6, SWITCH_DOWN

#SECCION 4: Dibuja las X y las O en el espacio asignado
START_DRAWING_X:
    mv s9, s6
    mv s8, s6
    addi t6, zero, 5
    addi s9, s9, 148
    addi s8, s8, 172
    addi t5, t5, -1
    j DRAW_X
    
DRAW_X:
    addi s9, s9, 4
    sw s1, 0(s9)
    addi s8, s8, -4
    sw s1, 0(s8)
    addi s9, s9, 140
    addi s8, s8, 140
    addi t6, t6, -1
    bnez t6, DRAW_X
    j AGREGAR_X
    
START_DRAWING_O:
    mv s9, s6 
    mv s8, s6
    addi s9, s9, 156
    addi s8, s8, 168
    addi t6, zero, 3
    addi t5, t5, 1
    
DRAW_O_I:
    sw s1, 0(s9)
    addi s9, s9, 4
    sw s1, 0(s9)
    addi s9, s9, 4
    sw s1, 0(s9)
    beqz t6, AGREGAR_O
    
DRAW_O_II:
    addi s8, s8, 124
    sw s1, 0(s8)
    addi s8, s8, 16
    sw s1, 0(s8)
    addi t6, t6, -1
    bnez t6, DRAW_O_II
    addi s9, s9, 552
    beqz t6, DRAW_O_I

#Comprueba que el espacio no este ocupado por una X u O antes de dibujar
COMPROBANTE_DE_MARCAS:
    mv s8, s6
    addi s8, s8, 152
    lw s5, 0(s8)
    beq s5, s1, SWITCH_DOWN
    addi s8, s8, 4
    lw s5, 0(s8)
    beq s5, s1, SWITCH_DOWN
    j SWITCH_UP


#SECCION 5: Agrega la X u O a un registro y comprueba si hay un ganador
AGREGAR_X:
    mv t2, t0
    beq t2, s6, Posicion_1_X
    addi t2, t2, 48
    beq t2, s6, Posicion_2_X
    addi t2, t2, 48
    beq t2, s6, Posicion_3_X
    addi t2, t2, 1164 
    beq t2, s6, Posicion_4_X
    addi t2, t2, 48
    beq t2, s6, Posicion_5_X
    addi t2, t2, 48
    beq t2, s6, Posicion_6_X
    addi t2, t2, 1164
    beq t2, s6, Posicion_7_X
    addi t2, t2, 48
    beq t2, s6, Posicion_8_X
    addi t2, t2, 48
    beq t2, s6, Posicion_9_X
    
Posicion_1_X:
    ori s10, s10, 256
    j COMPROBAR_GANADOR_X
Posicion_2_X:
    ori s10, s10, 128
    j COMPROBAR_GANADOR_X
Posicion_3_X:
    ori s10, s10, 64
    j COMPROBAR_GANADOR_X
Posicion_4_X:
    ori s10, s10, 32
    j COMPROBAR_GANADOR_X
Posicion_5_X:
    ori s10, s10, 16
    j COMPROBAR_GANADOR_X
Posicion_6_X:
    ori s10, s10, 8
    j COMPROBAR_GANADOR_X
Posicion_7_X:
    ori s10, s10, 4
    j COMPROBAR_GANADOR_X
Posicion_8_X:
    ori s10, s10, 2
    j COMPROBAR_GANADOR_X
Posicion_9_X:
    ori s10, s10, 1
    j COMPROBAR_GANADOR_X

COMPROBAR_GANADOR_X:
    mv t1, zero
    andi t6, s10, 448
    addi t1, zero, 448
    beq t6, t1, GANA_X
    
    andi t6, s10, 56
    addi t1, zero, 56
    beq t6, t1, GANA_X
    
    andi t6, s10, 7
    addi t1, zero, 7
    beq t6, t1, GANA_X
    
    andi t6, s10, 292
    addi t1, zero, 292
    beq t6, t1, GANA_X
    
    andi t6, s10, 146
    addi t1, zero, 146
    beq t6, t1, GANA_X
    
    andi t6, s10, 73
    addi t1, zero, 73
    beq t6, t1, GANA_X
    
    andi t6, s10, 273
    addi t1, zero, 273
    beq t6, t1, GANA_X
    
    andi t6, s10, 84
    addi t1, zero, 84
    beq t6, t1, GANA_X
    
    j SWITCH_DOWN

AGREGAR_O:
    mv t2, t0
    beq t2, s6, Posicion_1_O
    addi t2, t2, 48
    beq t2, s6, Posicion_2_O
    addi t2, t2, 48
    beq t2, s6, Posicion_3_O
    addi t2, t2, 1164 
    beq t2, s6, Posicion_4_O
    addi t2, t2, 48
    beq t2, s6, Posicion_5_O
    addi t2, t2, 48
    beq t2, s6, Posicion_6_O
    addi t2, t2, 1164
    beq t2, s6, Posicion_7_O
    addi t2, t2, 48
    beq t2, s6, Posicion_8_O
    addi t2, t2, 48
    beq t2, s6, Posicion_9_O
    
Posicion_1_O:
    ori s11, s11, 256
    j COMPROBAR_GANADOR_O
Posicion_2_O:
    ori s11, s11, 128
    j COMPROBAR_GANADOR_O
Posicion_3_O:
    ori s11, s11, 64
    j COMPROBAR_GANADOR_O
Posicion_4_O:
    ori s11, s11, 32
    j COMPROBAR_GANADOR_O
Posicion_5_O:
    ori s11, s11, 16
    j COMPROBAR_GANADOR_O
Posicion_6_O:
    ori s11, s11, 8
    j COMPROBAR_GANADOR_O
Posicion_7_O:
    ori s11, s11, 4
    j COMPROBAR_GANADOR_O
Posicion_8_O:
    ori s11, s11, 2
    j COMPROBAR_GANADOR_O
Posicion_9_O:
    ori s11, s11, 1
    j COMPROBAR_GANADOR_O

COMPROBAR_GANADOR_O:
    mv t1, zero
    andi t6, s11, 448
    addi t1, zero, 448
    beq t6, t1, GANA_O
    
    andi t6, s11, 56
    addi t1, zero, 56
    beq t6, t1, GANA_O
    
    andi t6, s11, 7
    addi t1, zero, 7
    beq t6, t1, GANA_O
    
    andi t6, s11, 292
    addi t1, zero, 292
    beq t6, t1, GANA_O
    
    andi t6, s11, 146
    addi t1, zero, 146
    beq t6, t1, GANA_O
    
    andi t6, s11, 73
    addi t1, zero, 73
    beq t6, t1, GANA_O
    
    andi t6, s11, 273
    addi t1, zero, 273
    beq t6, t1, GANA_O
    
    andi t6, s11, 84
    addi t1, zero, 84
    beq t6, t1, GANA_O
    
    j SWITCH_DOWN
 

#SECCION 6: Anuncia a el ganador, detiene el juego y prepara la limpieza
GANA_X:
    la a0, GANAX    #Anucia que gana X en la consola
    li a7, 4          
    ecall
    j Reiniciar_Juego
    
GANA_O:
    la a0, GANAO    #Anucia que gana O en la consola
    li a7, 4          
    ecall
    j Reiniciar_Juego
    
Reiniciar_Juego:
    mv s8, zero
    mv s8, t0
    addi s9, zero, 875
    j SECOND_SWITCH_UP
    
#SECCION 7: Controla el segundo switch e inicia un nuevo juego
SECOND_SWITCH_UP:
    lw s5, 0(a4)
    beq s5, tp, Limpiar_LEDS
    j SECOND_SWITCH_UP

Limpiar_LEDS:
    sw s0, 0(s8)
    addi s8, s8, 4
    addi s9, s9, -1
    beqz s9, Limpiar_REGISTROS
    j Limpiar_LEDS

Limpiar_REGISTROS:
    mv t1, zero
    mv t2, zero
    mv t3, zero
    mv t4, zero
    mv t5, zero
    mv t6, zero
    mv a5, zero
    mv a6, zero
    mv a7, zero
    mv s1, zero
    mv s2, zero
    mv s3, zero
    mv s4, zero
    mv s5, zero
    mv s6, zero
    mv s7, zero
    mv s8, zero
    mv s9, zero
    mv s10, zero
    mv s11, zero
    j SECOND_SWITCH_DOWN
    
SECOND_SWITCH_DOWN:
    lw s5, 0(a4)
    beq s5, zero, MAIN
    j SECOND_SWITCH_DOWN

#FIN (El juego inicia de nuevo)
