# de10lite.sdc - timing constraints
create_clock -name clk50 -period 20.000 [get_ports MAX10_CLK1_50]
# the CPU clock is generated in logic; treat it as unrelated to clk50
derive_clock_uncertainty
