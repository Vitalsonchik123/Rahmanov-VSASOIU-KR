import sys
import re

# Словарь кодов операций
OPCODES = {
    'ADD': 0b0001, 'SUB': 0b0010, 'AND': 0b0011, 'OR': 0b0100, 'SLT': 0b0101,
    'ADDI': 0b0110, 'LW': 0b0111, 'SW': 0b1000, 'BEQ': 0b1001, 'BNE': 0b1010,
    'JMP': 0b1011, 'BPM2TICKS': 0b1100, 'HALT': 0b1111
}

def parse_reg(reg_str):
    return int(reg_str.strip().upper().replace('R', ''))

def assemble(input_file, output_file):
    with open(input_file, 'r') as f:
        lines = f.readlines()

    machine_code = []
    labels = {}

    # --- ПЕРВЫЙ ПРОХОД: Поиск меток ---
    pc = 0
    for line in lines:
        line = line.split(';')[0].strip() # Убираем комментарии
        if not line: continue

        # Если строка заканчивается на ':', это метка
        if line.endswith(':'):
            labels[line[:-1].strip()] = pc
            continue
        pc += 1

    # --- ВТОРОЙ ПРОХОД: Генерация кода ---
    pc = 0
    for line in lines:
        line = line.split(';')[0].strip()
        if not line or line.endswith(':'): continue

        # Заменяем запятые на пробелы и разбиваем на части
        parts = re.split(r'[ ,]+', line)
        op = parts[0].upper()

        if op not in OPCODES:
            print(f"Ошибка: Неизвестная команда '{op}'")
            sys.exit(1)

        opcode = OPCODES[op]
        instr = 0

        try:
            if op in ['ADD', 'SUB', 'AND', 'OR', 'SLT']:
                rd, rs1, rs2 = parse_reg(parts[1]), parse_reg(parts[2]), parse_reg(parts[3])
                instr = (opcode << 12) | (rd << 9) | (rs1 << 6) | (rs2 << 3)

            elif op == 'BPM2TICKS':
                # Формат: BPM2TICKS Rd, Rs (делим 6000 на значение из Rs)
                rd = parse_reg(parts[1])
                rs1 = parse_reg(parts[2])
                # Используем R-формат, но rs2 нам не нужен
                instr = (opcode << 12) | (rd << 9) | (rs1 << 6) | (0 << 3)

            elif op == 'ADDI':
                rd, rs1 = parse_reg(parts[1]), parse_reg(parts[2])
                imm = int(parts[3])
                instr = (opcode << 12) | (rd << 9) | (rs1 << 6) | (imm & 0x3F)

            elif op == 'LW':
                rd = parse_reg(parts[1])
                match = re.match(r'(-?\d+)\((R\d+)\)', parts[2])
                if not match: raise ValueError("Формат: LW R1, 0(R2)")
                imm, rs1 = int(match.group(1)), parse_reg(match.group(2))
                instr = (opcode << 12) | (rd << 9) | (rs1 << 6) | (imm & 0x3F)

            elif op == 'SW':
                rs2 = parse_reg(parts[1])
                match = re.match(r'(-?\d+)\((R\d+)\)', parts[2])
                if not match: raise ValueError("Формат: SW R1, 0(R2)")
                imm, rs1 = int(match.group(1)), parse_reg(match.group(2))
                instr = (opcode << 12) | (rs1 << 9) | (rs2 << 6) | (imm & 0x3F)

            elif op in ['BEQ', 'BNE']:
                rs1, rs2 = parse_reg(parts[1]), parse_reg(parts[2])
                label = parts[3]
                # Если это метка, считаем смещение
                if label in labels:
                    offset = labels[label] - (pc + 1)
                else:
                    offset = int(label) # Если это просто число
                instr = (opcode << 12) | (rs1 << 9) | (rs2 << 6) | (offset & 0x3F)

            elif op == 'JMP':
                label = parts[1]
                if label in labels:
                    offset = labels[label] - (pc + 1)
                else:
                    offset = int(label)
                instr = (opcode << 12) | (offset & 0x3F)

            elif op == 'HALT':
                instr = 0xF000

            machine_code.append(instr)
            pc += 1

        except Exception as e:
            print(f"Ошибка в строке: '{line}'. {e}")
            sys.exit(1)

    # Запись в файл
    with open(output_file, 'w') as f:
        for inst in machine_code:
            f.write(f"{inst:016b}\n")
        for _ in range(256 - len(machine_code)):
            f.write("0000000000000000\n")

    print(f"Успешно скомпилировано в {output_file}. Инструкций: {len(machine_code)}")

if __name__ == "__main__":
    if len(sys.argv) != 3:
        print("Использование: python3 assembler.py input.asm output.bin")
    else:
        assemble(sys.argv[1], sys.argv[2])
