#!/bin/sh
# run_lab.sh - run the simulations of one lab (or all):   ./run_lab.sh 7     ./run_lab.sh all
#   simulations run in sim/ ; VCD waveforms are written there (open with GTKWave)
cd "$(dirname "$0")/sim" || exit 1
cp ../prog/main/memfile.dat ../prog/main/cpu_expected.tv ../prog/main/cpu_regs.tv ../prog/main/cpu_mem.tv ../tb/alu.tv .
S=../src; F=../fpga; T=../tb
CORE="$S/flopr.v $S/flopenr.v $S/mux2.v $S/mux3.v $S/mux4.v $S/sl2.v $S/signext.v $S/alu.v $S/aludec.v $S/regfile.v $S/mem.v"
run() { tb=$1; shift; echo "---- $tb"; iverilog -I $T -o $tb.vvp $T/$tb.v "$@" && vvp -n $tb.vvp | grep -v "VCD info\|finish called\|WARNING"; }
lab() {
  case $1 in
    1)  run tb_mux2 $S/mux2.v; run tb_mux3 $S/mux3.v; run tb_mux4 $S/mux4.v
        run tb_signext_sl2 $S/signext.v $S/sl2.v ;;
    2)  run tb_flopr $S/flopr.v; run tb_flopenr $S/flopenr.v ;;
    3)  run tb_alu $S/alu.v; run tb_aludec $S/aludec.v ;;
    4)  run tb_regfile $S/regfile.v ;;
    5)  run tb_mem $S/mem.v ;;
    6)  run tb_dp_fetch $S/dp_fetch.v $CORE ;;
    7)  run tb_dp_rtype $S/dp_rtype.v $CORE ;;
    8)  run tb_dp_mem $S/dp_mem.v $CORE; run tb_dp_full $S/datapath.v $CORE ;;
    9)  run tb_maindec_manual $S/maindec.v; run tb_maindec $S/maindec.v
        run tb_controller $S/controller.v $S/maindec.v $S/aludec.v ;;
    10) run tb_top_manual $S/top.v $S/mips.v $S/controller.v $S/maindec.v $S/datapath.v $CORE
        run tb_top $T/mips_monitor.v $S/top.v $S/mips.v $S/controller.v $S/maindec.v $S/datapath.v $CORE ;;
    11) run tb_lab_demos $F/lab_demos.v $S/mux4.v $S/flopenr.v $S/alu.v $S/regfile.v $S/mem.v $S/maindec.v
        run tb_cpu_board $F/cpu_board.v $F/mips_dbg.v $F/datapath_dbg.v $F/regfile_dbg.v $F/mem_dbg.v \
            $F/debounce.v $S/maindec.v $CORE ;;
  esac
}
if [ "$1" = all ]; then for n in 1 2 3 4 5 6 7 8 9 10 11; do echo "======== LAB $n"; lab $n; done; else lab $1; fi
