`timescale 1ns / 1ps
module metronome_top (
    input  wire clk,
    input  wire rst,
    input  wire [15:0] buttons,
    output wire [15:0] display
);
    cpu_core uut (
        .clk(clk), .rst(rst), .halt(),
        .io_buttons(buttons), .io_display(display)
    );

    // Загружаем прошивку и данные
    initial begin
        $readmemb("program.bin", uut.mem.rom);
        $readmemb("data.bin", uut.mem.ram);
    end
endmodule
