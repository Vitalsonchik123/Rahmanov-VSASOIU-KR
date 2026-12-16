module alu (
    input  wire [15:0] a,
    input  wire [15:0] b,
    input  wire [3:0]  alu_op,
    output reg  [15:0] result,
    output wire        zero
);
    assign zero = (result == 16'b0);

    always @(*) begin
        case (alu_op)
            4'b0001: result = a + b;        // ADD
            4'b0010: result = a - b;        // SUB
            4'b0011: result = a & b;        // AND
            4'b0100: result = a | b;        // OR
            4'b0101: result = (a < b) ? 16'd1 : 16'd0; // SLT

            // --- КАСТОМНАЯ ИНСТРУКЦИЯ: BPM2TICKS ---
            // Аппаратное деление 600000 / BPM (b). Если b == 0, результат 0.
            4'b1100: result = (a == 16'd0) ? 16'd0 : (16'd600000 / a);

            default: result = 16'b0;
        endcase
    end
endmodule
