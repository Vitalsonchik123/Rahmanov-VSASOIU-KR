`timescale 1ns / 1ps

module tb_hardcoded;
    reg clk;
    reg rst;
    wire halt;
    reg [15:0] buttons = 16'b0;
    wire [15:0] display;

    // Подключаем наш процессор
    cpu_core uut (
        .clk(clk), .rst(rst), .halt(halt),
        .io_buttons(buttons), .io_display(display)
    );

    always #5 clk = ~clk;

    // Монитор памяти (следим за адресом 0xFF02, который равен 258)
    always @(posedge clk) begin
        if (uut.mem.d_we) begin
            // Если пишут в зуммер (0xFF02)
            if (uut.mem.d_addr == 16'hFF02) begin
                if (uut.mem.d_wdata == 1)
                    $display("[%0t] 🔔 ТИК! Процессор записал 1 в зуммер", $time);
            end
            // Если пишут в светодиод (0xFF03)
            if (uut.mem.d_addr == 16'hFF03) begin
                if (uut.mem.d_wdata == 1)
                    $display("[%0t] 💡 ВСПЫШКА! Процессор записал 1 в светодиод", $time);
            end
        end
    end

    initial begin
        $dumpfile("waveform_hard.vcd");
        $dumpvars(0, tb_hardcoded);

        clk = 0; rst = 1;
        $readmemb("program.bin", uut.mem.rom);
        $readmemb("data.bin", uut.mem.ram);

        #20 rst = 0;
        #1000; // Ждем инициализации

        $display("--- НАЖИМАЕМ КНОПКУ СТАРТ (бит 2) ---");
        buttons = 16'b0100; // Нажимаем Старт
        #1000;              // Держим 1000 нс
        buttons = 16'b0000; // Отпускаем
        #500;

        $display("--- ЖДЕМ РАБОТУ МЕТРОНОМА ---");
        #50000; // Ждем 50 микросекунд, чтобы увидеть несколько тиков

        $display("--- КОНЕЦ СИМУЛЯЦИИ ---");
        $finish;
    end
endmodule
