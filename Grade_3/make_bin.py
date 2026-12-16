def r(op, rd, rs1, rs2):
    return (op << 12) | (rd << 9) | (rs1 << 6) | (rs2 << 3)

def i(op, rd, rs1, imm):
    return (op << 12) | (rd << 9) | (rs1 << 6) | (imm & 0x3F)

def beq(rs1, rs2, imm):
    return (0b1001 << 12) | (rs1 << 9) | (rs2 << 6) | (imm & 0x3F)

def bne(rs1, rs2, imm):
    return (0b1010 << 12) | (rs1 << 9) | (rs2 << 6) | (imm & 0x3F)

def sw(rs1, rs2, imm):
    return (0b1000 << 12) | (rs1 << 9) | (rs2 << 6) | (imm & 0x3F)

def jmp(imm):
    return (0b1011 << 12) | (imm & 0x3F)

program = []
# Настройка (используем R1, R2)
program.append(i(0b0111, 1, 0, 0))  # LW R1, 0(R0) -> базовый адрес массива
program.append(i(0b0111, 2, 0, 1))  # LW R2, 1(R0) -> длина массива
program.append(i(0b0110, 3, 0, 0))  # ADDI R3, R0, 0 -> счётчик i = 0

# Внешний цикл OUTER (PC=3)
program.append(beq(3, 2, 21))       # 3: BEQ R3, R2, 21 (если i==10 -> PC=24)
program.append(r(0b0001, 6, 1, 3))  # 4: ADD R6, R1, R3 (адрес array[i])
program.append(i(0b0111, 6, 6, 0))  # 5: LW R6, 0(R6) (R6 = array[i])
program.append(i(0b0110, 5, 0, 0))  # 6: ADDI R5, R0, 0 -> current_freq = 0
program.append(i(0b0110, 4, 0, 0))  # 7: ADDI R4, R0, 0 -> j = 0

# Внутренний цикл INNER (PC=8)
program.append(beq(4, 2, 7))        # 8: BEQ R4, R2, 7 (если j==10 -> PC=15)
program.append(r(0b0001, 7, 1, 4))  # 9: ADD R7, R1, R4 (адрес array[j])
program.append(i(0b0111, 7, 7, 0))  # 10: LW R7, 0(R7) (R7 = array[j])
program.append(bne(6, 7, 2))        # 11: BNE R6, R7, 2 (если не равны -> PC=13) [ИСПРАВЛЕНО]
program.append(i(0b0110, 5, 5, 1))  # 12: ADDI R5, R5, 1 (current_freq++)
program.append(i(0b0110, 4, 4, 1))  # 13: ADDI R4, R4, 1 (j++)
program.append(jmp(-6))             # 14: JMP -6 (на PC=8)

# Выход из внутреннего цикла (PC=15)
program.append(i(0b0111, 7, 0, 3))  # 15: LW R7, 3(R0) (R7 = max_freq из памяти)
program.append(r(0b0101, 6, 7, 5))  # 16: SLT R6, R7, R5 (если max_freq < current_freq, R6=1)
program.append(beq(6, 0, 5))        # 17: BEQ R6, R0, 5 (если R6==0 -> PC=22) [ИСПРАВЛЕНО]
program.append(sw(0, 5, 3))         # 18: SW R0, R5, 3 (сохраняем новый max_freq)
program.append(r(0b0001, 6, 1, 3))  # 19: ADD R6, R1, R3 (снова адрес array[i])
program.append(i(0b0111, 6, 6, 0))  # 20: LW R6, 0(R6) (снова читаем array[i])
program.append(sw(0, 6, 4))         # 21: SW R0, R6, 4 (сохраняем mode в память)

# Конец внешнего цикла (PC=22)
program.append(i(0b0110, 3, 3, 1))  # 22: ADDI R3, R3, 1 (i++)
program.append(jmp(-20))            # 23: JMP -20 (на PC=3)

# Выход из программы (PC=24)
program.append(i(0b0111, 1, 0, 0))  # 24: LW R1, 0(R0) (База 256)
program.append(i(0b0111, 7, 0, 2))  # 25: LW R7, 2(R0) (Смещение 32)
program.append(r(0b0001, 1, 1, 7))  # 26: ADD R1, R1, R7 (R1 = 288)
program.append(i(0b0111, 7, 0, 4))  # 27: LW R7, 4(R0) (Загружаем найденную моду)
program.append(sw(1, 7, 0))         # 28: SW R1, R7, 0 (Записываем моду по адресу 288)
program.append(0xF000)              # 29: HALT

# Запись программы
with open("program.bin", "w") as f:
    for inst in program:
        f.write(f"{inst:016b}\n")
    for _ in range(256 - len(program)):
        f.write("0000000000000000\n")

# Запись данных
data = [256, 10, 32, 0, 0] + [0]*251 # Второе число - кол-во чисел в массиве
data += [4, 7, 7, 7, 7, 4, 4, 4, 4, 7] # Массив
data += [0]*(512 - len(data)) # Остаток
with open("data.bin", "w") as f:
    for val in data:
        f.write(f"{val:016b}\n")

print("Файлы успешно перегенерированы")
