###############################################################################
# HDMI Pixel Clock and Sync Signals
set_property PACKAGE_PIN AF13 [get_ports hdmi_clk]
set_property IOSTANDARD LVCMOS18 [get_ports hdmi_clk]

set_property PACKAGE_PIN AE13 [get_ports hdmi_hsync]
set_property IOSTANDARD LVCMOS18 [get_ports hdmi_hsync]

set_property PACKAGE_PIN AH13 [get_ports hdmi_vsync]
set_property IOSTANDARD LVCMOS18 [get_ports hdmi_vsync]

set_property PACKAGE_PIN AE11 [get_ports hdmi_de]
set_property IOSTANDARD LVCMOS18 [get_ports hdmi_de]

###############################################################################
# HDMI RGB Output - 16-bit RGB565: R[4:0], G[5:0], B[4:0]
# Red (bits 15:11)
set_property PACKAGE_PIN AK11 [get_ports {hdmi_d[15]}]
set_property PACKAGE_PIN AP11 [get_ports {hdmi_d[14]}]
set_property PACKAGE_PIN AP13 [get_ports {hdmi_d[13]}]
set_property PACKAGE_PIN AN13 [get_ports {hdmi_d[12]}]
set_property PACKAGE_PIN AN11 [get_ports {hdmi_d[11]}]

# Green (bits 10:5)
set_property PACKAGE_PIN AM11 [get_ports {hdmi_d[10]}]
set_property PACKAGE_PIN AN12 [get_ports {hdmi_d[9]}]
set_property PACKAGE_PIN AM12 [get_ports {hdmi_d[8]}]
set_property PACKAGE_PIN AL12 [get_ports {hdmi_d[7]}]
set_property PACKAGE_PIN AK12 [get_ports {hdmi_d[6]}]
set_property PACKAGE_PIN AL13 [get_ports {hdmi_d[5]}]

# Blue (bits 4:0)
set_property PACKAGE_PIN AK13 [get_ports {hdmi_d[4]}]
set_property PACKAGE_PIN AD11 [get_ports {hdmi_d[3]}]
set_property PACKAGE_PIN AH12 [get_ports {hdmi_d[2]}]
set_property PACKAGE_PIN AG12 [get_ports {hdmi_d[1]}]
set_property PACKAGE_PIN AJ11 [get_ports {hdmi_d[0]}]

# IOSTANDARD for HDMI Data Bus
set_property IOSTANDARD LVCMOS18 [get_ports {hdmi_d[*]}]

###############################################################################
# ADV7511 I²C via U80 I2C Mux (Bank 14, 1.8V)
set_property PACKAGE_PIN J25 [get_ports scl_i2c]
set_property IOSTANDARD LVCMOS18 [get_ports scl_i2c]

set_property PACKAGE_PIN J24 [get_ports sda_i2c]
set_property IOSTANDARD LVCMOS18 [get_ports sda_i2c]

###############################################################################
# Optional: Clock and Reset Inputs
set_property PACKAGE_PIN AK17 [get_ports clk_pixel]
set_property IOSTANDARD LVCMOS18 [get_ports clk_pixel]

set_property PACKAGE_PIN AE8 [get_ports rst]
set_property IOSTANDARD LVCMOS18 [get_ports rst]


# Debug LED (LED0 or nearby on KCU105)
set_property PACKAGE_PIN P21 [get_ports done_led]
set_property IOSTANDARD LVCMOS18 [get_ports done_led]

set_property HD.CLK_SRC BUFGCTRL [get_nets clk_pixel]