import cocotb
from cocotb.clock import Clock
from cocotb.triggers import Timer
import sys
import termios
import tty
import select

@cocotb.test()
async def test_metronome(dut):

    CLOCK_PERIOD = 6_000_000

    cocotb.start_soon(Clock(dut.clk, CLOCK_PERIOD, unit="ns").start())

    dut.rst.value = 1
    await Timer(200, unit="ns")
    dut.rst.value = 0

    fd = sys.stdin.fileno()
    old_settings = termios.tcgetattr(fd)
    tty.setcbreak(fd)

    print("\n========================================")
    print("      SMART METRONOME INTERACTIVE       ")
    print("========================================")
    print("Управление: [W] +BPM, [S] -BPM, [Пробел] Пуск/Пауза,")
    print("            [M] размер 3/4-4/4, [q] Выход")
    print("----------------------------------------")

    was_beeping = False
    is_playing = False
    bpm_display = 5
    meter_label = "4/4"
    hold_counter = 0
    active_button = 0
    last_tick_sim_time = 0

    try:
        while True:
            # 1. Читаем клавиатуру (неблокирующе)
            if select.select([sys.stdin], [], [], 0)[0]:
                key = sys.stdin.read(1)

                if key in ['q', 'Q', '\x03']:
                    print("\nВыход из симуляции...")
                    break

                if key == ' ':
                    is_playing = not is_playing
                    status = "▶ ПУСК" if is_playing else "⏸ ПАУЗА"
                    print(f"\r[Режим]: {status}                      ")
                    active_button = 4
                    hold_counter = 20000

                elif key in ['w', 'W']:
                    if bpm_display < 30:
                        bpm_display += 5
                    print(f"\r[Скорость]: {bpm_display} BPM (Увеличиваем...)     ")
                    active_button = 1
                    hold_counter = 20000

                elif key in ['s', 'S']:
                    if bpm_display > 5:
                        bpm_display -= 5
                    print(f"\r[Скорость]: {bpm_display} BPM (Уменьшаем...)     ")
                    active_button = 2
                    hold_counter = 20000

                elif key in ['m', 'M']:
                    meter_label = "3/4" if meter_label == "4/4" else "4/4"
                    print(f"\r[Тактовый размер]: {meter_label}     ")
                    active_button = 8
                    hold_counter = 3000

            # 2. Управление удержанием кнопки (не блокирует цикл)
            if hold_counter > 0:
                dut.buttons.value = active_button
                hold_counter -= 1
            else:
                dut.buttons.value = 0

            # 3. Ждем один такт
            await Timer(CLOCK_PERIOD, unit="ns")

            # 4. Проверяем зуммер и акцент первой доли
            try:
                ram_val = int(dut.uut.mem.ram[258].value)   # алиас 0xFF02
                led_val = int(dut.uut.mem.ram[259].value)   # алиас 0xFF03
            except Exception:
                ram_val = 0
                led_val = 0

            if ram_val == 1 and not was_beeping:
                current_sim_time = cocotb.utils.get_sim_time('ns')
                time_diff = current_sim_time - last_tick_sim_time
                last_tick_sim_time = current_sim_time
                accent = " | 💡 акцент 1-й доли" if led_val == 1 else ""
                print(f"\r🔔 ТИК! (BPM: {bpm_display}, {meter_label}){accent} | Интервал: {time_diff} нс      ", flush=True)
                was_beeping = True
            elif ram_val == 0 and was_beeping:
                was_beeping = False

    finally:
        termios.tcsetattr(fd, termios.TCSADRAIN, old_settings)
        print("\nТерминал восстановлен. Тест завершен.")
