# DE1_vhdl_laboration_miniprojekt

Använder FPGA toolchain för kompilering -> generering av bitstream (inuti chipdb); se openXC7.

%% Simulerar, analyserar VHDL filer och testbänkar. Elaborerar och genererar en VCD fil för visuell simulering med GTKwave
make sim

%% Genererar bitstream output: top.-json-fasm-bit
make

%% Städning
make clean

%% Programmerar FPGA:n
make program
