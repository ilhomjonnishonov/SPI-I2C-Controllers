// ============================================================
//  Modul  : spi_master.v
//  Maqsad : SPI Master (Mode 0: CPOL=0, CPHA=0)
//  Target : 25LC256 EEPROM yoki boshqa SPI qurilmalar
//  Clok   : 100 MHz kirish, SPI clok = clk_div parametri
// ============================================================

module spi_master #(
    parameter CLK_DIV = 50   // SPI clok = 100MHz / (2*50) = 1 MHz
) (
    input  wire        clk,
    input  wire        rst,
    // Foydalanuvchi interfeysi
    input  wire        start,      // 1 ta impuls -- tranzaksiya boshlash
    input  wire [7:0]  tx_data,    // Yuboriladigan bayt
    output reg  [7:0]  rx_data,    // Qabul qilingan bayt
    output reg         done,       // 1 ta impuls -- tranzaksiya tugadi
    output reg         busy,       // 1 = ish jarayonida
    // SPI portlari
    output reg         sclk,       // SPI clok
    output reg         mosi,       // Master Out Slave In
    input  wire        miso,       // Master In Slave Out
    output reg         cs_n        // Chip Select (active low)
);

    // FSM holatlari
    localparam IDLE     = 3'd0;
    localparam CS_LOW   = 3'd1;  // CS ni past tushirish
    localparam TRANSFER = 3'd2;  // Bit uzatish
    localparam CS_HIGH  = 3'd3;  // CS ni yuqori ko'tarish
    localparam DONE     = 3'd4;  // Tugadi

    reg [2:0]  state;
    reg [7:0]  shift_reg;    // Shift registr
    reg [2:0]  bit_cnt;      // Bit sanagich (0-7)
    reg [7:0]  clk_cnt;      // Clok bo'luvchi sanagich
    reg        clk_edge;     // Rising/Falling edge belgisi

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state     <= IDLE;
            sclk      <= 1'b0;
            mosi      <= 1'b0;
            cs_n      <= 1'b1;
            done      <= 1'b0;
            busy      <= 1'b0;
            rx_data   <= 8'b0;
            shift_reg <= 8'b0;
            bit_cnt   <= 3'd0;
            clk_cnt   <= 8'd0;
            clk_edge  <= 1'b0;
        end
        else begin
            done <= 1'b0; // Default: done impuls emas

            case (state)
                IDLE: begin
                    cs_n  <= 1'b1;
                    sclk  <= 1'b0;
                    busy  <= 1'b0;
                    if (start) begin
                        shift_reg <= tx_data;
                        bit_cnt   <= 3'd7;
                        clk_cnt   <= 8'd0;
                        busy      <= 1'b1;
                        state     <= CS_LOW;
                    end
                end

                CS_LOW: begin
                    cs_n  <= 1'b0;       // CS past -- qurilma faollashadi
                    mosi  <= shift_reg[7]; // MSB birinchi yuboriladi
                    state <= TRANSFER;
                end

                TRANSFER: begin
                    if (clk_cnt == CLK_DIV - 1) begin
                        clk_cnt  <= 8'd0;
                        clk_edge <= ~clk_edge;
                        sclk     <= ~sclk;

                        if (!clk_edge) begin
                            // Rising edge: MISO o'qiladi
                            rx_data <= {rx_data[6:0], miso};
                        end else begin
                            // Falling edge: MOSI yangilanadi
                            if (bit_cnt > 0) begin
                                shift_reg <= {shift_reg[6:0], 1'b0};
                                bit_cnt   <= bit_cnt - 1;
                                mosi      <= shift_reg[6];
                            end else begin
                                state <= CS_HIGH;
                            end
                        end
                    end else begin
                        clk_cnt <= clk_cnt + 1;
                    end
                end

                CS_HIGH: begin
                    sclk  <= 1'b0;
                    cs_n  <= 1'b1;  // CS yuqori -- qurilma o'chadi
                    state <= DONE;
                end

                DONE: begin
                    done  <= 1'b1;  // 1 takt impuls
                    busy  <= 1'b0;
                    state <= IDLE;
                end

                default: state <= IDLE;
            endcase
        end
    end

endmodule
