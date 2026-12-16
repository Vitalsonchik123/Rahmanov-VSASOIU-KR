`timescale 1ns / 1ps
module tb_check_all;
    reg clk, rst;
    wire halt;
    reg [15:0] buttons = 16'b0;
    wire [15:0] display;

    cpu_core uut (.clk(clk), .rst(rst), .halt(halt), .io_buttons(buttons), .io_display(display));
    always #5 clk = ~clk;

    integer i; // Для диагностики

    initial begin
        $dumpfile("waveform.vcd");
        $dumpvars(0, tb_check_all);
        clk = 0; rst = 1;
        $readmemb("program.bin", uut.mem.rom);
        $readmemb("data.bin", uut.mem.ram);

        #20 rst = 0;

        // Ждем, пока процессор не остановится (HALT) или не пройдет таймаут
        #3000000;

        $display("--- ДИАГНОСТИКА ---");
        $display("Сигнал HALT: %b", halt);
        $display("Значение в памяти по адресу 288 (0x0120): %d", uut.mem.ram[288]);
        $display("Значение на дисплее: %d", display);
        $display("-------------------");

        $finish;
    end
endmodule
