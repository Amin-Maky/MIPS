# =============================================================================
# Vivado Project Creation Script for MIPS RTL
# =============================================================================

set ROOT    [file normalize [file join [file dirname [info script]] "../../rtl"]]
set PRJ_DIR [file normalize [file join [file dirname [info script]] "../build/vivado_prj_mips"]]
set PART    "xc7vx485tffg1157-1" ;

# Create Vivado project
create_project mips_prj $PRJ_DIR -part $PART -force

# Add RTL source files
add_files -norecurse -fileset [current_fileset] [list \
    $ROOT/add_32b.v \
    $ROOT/alu_32b.v \
    $ROOT/controlUnit.v \
    $ROOT/datapath.v \
    $ROOT/inst_32b.v \
    $ROOT/mem_32b.v \
    $ROOT/pc_32b.v \
    $ROOT/reg_32b.v \
]

update_compile_order -fileset sources_1


