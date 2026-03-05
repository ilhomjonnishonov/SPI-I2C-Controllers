## ============================================================
##  Fayl  : Basys3_spi_i2c.xdc
##  Board : Digilent Basys3 (Artix-7 XC7A35T)
## ============================================================

## CLOK
set_property PACKAGE_PIN W5       [get_ports clk]
set_property IOSTANDARD  LVCMOS33 [get_ports clk]
create_clock -add -name sys_clk_pin -period 10.00 [get_ports clk]

## RESET (BTNC)
set_property PACKAGE_PIN U18      [get_ports rst]
set_property IOSTANDARD  LVCMOS33 [get_ports rst]

## SPI -- PMOD JA portiga ulanadi
set_property PACKAGE_PIN J1       [get_ports spi_cs_n]
set_property IOSTANDARD  LVCMOS33 [get_ports spi_cs_n]

set_property PACKAGE_PIN L2       [get_ports spi_mosi]
set_property IOSTANDARD  LVCMOS33 [get_ports spi_mosi]

set_property PACKAGE_PIN J2       [get_ports spi_miso]
set_property IOSTANDARD  LVCMOS33 [get_ports spi_miso]

set_property PACKAGE_PIN G2       [get_ports spi_sclk]
set_property IOSTANDARD  LVCMOS33 [get_ports spi_sclk]

## I2C -- PMOD JB portiga ulanadi
set_property PACKAGE_PIN A14      [get_ports i2c_scl]
set_property IOSTANDARD  LVCMOS33 [get_ports i2c_scl]

set_property PACKAGE_PIN A16      [get_ports i2c_sda]
set_property IOSTANDARD  LVCMOS33 [get_ports i2c_sda]

## STATUS LED lari
set_property PACKAGE_PIN U16      [get_ports {led[0]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {led[0]}]

set_property PACKAGE_PIN E19      [get_ports {led[1]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {led[1]}]

set_property PACKAGE_PIN U19      [get_ports {led[2]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {led[2]}]

set_property PACKAGE_PIN V19      [get_ports {led[3]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {led[3]}]

set_property CFGBVS         VCCO  [current_design]
set_property CONFIG_VOLTAGE 3.3   [current_design]
