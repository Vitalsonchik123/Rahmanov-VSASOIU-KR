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
    print("Управление: [W] +BPM, [S] -BPM, [Пробел] Пуск/Пауза, [q] Выход")
    print("----------------------------------------")

    was_beeping = False
    is_playing = False
    bpm_display = 5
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
                    hold_counter = 20000 # Держим 2 мс симуляционного времени

                elif key in ['w', 'W']:
                    if bpm_display < 30: # Ограничитель сверху
                        bpm_display += 5
                    print(f"\r[Скорость]: {bpm_display} BPM (Увеличиваем...)     ")
                    active_button = 1
                    hold_counter = 20000

                elif key in ['s', 'S']:
                    if bpm_display > 5:  # Ограничитель снизу
                        bpm_display -= 5
                    print(f"\r[Скорость]: {bpm_display} BPM (Уменьшаем...)       ")
                    active_button = 2
                    hold_counter = 20000

            # 2. Управление удержанием кнопки (не блокирует цикл)
            if hold_counter > 0:
                dut.buttons.value = active_button
                hold_counter -= 1
            else:
                dut.buttons.value = 0

            # 3. Ждем один такт
            await Timer(CLOCK_PERIOD, unit="ns")

            # 4. Проверяем зуммер
            try:
                ram_val = int(dut.uut.mem.ram[258].value)
            except Exception:
                ram_val = 0

            if ram_val == 1 and not was_beeping:
                # Считаем время между тиками
                current_sim_time = cocotb.utils.get_sim_time('ns')
                time_diff = current_sim_time - last_tick_sim_time
                last_tick_sim_time = current_sim_time

                print(f"\r🔔 ТИК! (BPM: {bpm_display}) | Интервал: {time_diff} нс      ", flush=True)
                was_beeping = True
            elif ram_val == 0 and was_beeping:
                was_beeping = False

    finally:
        termios.tcsetattr(fd, termios.TCSADRAIN, old_settings)
        print("\nТерминал восстановлен. Тест завершен.")
