module control_unit (
    input  wire [15:0] instr,
    output reg         reg_we,
    output reg         mem_we,
    output reg  [3:0]  alu_op,
    output reg         alu_src,
    output reg         halt
);
    wire [3:0] opcode = instr[15:12];

    always @(*) begin
        reg_we  = 1'b0; mem_we  = 1'b0; alu_op  = 4'b0000;
        alu_src = 1'b0; halt    = 1'b0;

        case (opcode)
            4'b0001, 4'b0010, 4'b0011, 4'b0100, 4'b0101: begin // ADD, SUB, AND, OR, SLT
                reg_we = 1'b1; alu_op = opcode;
            end
            4'b0110: begin // ADDI
                reg_we  = 1'b1; alu_op  = 4'b0001; alu_src = 1'b1;
            end
            4'b0111: begin // LW
                reg_we = 1'b1; alu_op = 4'b0001; alu_src = 1'b1;
            end
            4'b1000: begin // SW
                mem_we = 1'b1; alu_op = 4'b0001; alu_src = 1'b1;
            end
            4'b1001, 4'b1010: begin // BEQ, BNE
                alu_op = 4'b0010;
            end
            4'b1011: begin // JMP
                // Ничего
            end
            4'b1100: begin // BPM2TICKS (Кастомная)
                reg_we = 1'b1; alu_op = 4'b1100; // Передаем код в АЛУ
            end
            4'b1111: begin // HALT
                halt = 1'b1;
            end
        endcase
    end
endmodule
