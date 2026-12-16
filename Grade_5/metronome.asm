START:
    SW R0, 0(R0)            ; RAM[0] = счётчик долей = 0
    ADDI R3, R0, 4
    SW R3, 1(R0)            ; RAM[1] = размер такта = 4 (4/4)
    ADDI R1, R0, 5          ; R1 = BPM (старт 5)
    ADDI R2, R0, 0          ; R2 = флаг работы (0 = стоп)
    ADDI R4, R0, -32        ; R4 = 0xFF00 (кнопки)
    ADD R4, R4, R4
    ADD R4, R4, R4
    ADD R4, R4, R4
    ADDI R5, R0, 2
    ADD R5, R4, R5          ; R5 = 0xFF02 (зуммер)
    ADDI R6, R0, 3
    ADD R6, R4, R6          ; R6 = 0xFF03 (светодиод)
MAIN_LOOP:
    LW R7, 0(R4)            ; читаем кнопки
    ADDI R3, R0, 1          ; бит 0: +BPM
    AND R3, R7, R3
    BNE R3, R0, INC_BPM
    ADDI R3, R0, 2          ; бит 1: -BPM
    AND R3, R7, R3
    BNE R3, R0, DEC_BPM
    ADDI R3, R0, 4          ; бит 2: пуск/пауза
    AND R3, R7, R3
    BNE R3, R0, TOGGLE_PLAY
    ADDI R3, R0, 8          ; бит 3: смена размера 3/4 <-> 4/4
    AND R3, R7, R3
    BNE R3, R0, TOGGLE_METER
    JMP CHECK_PLAY
INC_BPM:
    ADDI R1, R1, 5
    ADDI R3, R0, 30         ; максимум 30
    SLT R7, R1, R3
    BNE R7, R0, INC_OK
    ADDI R1, R0, 30
INC_OK:
    JMP WAIT_RELEASE
DEC_BPM:
    ADDI R1, R1, -5
    ADDI R3, R0, 5          ; минимум 5
    SLT R7, R1, R3
    BEQ R7, R0, DEC_OK
    ADDI R1, R0, 5
DEC_OK:
    JMP WAIT_RELEASE
TOGGLE_PLAY:
    ADDI R3, R0, 1
    SUB R2, R3, R2          ; инверсия флага работы
    JMP WAIT_RELEASE
T1:
    JMP MAIN_LOOP           ; трамплин возврата в цикл опроса
TOGGLE_METER:
    LW R3, 1(R0)            ; текущий размер m
    ADDI R7, R0, 3
    BEQ R3, R7, SET_FOUR    ; было 3 -> станет 4
    ADDI R3, R0, 3          ; было 4 -> станет 3
    JMP METER_STORE
SET_FOUR:
    ADDI R3, R0, 4
METER_STORE:
    SW R3, 1(R0)            ; сохранить размер
    SW R0, 0(R0)            ; сбросить счётчик долей
    JMP WAIT_RELEASE
T2:
    JMP T1                  ; второй трамплин (цепочка возврата)
WAIT_RELEASE:
    LW R7, 0(R4)
    BNE R7, R0, WAIT_RELEASE
    JMP CHECK_PLAY
CHECK_PLAY:
    BEQ R2, R0, T1          ; не играем - в цикл опроса
    LW R7, 0(R0)            ; R7 = номер доли b
    ADDI R3, R0, 1
    SW R3, 0(R5)            ; зуммер ВКЛ (каждая доля)
    SLT R3, R7, R3          ; акцент = (b == 0)
    SW R3, 0(R6)            ; светодиод ТОЛЬКО на первой доле
    ADDI R3, R0, 0          ; короткая задержка щелчка
CLICK_LOOP:
    ADDI R3, R3, 1
    ADDI R7, R0, 10
    BNE R3, R7, CLICK_LOOP
    SW R0, 0(R5)            ; зуммер ВЫКЛ
    SW R0, 0(R6)            ; светодиод ВЫКЛ
    LW R7, 0(R0)            ; b
    LW R3, 1(R0)            ; m (размер такта)
    ADDI R7, R7, 1          ; b+1
    SLT R3, R7, R3          ; (b+1 < m)?
    BNE R3, R0, BEAT_KEEP
    ADDI R7, R0, 0          ; такт кончился -> доля 0
BEAT_KEEP:
    SW R7, 0(R0)            ; сохранить счётчик долей
    BPM2TICKS R3, R1        ; аппаратный расчёт периода
WAIT_TICKS:
    ADDI R3, R3, -1
    BNE R3, R0, WAIT_TICKS
    JMP T2
