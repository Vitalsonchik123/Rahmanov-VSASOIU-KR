`timescale 1ns / 1ps
module tb_cpu;
    reg clk, rst;
    wire halt;
    reg [15:0] buttons = 16'b0;
    wire [15:0] display;

    // --- ОБЪЯВЛЯЕМ ПЕРЕМЕННЫЕ ЗДЕСЬ (НА УРОВНЕ МОДУЛЯ) ---
    integer raw_value;
    integer tens, units;

    cpu_core uut (.clk(clk), .rst(rst), .halt(halt), .io_buttons(buttons), .io_display(display));
    always #5 clk = ~clk;

    initial begin
        $dumpfile("waveform.vcd");
        $dumpvars(0, tb_cpu);
        clk = 0; rst = 1;
        $readmemb("program.bin", uut.mem.rom);
        $readmemb("data.bin", uut.mem.ram);
        #20 rst = 0;

        #1000;
        $display("Стартовое значение на дисплее: %d", display);

        $display("Нажимаем +1...");
        buttons = 16'b0001; #5000; buttons = 16'b0000; #2000;

        $display("Нажимаем +1...");
        buttons = 16'b0001; #5000; buttons = 16'b0000; #2000;

        $display("Нажимаем -1...");
        buttons = 16'b0010; #5000; buttons = 16'b0000; #2000;

        // --- ЭМУЛЯЦИЯ ДИСПЛЕЙНОГО КОНТРОЛЛЕРА (BIN -> BCD) ---
        raw_value = display;
        tens = raw_value / 10;
        units = raw_value % 10;

        $display("---------------------------------");
        $display("Сырое значение из процессора: %d", raw_value);
        $display("Дисплей (BCD): %0d%0d", tens, units);
        $display("---------------------------------");

        $finish;
    end
endmodule
