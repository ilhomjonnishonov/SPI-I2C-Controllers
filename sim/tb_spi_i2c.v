// ============================================================
//  Fayl   : tb_spi_i2c.v -- Testbench
//  Maqsad : SPI EEPROM + I2C Sensor simulyatsiyasi
// ============================================================

`timescale 1ns / 1ps

module tb_spi_i2c ();

    reg  clk, rst;
    wire spi_sclk, spi_mosi, spi_cs_n;
    wire i2c_scl;
    wire [3:0] led;

    // SPI loopback -- MISO = MOSI (oddiy test)
    wire spi_miso;
    assign spi_miso = spi_mosi; // EEPROM simulyatsiyasi

    // I2C SDA bidirectional
    wire i2c_sda;
    reg  sda_pull; // Slave ACK simulyatsiyasi
    assign i2c_sda = sda_pull ? 1'b0 : 1'bz; // ACK = 0

    // UUT
    top_spi_i2c uut (
        .clk      (clk),
        .rst      (rst),
        .spi_sclk (spi_sclk),
        .spi_mosi (spi_mosi),
        .spi_miso (spi_miso),
        .spi_cs_n (spi_cs_n),
        .i2c_scl  (i2c_scl),
        .i2c_sda  (i2c_sda),
        .led      (led)
    );

    // Clok 100 MHz
    initial clk = 0;
    always #5 clk = ~clk;

    // I2C ACK simulyatsiyasi
    // SCL ko'tarilganda SDA ni past tuting (ACK)
    initial sda_pull = 0;
    always @(posedge i2c_scl) begin
        #100 sda_pull = 1; // ACK berish
        #500 sda_pull = 0;
    end

    // Test stsenariyasi
    initial begin
        $dumpfile("tb_spi_i2c.vcd");
        $dumpvars(0, tb_spi_i2c);

        rst = 1;
        #200;
        rst = 0;
        $display("[%0t ns] Reset tugadi -- SPI va I2C boshlanmoqda", $time/1000);

        // SPI tranzaksiyasini kuting
        @(posedge led[3]);
        $display("[%0t ns] SPI WREN tranzaksiyasi tugadi!", $time/1000);
        $display("         spi_cs_n=%b spi_sclk=%b", spi_cs_n, spi_sclk);

        // I2C tranzaksiyasini kuting
        @(posedge led[2]);
        $display("[%0t ns] I2C sensor o'qish tugadi!", $time/1000);
        $display("         led=%b (3=SPI_done, 2=I2C_done, 1=ACK_err, 0=busy)", led);

        #1000;
        $display("=== Test muvaffaqiyatli yakunlandi! ===");
        $finish;
    end

endmodule
