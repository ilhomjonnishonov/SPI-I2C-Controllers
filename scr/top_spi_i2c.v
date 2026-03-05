// ============================================================
//  Modul  : top_spi_i2c.v -- Top Level
//  Maqsad : SPI EEPROM + I2C Sensor birlashgan boshqaruvchi
// ============================================================

module top_spi_i2c (
    input  wire        clk,        // W5 -- 100 MHz
    input  wire        rst,        // U18 -- BTNC
    // SPI portlari (EEPROM)
    output wire        spi_sclk,
    output wire        spi_mosi,
    input  wire        spi_miso,
    output wire        spi_cs_n,
    // I2C portlari (Sensor)
    output wire        i2c_scl,
    inout  wire        i2c_sda,    // Bidirectional
    // Status LED lari
    output wire [3:0]  led         // LD3:SPI_done, LD2:I2C_done, LD1:ACK_err, LD0:busy
);

    // SPI signallari
    reg        spi_start;
    reg  [7:0] spi_tx;
    wire [7:0] spi_rx;
    wire       spi_done;
    wire       spi_busy;

    // I2C signallari
    reg        i2c_start;
    reg        i2c_rw;
    reg  [6:0] i2c_addr;
    reg  [7:0] i2c_tx;
    wire [7:0] i2c_rx;
    wire       i2c_done;
    wire       i2c_ack_err;
    wire       i2c_busy;
    wire       i2c_scl_out, i2c_sda_out;

    // I2C SDA -- open drain logika
    assign i2c_sda = i2c_sda_out ? 1'bz : 1'b0;
    assign i2c_scl = i2c_scl_out;

    // SPI Master instance
    spi_master #(.CLK_DIV(50)) u_spi (
        .clk    (clk),      .rst   (rst),
        .start  (spi_start),.tx_data(spi_tx),
        .rx_data(spi_rx),   .done  (spi_done),
        .busy   (spi_busy), .sclk  (spi_sclk),
        .mosi   (spi_mosi), .miso  (spi_miso),
        .cs_n   (spi_cs_n)
    );

    // I2C Master instance
    i2c_master #(.CLK_DIV(250)) u_i2c (
        .clk    (clk),       .rst    (rst),
        .start  (i2c_start), .rw     (i2c_rw),
        .addr   (i2c_addr),  .tx_data(i2c_tx),
        .rx_data(i2c_rx),    .done   (i2c_done),
        .ack_err(i2c_ack_err),.busy  (i2c_busy),
        .scl_out(i2c_scl_out),.sda_out(i2c_sda_out),
        .sda_in (i2c_sda)
    );

    // Demo: Reset dan keyin SPI WREN + I2C o'qish
    reg [3:0] demo_state;
    reg [15:0] delay_cnt;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            demo_state <= 4'd0;
            spi_start  <= 1'b0;
            i2c_start  <= 1'b0;
            spi_tx     <= 8'h00;
            i2c_rw     <= 1'b1;
            i2c_addr   <= 7'h48; // TMP102 manzili
            delay_cnt  <= 16'd0;
        end
        else begin
            spi_start <= 1'b0;
            i2c_start <= 1'b0;

            case (demo_state)
                4'd0: begin // SPI WREN yuborish
                    spi_tx    <= 8'h06; // WREN buyrug'i
                    spi_start <= 1'b1;
                    demo_state<= 4'd1;
                end
                4'd1: if (spi_done) demo_state <= 4'd2;
                4'd2: begin // I2C sensor o'qish
                    i2c_rw    <= 1'b1;  // O'qish
                    i2c_start <= 1'b1;
                    demo_state<= 4'd3;
                end
                4'd3: if (i2c_done) demo_state <= 4'd4;
                4'd4: demo_state <= 4'd4; // Tugadi
            endcase
        end
    end

    // Status LED lari
    assign led[3] = spi_done;
    assign led[2] = i2c_done;
    assign led[1] = i2c_ack_err;
    assign led[0] = spi_busy | i2c_busy;

endmodule
