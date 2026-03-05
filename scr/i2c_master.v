// ============================================================
//  Modul  : i2c_master.v
//  Maqsad : I2C Master kontrolleri
//  Target : TMP102 temperatura sensori (manzil 0x48)
//  Tezlik : Standard mode 100 kHz
// ============================================================

module i2c_master #(
    parameter CLK_DIV = 250  // 100MHz / (4*250) = 100 kHz
) (
    input  wire        clk,
    input  wire        rst,
    // Foydalanuvchi interfeysi
    input  wire        start,       // Tranzaksiya boshlash
    input  wire        rw,          // 0=yozish, 1=o'qish
    input  wire [6:0]  addr,        // Qurilma manzili (7-bit)
    input  wire [7:0]  tx_data,     // Yuboriladigan ma'lumot
    output reg  [7:0]  rx_data,     // Qabul qilingan ma'lumot
    output reg         done,        // Tranzaksiya tugadi
    output reg         ack_err,     // ACK xatosi
    output reg         busy,        // Ish jarayonida
    // I2C portlari (open-drain taqlid)
    output reg         scl_out,     // SCL chiqish
    output reg         sda_out,     // SDA chiqish
    input  wire        sda_in       // SDA kirish (ACK o'qish uchun)
);

    // FSM holatlari
    localparam IDLE      = 4'd0;
    localparam START_C   = 4'd1;   // START holati
    localparam ADDR      = 4'd2;   // Manzil yuborish
    localparam ADDR_ACK  = 4'd3;   // Manzil ACK kutish
    localparam DATA_WR   = 4'd4;   // Ma'lumot yozish
    localparam DATA_RD   = 4'd5;   // Ma'lumot o'qish
    localparam DATA_ACK  = 4'd6;   // Ma'lumot ACK
    localparam STOP_C    = 4'd7;   // STOP holati
    localparam DONE_C    = 4'd8;   // Tugadi

    reg [3:0]  state;
    reg [7:0]  shift_reg;
    reg [3:0]  bit_cnt;
    reg [8:0]  clk_cnt;
    reg [1:0]  phase;      // 0=SDA o'rnat, 1=SCL high, 2=SCL low, 3=gap

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state    <= IDLE;
            scl_out  <= 1'b1;
            sda_out  <= 1'b1;
            done     <= 1'b0;
            ack_err  <= 1'b0;
            busy     <= 1'b0;
            rx_data  <= 8'b0;
            clk_cnt  <= 9'd0;
            phase    <= 2'd0;
        end
        else begin
            done <= 1'b0;

            // Clok bo'luvchi
            if (clk_cnt < CLK_DIV - 1) begin
                clk_cnt <= clk_cnt + 1;
            end else begin
                clk_cnt <= 9'd0;
                phase   <= phase + 1;

                case (state)
                    IDLE: begin
                        scl_out <= 1'b1;
                        sda_out <= 1'b1;
                        busy    <= 1'b0;
                        if (start) begin
                            busy      <= 1'b1;
                            state     <= START_C;
                            phase     <= 2'd0;
                        end
                    end

                    START_C: begin
                        case (phase)
                            2'd0: begin sda_out<=1'b1; scl_out<=1'b1; end
                            2'd1: begin sda_out<=1'b0; end  // SDA 1->0
                            2'd2: begin scl_out<=1'b0; end  // SCL past
                            2'd3: begin
                                shift_reg <= {addr, rw};
                                bit_cnt   <= 4'd7;
                                state     <= ADDR;
                            end
                        endcase
                    end

                    ADDR: begin
                        case (phase)
                            2'd0: sda_out <= shift_reg[7];
                            2'd1: scl_out <= 1'b1;
                            2'd2: scl_out <= 1'b0;
                            2'd3: begin
                                if (bit_cnt > 0) begin
                                    shift_reg <= {shift_reg[6:0],1'b0};
                                    bit_cnt   <= bit_cnt - 1;
                                end else begin
                                    state <= ADDR_ACK;
                                end
                            end
                        endcase
                    end

                    ADDR_ACK: begin
                        case (phase)
                            2'd0: sda_out <= 1'b1;  // SDA release
                            2'd1: begin scl_out<=1'b1; ack_err<=(sda_in==1'b1); end
                            2'd2: scl_out <= 1'b0;
                            2'd3: begin
                                if (rw == 1'b0) begin
                                    shift_reg <= tx_data;
                                    bit_cnt   <= 4'd7;
                                    state     <= DATA_WR;
                                end else begin
                                    bit_cnt   <= 4'd7;
                                    state     <= DATA_RD;
                                end
                            end
                        endcase
                    end

                    DATA_WR: begin
                        case (phase)
                            2'd0: sda_out <= shift_reg[7];
                            2'd1: scl_out <= 1'b1;
                            2'd2: scl_out <= 1'b0;
                            2'd3: begin
                                if (bit_cnt > 0) begin
                                    shift_reg <= {shift_reg[6:0],1'b0};
                                    bit_cnt   <= bit_cnt - 1;
                                end else state <= DATA_ACK;
                            end
                        endcase
                    end

                    DATA_RD: begin
                        case (phase)
                            2'd0: sda_out <= 1'b1;  // SDA release
                            2'd1: begin
                                scl_out <= 1'b1;
                                rx_data <= {rx_data[6:0], sda_in};
                            end
                            2'd2: scl_out <= 1'b0;
                            2'd3: begin
                                if (bit_cnt > 0) bit_cnt <= bit_cnt - 1;
                                else state <= DATA_ACK;
                            end
                        endcase
                    end

                    DATA_ACK: begin
                        case (phase)
                            2'd0: sda_out <= (rw ? 1'b1 : 1'b1); // NACK for read
                            2'd1: scl_out <= 1'b1;
                            2'd2: scl_out <= 1'b0;
                            2'd3: state   <= STOP_C;
                        endcase
                    end

                    STOP_C: begin
                        case (phase)
                            2'd0: sda_out <= 1'b0;
                            2'd1: scl_out <= 1'b1;
                            2'd2: sda_out <= 1'b1;  // SDA 0->1 = STOP
                            2'd3: state   <= DONE_C;
                        endcase
                    end

                    DONE_C: begin
                        done  <= 1'b1;
                        busy  <= 1'b0;
                        state <= IDLE;
                    end

                    default: state <= IDLE;
                endcase
            end
        end
    end

endmodule
