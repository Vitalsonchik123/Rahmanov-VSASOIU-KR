module cpu_core (
    input  wire clk,
    input  wire rst,
    output wire halt,

    // --- НОВЫЕ ПОРТЫ ДЛЯ MMIO ---
    input  wire [15:0] io_buttons,
    output wire [15:0] io_display
);
    reg  [15:0] pc;
    wire [15:0] instr, alu_result, reg_rd1, reg_rd2, d_rdata, imm_ext;
    wire        reg_we, mem_we, alu_src, halt_sig;
    wire [3:0]  alu_op;
    wire        alu_zero;
    wire [15:0] alu_b, next_pc;
    wire [15:0] wdata_to_reg;

    wire [3:0] opcode = instr[15:12];
    wire [5:0] imm6 = instr[5:0];
    assign imm_ext = {{10{imm6[5]}}, imm6};

    // Логика декодирования регистров
    wire is_r_type = (opcode >= 4'b0001 && opcode <= 4'b0101) || (opcode == 4'b1100);
    wire is_i_type = (opcode == 4'b0110 || opcode == 4'b0111);

    wire [2:0] rs1_addr = (is_r_type || is_i_type) ? instr[8:6] : instr[11:9];
    wire [2:0] rs2_addr = is_r_type ? instr[5:3] : instr[8:6];
    wire [2:0] rd_addr  = instr[11:9];

    assign alu_b = alu_src ? imm_ext : reg_rd2;
    assign wdata_to_reg = (opcode == 4'b0111) ? d_rdata : alu_result;

    // Логика ветвления
    wire branch_taken = (opcode == 4'b1001 && alu_zero) || // BEQ
                        (opcode == 4'b1010 && !alu_zero) || // BNE
                        (opcode == 4'b1011); // JMP

    assign next_pc = branch_taken ? (pc + 16'd1 + imm_ext) : (pc + 16'd1);

    // Инстанцирование памяти с MMIO
    memory mem (
        .clk(clk),
        .i_addr(pc), .i_rdata(instr),
        .d_addr(alu_result), .d_wdata(reg_rd2), .d_we(mem_we), .d_rdata(d_rdata),
        .io_buttons(io_buttons),     // Подключаем кнопки
        .io_display(io_display)      // Подключаем дисплей
    );

    register_file regs (
        .clk(clk), .we(reg_we), .rs1(rs1_addr), .rs2(rs2_addr), .rd(rd_addr),
        .wd(wdata_to_reg), .rd1(reg_rd1), .rd2(reg_rd2)
    );

    alu alu_inst (
        .a(reg_rd1), .b(alu_b), .alu_op(alu_op), .result(alu_result), .zero(alu_zero)
    );

    control_unit cu (
        .instr(instr), .reg_we(reg_we), .mem_we(mem_we), .alu_op(alu_op),
        .alu_src(alu_src), .halt(halt_sig)
    );
    assign halt = halt_sig;

    always @(posedge clk or posedge rst) begin
        if (rst) pc <= 16'b0;
        else if (!halt) pc <= next_pc;
    end
endmodule
