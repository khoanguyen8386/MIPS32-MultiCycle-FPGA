# de2_115.sdc - timing constraints
create_clock -name clk50 -period 20.000 [get_ports CLOCK_50]
# the CPU clock is generated in logic; treat it as unrelated to clk50
derive_clock_uncertainty
