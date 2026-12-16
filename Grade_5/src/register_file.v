// Файл из 8 быстрых регистров (R0-R7), который используется процессором для временного хранения переменных и операндов.
module register_file (
    input  wire        clk,
    input  wire        we,
    input  wire [2:0]  rs1, rs2, rd,
    input  wire [15:0] wd,
    output wire [15:0] rd1, rd2
);
    reg [15:0] regs [0:7];

    // R0 всегда равен 0
    assign rd1 = (rs1 == 3'd0) ? 16'b0 : regs[rs1];
    assign rd2 = (rs2 == 3'd0) ? 16'b0 : regs[rs2];

    always @(posedge clk) begin
        if (we && rd != 3'd0) begin
            regs[rd] <= wd;
        end
    end
endmodule
