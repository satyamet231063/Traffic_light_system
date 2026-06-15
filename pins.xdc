## Traffic Light Controller — Nexys A7 Constraints | Satyam Dubey

## CLOCK 100 MHz
set_property PACKAGE_PIN E3      [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -period 10.000 -name sys_clk_pin -waveform {0 5} [get_ports clk]

## RESET - BTNC
set_property PACKAGE_PIN N17     [get_ports reset]
set_property IOSTANDARD LVCMOS33 [get_ports reset]

## EMERGENCY - BTNR
set_property PACKAGE_PIN P18     [get_ports emergency]
set_property IOSTANDARD LVCMOS33 [get_ports emergency]

## PEDESTRIAN - BTNU
set_property PACKAGE_PIN M18     [get_ports ped_request]
set_property IOSTANDARD LVCMOS33 [get_ports ped_request]

## Road A LEDs
set_property PACKAGE_PIN H17     [get_ports {roadA[0]}]
set_property PACKAGE_PIN K15     [get_ports {roadA[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {roadA[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {roadA[1]}]

## Road B LEDs
set_property PACKAGE_PIN J13     [get_ports {roadB[0]}]
set_property PACKAGE_PIN N14     [get_ports {roadB[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {roadB[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {roadB[1]}]

## Pedestrian walk LED
set_property PACKAGE_PIN R18     [get_ports ped_walk]
set_property IOSTANDARD LVCMOS33 [get_ports ped_walk]

## Countdown (4-bit to LEDs or 7-seg)
set_property PACKAGE_PIN V17     [get_ports {countdown[0]}]
set_property PACKAGE_PIN U17     [get_ports {countdown[1]}]
set_property PACKAGE_PIN U16     [get_ports {countdown[2]}]
set_property PACKAGE_PIN V16     [get_ports {countdown[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {countdown[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {countdown[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {countdown[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {countdown[3]}]

## Debug state LEDs
set_property PACKAGE_PIN T15     [get_ports {state_out[0]}]
set_property PACKAGE_PIN R16     [get_ports {state_out[1]}]
set_property PACKAGE_PIN T16     [get_ports {state_out[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {state_out[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {state_out[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {state_out[2]}]
