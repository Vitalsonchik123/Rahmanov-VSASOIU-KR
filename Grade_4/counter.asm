START:
    ADDI R1, R0, 0      ; R1 = счетчик (0)

    ; Загружаем 0xFF00 в R2 (адрес кнопок)
    ADDI R2, R0, -32
    ADD R2, R2, R2      ; -64
    ADD R2, R2, R2      ; -128
    ADD R2, R2, R2      ; -256 (0xFF00)

    ADDI R3, R0, 1
    ADD R4, R2, R3      ; R4 = 0xFF01 (Адрес дисплея)

    SW R1, 0(R4)        ; Выводим 0 при старте

MAIN_LOOP:
    LW R3, 0(R2)        ; Читаем кнопки

    ; Проверка +1
    ADDI R5, R0, 1
    AND R6, R3, R5
    BNE R6, R0, DO_PLUS

    ; Проверка -1
    ADDI R5, R0, 2
    AND R6, R3, R5
    BNE R6, R0, DO_MINUS

    JMP WRITE_DISP

DO_PLUS:
    ADDI R1, R1, 1      ; Счетчик++
    JMP WAIT_RELEASE

DO_MINUS:
    ADDI R1, R1, -1     ; Счетчик--

WAIT_RELEASE:
    LW R3, 0(R2)        ; Читаем кнопки
    BNE R3, R0, WAIT_RELEASE ; Ждем отпускания

WRITE_DISP:
    SW R1, 0(R4)        ; Пишем значение на дисплей

    ; Задержка
    ADDI R6, R0, 0
DELAY:
    ADDI R6, R6, 1
    ADDI R7, R0, 10
    BNE R6, R7, DELAY
    JMP MAIN_LOOP
