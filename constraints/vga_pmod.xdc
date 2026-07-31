## vga_pmod.xdc
## Arty Z7-10 constraints for the Digilent Pmod VGA (Rev C), RGB444.
## Pmod VGA connector J1 -> Arty Pmod header JA
## Pmod VGA connector J2 -> Arty Pmod header JB
## (J1/J2 are the two 12-pin connectors on the Pmod VGA board itself —
##  plug J1 into JA and J2 into JB, stacked directly on the header.)

## System clock: 125 MHz
set_property -dict { PACKAGE_PIN H16 IOSTANDARD LVCMOS33 } [get_ports { clk }]; #Sch=SYSCLK
create_clock -add -name sys_clk_pin -period 8.00 -waveform {0 4} [get_ports { clk }]

## Note: reset is tied to btn[0] inside the top-level RTL (assign rst = btn[0]);
## btn[0] is constrained once, below, in the Buttons section — do not
## declare a separate "rst" port on the same physical pin.

## --- VGA Red[3:0] and Blue[3:0] -> Pmod JA (from Pmod VGA connector J1) ---
set_property -dict { PACKAGE_PIN Y18 IOSTANDARD LVCMOS33 } [get_ports { vga_r[0] }]; #JA1  Sch=JA1_P
set_property -dict { PACKAGE_PIN Y19 IOSTANDARD LVCMOS33 } [get_ports { vga_r[1] }]; #JA2  Sch=JA1_N
set_property -dict { PACKAGE_PIN Y16 IOSTANDARD LVCMOS33 } [get_ports { vga_r[2] }]; #JA3  Sch=JA2_P
set_property -dict { PACKAGE_PIN Y17 IOSTANDARD LVCMOS33 } [get_ports { vga_r[3] }]; #JA4  Sch=JA2_N
set_property -dict { PACKAGE_PIN U18 IOSTANDARD LVCMOS33 } [get_ports { vga_b[0] }]; #JA7  Sch=JA3_P
set_property -dict { PACKAGE_PIN U19 IOSTANDARD LVCMOS33 } [get_ports { vga_b[1] }]; #JA8  Sch=JA3_N
set_property -dict { PACKAGE_PIN W18 IOSTANDARD LVCMOS33 } [get_ports { vga_b[2] }]; #JA9  Sch=JA4_P
set_property -dict { PACKAGE_PIN W19 IOSTANDARD LVCMOS33 } [get_ports { vga_b[3] }]; #JA10 Sch=JA4_N

## --- VGA Green[3:0] and Sync -> Pmod JB (from Pmod VGA connector J2) ---
set_property -dict { PACKAGE_PIN W14 IOSTANDARD LVCMOS33 } [get_ports { vga_g[0] }]; #JB1  Sch=JB1_P
set_property -dict { PACKAGE_PIN Y14 IOSTANDARD LVCMOS33 } [get_ports { vga_g[1] }]; #JB2  Sch=JB1_N
set_property -dict { PACKAGE_PIN T11 IOSTANDARD LVCMOS33 } [get_ports { vga_g[2] }]; #JB3  Sch=JB2_P
set_property -dict { PACKAGE_PIN T10 IOSTANDARD LVCMOS33 } [get_ports { vga_g[3] }]; #JB4  Sch=JB2_N
set_property -dict { PACKAGE_PIN V16 IOSTANDARD LVCMOS33 } [get_ports { vga_hs   }]; #JB7  Sch=JB3_P
set_property -dict { PACKAGE_PIN W16 IOSTANDARD LVCMOS33 } [get_ports { vga_vs   }]; #JB8  Sch=JB3_N

## Buttons: btn[0]=reset, btn[1]=p1_up, btn[2]=p1_down, btn[3]=spare
set_property -dict { PACKAGE_PIN D19 IOSTANDARD LVCMOS33 } [get_ports { btn[0] }]; #Sch=BTN0
set_property -dict { PACKAGE_PIN D20 IOSTANDARD LVCMOS33 } [get_ports { btn[1] }]; #Sch=BTN1
set_property -dict { PACKAGE_PIN L20 IOSTANDARD LVCMOS33 } [get_ports { btn[2] }]; #Sch=BTN2
set_property -dict { PACKAGE_PIN L19 IOSTANDARD LVCMOS33 } [get_ports { btn[3] }]; #Sch=BTN3

## Switches: sw[0]=p2_up, sw[1]=p2_down
set_property -dict { PACKAGE_PIN M20 IOSTANDARD LVCMOS33 } [get_ports { sw[0] }]; #Sch=SW0
set_property -dict { PACKAGE_PIN M19 IOSTANDARD LVCMOS33 } [get_ports { sw[1] }]; #Sch=SW1
