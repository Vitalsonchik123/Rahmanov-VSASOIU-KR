`timescale 1ns / 1ps
module tb_cpu;
    reg clk, rst;
    wire halt;
    reg [15:0] buttons = 16'b0;
    wire [15:0] display;

    // имитируем нажатие пользователя
    // code: 1 = «+1» (бит 0), 2 = «−1» (бит 1)
    task press;
        input integer code;
        begin
            if (code == 1) begin
                buttons = 16'b0001;
                $display("Нажимаем +1...");
            end else begin
                buttons = 16'b0010;
                $display("Нажимаем -1...");
            end
            #5000;                       // удержание (500 тактов)
            buttons = 16'b0000;          // отпускание
            #2000;                       // пауза для WAIT_RELEASE
            $display("Дисплей (BCD): %0d%0d", display/16, display%16);
        end
    endtask

    task press_plus;  begin press(1); end endtask
    task press_minus; begin press(2); end endtask

    cpu_core uut (
        .clk(clk),
        .rst(rst),
        .halt(halt),
        .io_buttons(buttons),
        .io_display(display)
    );
    always #5 clk = ~clk;

    initial begin
        $dumpfile("waveform.vcd");
        $dumpvars(0, tb_cpu);
        clk = 0; rst = 1;
        $readmemb("program.bin", uut.mem.rom);
        $readmemb("data.bin",    uut.mem.ram);
        #20 rst = 0;

        #1000;
        $display("");
        $display("Стартовое значение на дисплее: %0d%0d", display/16, display%16);
        $display("");

        // тест
        press_plus; // 00 → 01
        press_plus; // 01 → 02
        press_minus; // 02 → 01
        press_minus; // 01 → 00
        press_minus; // 00 → 99  (перенос вниз)
        press_plus; // 99 → 00  (перенос вверх)

        $display("");
        $display("Сырое значение из процессора (упакованный BCD): %d", display);
        $display("Дисплей (BCD): %0d%0d", display/16, display%16);
        $display("");
        $finish;
    end
endmodule
