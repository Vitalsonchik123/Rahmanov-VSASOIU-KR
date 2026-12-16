module memory (
    input  wire        clk,
    input  wire [15:0] i_addr,   // Адрес команды
    output reg  [15:0] i_rdata,  // Данные команды
    input  wire [15:0] d_addr,   // Адрес данных (от АЛУ)
    input  wire [15:0] d_wdata,  // Данные для записи
    input  wire        d_we,     // Разрешение записи
    output reg  [15:0] d_rdata,  // Прочитанные данные

    // ПОРТЫ ДЛЯ MMIO (на 4)
    input  wire [15:0] io_buttons, // Вход: состояние кнопок
    output reg  [15:0] io_display  // Выход: данные на дисплей
);
    reg [15:0] rom [0:255]; // 256 слов для команд
    reg [15:0] ram [0:511]; // 512 слов для данных

    // Чтение команды (всегда из ROM)
    always @(*) begin
        i_rdata = rom[i_addr[7:0]];
    end

    // Логика записи (RAM или MMIO)
    always @(posedge clk) begin
        if (d_we) begin
            if (d_addr == 16'hFF01) begin
                io_display <= d_wdata; // Пишем в дисплей
            end else begin
                ram[d_addr[8:0]] <= d_wdata; // Пишем в RAM
            end
        end
    end

    // Логика чтения (RAM или MMIO)
    always @(*) begin
        if (d_addr == 16'hFF00) begin
            d_rdata = io_buttons; // Читаем кнопки
        end else if (d_addr == 16'hFF01) begin
            d_rdata = io_display; // Читаем дисплей (если нужно)
        end else begin
            d_rdata = ram[d_addr[8:0]]; // Читаем RAM
        end
    end
endmodule
