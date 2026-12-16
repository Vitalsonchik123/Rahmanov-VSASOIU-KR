START:
    ADDI R1, R0, 5     ; R1 = BPM (начинаем с 5)
    ADDI R2, R0, 0      ; R2 = Флаг работы (0 = стоп)

    ; R4 = 0xFF00 (Кнопки)
    ADDI R4, R0, -32
    ADD R4, R4, R4
    ADD R4, R4, R4
    ADD R4, R4, R4

    ; R5 = 0xFF02 (Зуммер)
    ADDI R5, R0, 2
    ADD R5, R4, R5

    ; R6 = 0xFF03 (Светодиод)
    ADDI R6, R0, 3
    ADD R6, R4, R6

MAIN_LOOP:
    LW R7, 0(R4)        ; Читаем кнопки

    ; Проверка +BPM (бит 0)
    ADDI R3, R0, 1
    AND R3, R7, R3
    BNE R3, R0, INC_BPM

    ; Проверка -BPM (бит 1)
    ADDI R3, R0, 2
    AND R3, R7, R3
    BNE R3, R0, DEC_BPM

    ; Проверка Старт (бит 2)
    ADDI R3, R0, 4
    AND R3, R7, R3
    BNE R3, R0, TOGGLE_PLAY

    JMP CHECK_PLAY

CHECK_PLAY:
    BEQ R2, R0, MAIN_LOOP

    ; --- ИГРАЕМ ---
    ADDI R7, R0, 1
    SW R7, 0(R5)        ; Зуммер ВКЛ
    SW R7, 0(R6)        ; Светодиод ВКЛ

    ; Короткая задержка звука
    ADDI R7, R0, 0
SOUND_DELAY:
    ADDI R7, R7, 1
    ADDI R3, R0, 10
    BNE R7, R3, SOUND_DELAY

    SW R0, 0(R5)        ; Зуммер ВЫКЛ
    SW R0, 0(R6)        ; Светодиод ВЫКЛ

    BPM2TICKS R3, R1    ; Считаем задержку
WAIT_TICKS:
    ADDI R3, R3, -1
    BNE R3, R0, WAIT_TICKS

    JMP MAIN_LOOP

INC_BPM:
    ADDI R1, R1, 5
    ADDI R3, R0, 30       ; Максимум 30
    SLT R7, R1, R3
    BNE R7, R0, INC_OK
    ADDI R1, R0, 30
INC_OK:
    JMP WAIT_RELEASE

DEC_BPM:
    ADDI R1, R1, -5
    ADDI R3, R0, 5          ; Минимум 5
    SLT R7, R1, R3
    BEQ R7, R0, DEC_OK
    ADDI R1, R0, 5
DEC_OK:
    JMP WAIT_RELEASE

TOGGLE_PLAY:
    ADDI R3, R0, 1
    SUB R2, R3, R2
    JMP WAIT_RELEASE

WAIT_RELEASE:
    LW R7, 0(R4)
    BNE R7, R0, WAIT_RELEASE
    JMP CHECK_PLAY
