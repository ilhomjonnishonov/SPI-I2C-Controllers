# SPI + I2C Controllers — Vivado 2022.2 / Basys3

## What This Project Does
- SPI Master reads/writes to 25LC256 EEPROM memory
- I2C Master reads temperature from TMP102 sensor
- Status LEDs show when each transaction is complete
- Fully tested in Vivado Simulator (no board needed)

## Files
```
src/
    spi_master.v       — SPI Master controller (Mode 0)
    i2c_master.v       — I2C Master controller (100 kHz)
    top_spi_i2c.v      — Top-level integration
constraints/
    Basys3_spi_i2c.xdc — Pin assignments
sim/
    tb_spi_i2c.v       — Testbench with EEPROM + sensor models
```

## Hardware
- Board: Digilent Basys3 (Artix-7 XC7A35T)
- SPI device: 25LC256 EEPROM — connected to PMOD JA
- I2C device: TMP102 temperature sensor — connected to PMOD JB

## LED Status
| LED | Meaning |
|-----|---------|
| LD3 | SPI transaction done |
| LD2 | I2C transaction done |
| LD1 | I2C ACK error |
| LD0 | Busy (SPI or I2C active) |

## How to Run Simulation
1. Open Vivado 2022.2 — Create RTL project for Basys3
2. Add all `.v` files from `src/` and `sim/`
3. Set `tb_spi_i2c` as Top in Simulation Sources
4. Run Simulation → Run Behavioral Simulation
5. In Tcl Console: `run 500us`
6. Check waveform: `spi_cs_n`, `spi_sclk`, `i2c_scl`, `i2c_sda`, `led`

## How to Program Board
1. Add constraint from `constraints/`
2. Set `top_spi_i2c` as Top in Design Sources
3. Run Synthesis → Implementation → Generate Bitstream
4. Open Hardware Manager → Program Device

## Author
Electronics Engineer | PhD in Electronics Engineering
GitHub: github.com/ilhomjonnishonov
