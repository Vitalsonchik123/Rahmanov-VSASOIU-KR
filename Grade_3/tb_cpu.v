`timescale 1ns / 1ps
module tb_cpu;
    reg clk, rst;
    wire halt;

    cpu_core uut (.clk(clk), .rst(rst), .halt(halt));
    always #5 clk = ~clk;

    initial begin
        $dumpfile("waveform.vcd");
        $dumpvars(0, tb_cpu);
        clk = 0; rst = 1;
        $readmemb("program.bin", uut.mem.rom);
        $readmemb("data.bin", uut.mem.ram);
        #20 rst = 0;

        wait(halt == 1'b1);
        #10;
        $display("Result (Mode): %d", uut.mem.ram[288]);
        $finish;
    end

    initial begin
        #5000000;
        $display("TIMEOUT!");
        $finish;
    end
endmodule
