START:
    ; 1. Формируем базовый адрес массива (256) в R1
    ADDI R1, R0, -32
    ADD R1, R1, R1      ; -64
    ADD R1, R1, R1      ; -128
    ADD R1, R1, R1      ; -256 (это 0xFF00, но нам нужен +256)
    ; Чтобы получить 256, просто инвертируем знак (но у нас нет NOT).
    ; Проще: загрузим 0 и вычтем -256. Но у нас нет такой команды.
    ; Используем хитрость: загрузим 32 и будем складывать.
    ADDI R1, R0, 32
    ADD R1, R1, R1      ; 64
    ADD R1, R1, R1      ; 128
    ADD R1, R1, R1      ; 256 (R1 = база массива)

    ; 2. Длина массива N = 10
    ADDI R2, R0, 10

    ADDI R3, R0, 0      ; R3 = i (счетчик внешнего цикла)
    ADDI R4, R0, 0      ; R4 = max_freq
    ADDI R5, R0, 0      ; R5 = mode

OUTER:
    BEQ R3, R2, END_OUTER ; Если i == 10, выходим
    ADD R6, R1, R3      ; R6 = адрес array[i]
    LW R6, 0(R6)        ; R6 = array[i] (кандидат)

    ADDI R7, R0, 0      ; R7 = current_freq = 0
    ADDI R8, R0, 0      ; R8 = j = 0

INNER:
    BEQ R8, R2, END_INNER ; Если j == 10, выходим
    ADD R9, R1, R8      ; R9 = адрес array[j]
    LW R9, 0(R9)        ; R9 = array[j]

    BNE R6, R9, SKIP    ; Если кандидат != array[j], пропускаем инкремент
    ADDI R7, R7, 1      ; current_freq++

SKIP:
    ADDI R8, R8, 1      ; j++
    JMP INNER

END_INNER:
    SLT R10, R4, R7     ; R10 = (max_freq < current_freq) ? 1 : 0
    BEQ R10, R0, NEXT_I ; Если 0, пропускаем обновление
    ADD R4, R7, R0      ; max_freq = current_freq
    ADD R5, R6, R0      ; mode = array[i]

NEXT_I:
    ADDI R3, R3, 1      ; i++
    JMP OUTER

END_OUTER:
    ; Сохраняем результат по адресу 288 (256 + 32)
    ; R1 уже равен 256
    ADDI R7, R0, 32     ; R7 = 32
    ADD R6, R1, R7      ; R6 = 288
    SW R5, 0(R6)        ; Записываем моду по адресу 288
    HALT
