`timescale 1ns / 1ps

module tb_metronome;
    reg clk, rst;
    wire halt;
    reg [15:0] buttons = 16'b0;
    wire [15:0] display; // не используется, но нужен для порта

    // Внутренние сигналы MMIO для мониторинга
    wire [15:0] io_buzzer = uut.mem.io_display; // Зуммер висит на том же порту
    // *Примечание: в нашем memory.v дисплей один.
    // Чтобы разделить зуммер и светодиод, мы будем смотреть на младшие биты.

    cpu_core uut (
        .clk(clk), .rst(rst), .halt(halt),
        .io_buttons(buttons), .io_display(display)
    );

    always #5 clk = ~clk;

    // --- МОНИТОР MMIO (Следим за записью в порты) ---
    // Каждый раз, когда процессор пишет в память, мы проверяем адрес
    always @(posedge clk) begin
        if (uut.mem.d_we) begin
            if (uut.mem.d_addr == 16'hFF02) begin
                if (uut.mem.d_wdata == 1) $display("[%0t] 🔔 ТИК! (Зуммер)", $time);
            end
            if (uut.mem.d_addr == 16'hFF03) begin
                if (uut.mem.d_wdata == 1) $display("[%0t] 💡 ВСПЫШКА! (Светодиод)", $time);
            end
        end
    end

    initial begin
        $dumpfile("waveform.vcd");
        $dumpvars(0, tb_metronome);

        clk = 0; rst = 1;
        $readmemb("program.bin", uut.mem.rom);
        // data.bin нам не нужен для метронома, но если его нет, будет ошибка.
        // Создадим пустой файл или закомментируем эту строку:
        // $readmemb("data.bin", uut.mem.ram);

        #20 rst = 0;
        #1000;

        $display("--- СИМУЛЯЦИЯ МЕТРОНОМА ---");
        $display("1. Нажимаем СТАРТ (BPM = 120)");
        buttons = 16'b0100; #500; buttons = 16'b0000; #1000;

        // Ждем несколько тактов
        #50000;

        $display("2. Увеличиваем BPM (нажимаем +)");
        buttons = 16'b0001; #500; buttons = 16'b0000; #1000;

        #50000;

        $display("3. Останавливаем метроном");
        buttons = 16'b0100; #500; buttons = 16'b0000; #1000;

        #5000;
        $display("--- КОНЕЦ СИМУЛЯЦИИ ---");
        $finish;
    end
endmodule
