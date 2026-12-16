START:
    ADDI R1, R0, 0      ; R1 = счётчик (0)
    ADDI R2, R0, -32
    ADD R2, R2, R2
    ADD R2, R2, R2
    ADD R2, R2, R2      ; R2 = 0xFF00 (кнопки)
    ADDI R3, R0, 1
    ADD R4, R2, R3      ; R4 = 0xFF01 (дисплей)
    LW R5, 1(R0)        ; R5 = 99 (константа из RAM)
    LW R6, 2(R0)        ; R6 = 10 (константа из RAM)
    SW R1, 0(R4)        ; стартовое значение 00
MAIN_LOOP:
    LW R3, 0(R2)        ; читаем кнопки
    ADDI R7, R0, 1
    AND R7, R3, R7
    BNE R7, R0, DO_PLUS
    ADDI R7, R0, 2
    AND R7, R3, R7
    BNE R7, R0, DO_MINUS
    JMP WRITE_DISP
DO_PLUS:
    LW R5, 1(R0)
    ADDI R1, R1, 1
    SLT R7, R5, R1      ; R1 > 99 ?
    BEQ R7, R0, WAIT_RELEASE
    ADDI R1, R0, 0      ; 100 -> 00
    JMP WAIT_RELEASE
DO_MINUS:
    LW R5, 1(R0)
    ADDI R1, R1, -1
    SLT R7, R5, R1      ; недолет (65535) > 99 ?
    BEQ R7, R0, WAIT_RELEASE
    ADD R1, R5, R0      ; -> 99
WAIT_RELEASE:
    LW R3, 0(R2)
    BNE R3, R0, WAIT_RELEASE
BACK:
    JMP MAIN_LOOP       ; трамплин: держит смещение в пределах imm6
WRITE_DISP:
    ADD R3, R1, R0      ; R3 = единицы (рабочая копия)
    ADDI R7, R0, 0      ; R7 = десятки
BCD_LOOP:
    SLT R5, R3, R6      ; R3 < 10 ?
    BNE R5, R0, BCD_DONE
    SUB R3, R3, R6
    ADDI R7, R7, 1
    JMP BCD_LOOP
BCD_DONE:
    ADD R5, R7, R7      ; десятки * 2
    ADD R5, R5, R5      ; * 4
    ADD R5, R5, R5      ; * 8
    ADD R5, R5, R5      ; * 16
    OR R5, R5, R3       ; упакованный BCD
    SW R5, 0(R4)        ; на дисплей
DELAY:
    ADDI R3, R0, 0
DEL_LOOP:
    ADDI R3, R3, 1
    BNE R3, R6, DEL_LOOP
    JMP BACK
