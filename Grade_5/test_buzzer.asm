START:
    ; Загружаем адрес 0xFF00 в R1
    ADDI R1, R0, -32
    ADD R1, R1, R1
    ADD R1, R1, R1
    ADD R1, R1, R1      ; R1 = 0xFF00

    ; Добавляем 2, чтобы получить 0xFF02 (зуммер)
    ADDI R2, R0, 2
    ADD R1, R1, R2      ; R1 = 0xFF02

    ; Включаем зуммер
    ADDI R3, R0, 1
    SW R3, 0(R1)        ; Пишем 1 в 0xFF02

    HALT
