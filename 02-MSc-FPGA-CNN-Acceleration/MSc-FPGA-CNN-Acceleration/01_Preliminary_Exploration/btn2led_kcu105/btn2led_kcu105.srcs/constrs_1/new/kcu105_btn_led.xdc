## === Pushbuttons: btn[3:0] ===
## Directional pushbuttons (active-high)

set_property PACKAGE_PIN AD10 [get_ports {btn[0]}]  ; # SW_N  (SW10.3)
set_property PACKAGE_PIN AE8  [get_ports {btn[1]}]  ; # SW_E  (SW9.3)
set_property PACKAGE_PIN AF9  [get_ports {btn[2]}]  ; # SW_W  (SW6.3)
set_property PACKAGE_PIN AF8  [get_ports {btn[3]}]  ; # SW_S  (SW8.3)
set_property IOSTANDARD LVCMOS18 [get_ports {btn[*]}]

## === LEDs: led[3:0] ===
## User LEDs (active-high)

set_property PACKAGE_PIN AP8  [get_ports {led[0]}]  ; # DS7
set_property PACKAGE_PIN H23  [get_ports {led[1]}]  ; # DS6
set_property PACKAGE_PIN P20  [get_ports {led[2]}]  ; # DS8
set_property PACKAGE_PIN P21  [get_ports {led[3]}]  ; # DS9
set_property IOSTANDARD LVCMOS18 [get_ports {led[*]}]
