# create_project.tcl
# Builds the Vivado project for VGA Pong on the Arty Z7-10 from scratch.
#
# Usage (from the repo root, i.e. the directory containing src/ and sim/):
#   vivado -mode batch -source create_project.tcl
# or paste into the Vivado Tcl Console with the working directory set
# to the repo root first (cd <repo_root> in the Tcl console).

set proj_name "arty_pong"
set proj_dir  "./vivado_proj"
set part      "xc7z010clg400-1"
set board     "digilentinc.com:arty-z7-10:part0:1.0"

# create_project silently changes the working directory to the new
# project directory once it runs, which breaks every relative path
# below it (src/*.sv, constraints/*.xdc, etc). Capture the real repo
# root now, before that happens, and use it as an absolute prefix for
# every file reference from here on.
set origin_dir [pwd]

# --- Create the project ---
create_project $proj_name $proj_dir -part $part -force

# Board part requires Digilent's board files to be installed in Vivado
# (board_files repo added to your board.repoPaths). If they're not
# installed, this step just warns and the project still works fine off
# the plain part number — the XDC pin constraints don't depend on it.
if {[catch {set_property board_part $board [current_project]} err]} {
    puts "WARNING: could not set board_part ($board): $err"
    puts "         Project will proceed using part $part only."
}

set_property target_language Verilog [current_project]
set_property simulator_language Mixed [current_project]

# --- Add RTL sources ---
add_files -norecurse [list \
    $origin_dir/src/vga_timing.sv \
    $origin_dir/src/pong.sv \
    $origin_dir/src/vga_render.sv \
    $origin_dir/src/btn_debounce.sv \
    $origin_dir/src/top.sv \
]
set_property file_type SystemVerilog [get_files [list \
    $origin_dir/src/vga_timing.sv \
    $origin_dir/src/pong.sv \
    $origin_dir/src/vga_render.sv \
    $origin_dir/src/btn_debounce.sv \
    $origin_dir/src/top.sv \
]]

# --- Add constraints ---
add_files -fileset constrs_1 -norecurse $origin_dir/constraints/vga_pmod.xdc

# --- Add simulation sources ---
add_files -fileset sim_1 -norecurse $origin_dir/sim/tb_pong.sv
set_property file_type SystemVerilog [get_files $origin_dir/sim/tb_pong.sv]
set_property top tb_pong [get_filesets sim_1]

# --- Set synthesis top ---
set_property top top [current_fileset]
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1

# --- Generate the Clocking Wizard IP (125 MHz -> 65 MHz) ---
create_ip -name clk_wiz -vendor xilinx.com -library ip -module_name clk_wiz_0

set_property -dict [list \
    CONFIG.PRIMITIVE                  {MMCM} \
    CONFIG.PRIM_IN_FREQ                {125.000} \
    CONFIG.CLKOUT1_REQUESTED_OUT_FREQ  {65.000} \
    CONFIG.USE_LOCKED                  {true} \
    CONFIG.USE_RESET                   {true} \
    CONFIG.RESET_TYPE                  {ACTIVE_HIGH} \
    CONFIG.CLK_OUT1_PORT               {clk_out1} \
] [get_ips clk_wiz_0]

set ip_file [get_files clk_wiz_0.xci]
generate_target {instantiation_template} $ip_file
generate_target all $ip_file
export_ip_user_files -of_objects $ip_file -no_script -sync -force -quiet
create_ip_run $ip_file

update_compile_order -fileset sources_1

puts "Project '$proj_name' created at $proj_dir"
puts "Next: open $proj_dir/$proj_name.xpr in Vivado, run synthesis/implementation, generate bitstream."
