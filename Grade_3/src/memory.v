module memory (
    input  wire        clk,
    input  wire [15:0] i_addr,
    output reg  [15:0] i_rdata,
    input  wire [15:0] d_addr,
    input  wire [15:0] d_wdata,
    input  wire        d_we,
    output reg  [15:0] d_rdata
);
    reg [15:0] rom [0:255];
    reg [15:0] ram [0:511];

    always @(*) i_rdata = rom[i_addr[7:0]];

    always @(posedge clk) begin
        if (d_we) ram[d_addr[8:0]] <= d_wdata;
    end

    always @(*) begin
        d_rdata = ram[d_addr[8:0]];
    end
endmodule
