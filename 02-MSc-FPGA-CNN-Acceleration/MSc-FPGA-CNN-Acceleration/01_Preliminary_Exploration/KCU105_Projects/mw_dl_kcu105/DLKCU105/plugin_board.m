function hB = plugin_board()
% Board definition of KCU105
hB = hdlcoder.Board;

hB.BoardName    = 'Xilinx Kintex-Ultrascale KCU105 evaluation board';

% FPGA device information
hB.FPGAVendor   = 'Xilinx';
hB.FPGAFamily   = 'KintexU';
hB.FPGADevice   = 'xcku040-ffva1156-2-e';
hB.FPGAPackage  = '';    % optional
hB.FPGASpeed    = '';    % optional

% Tool information
hB.SupportedTool = {'Xilinx Vivado'};

% FPGA JTAG chain position
hB.JTAGChainPosition = 1;

% Size of external DDR memory in bytes (2 GB)
hB.ExternalMemorySize = hex2dec('80000000');

% Standard "External Port" interface (example IOSTANDARD)
hB.addExternalPortInterface('IOPadConstraint', {'IOSTANDARD = LVCMOS18'});

% ---- Optional: example GPIO (REPLACE pins from KCU105 Pins.csv!) ----
hB.addExternalIOInterface( ...
    'InterfaceID',    'LEDs General Purpose', ...
    'InterfaceType',  'OUT', ...
    'PortName',       'GPLEDs', ...
    'PortWidth',      8, ...
    'FPGAPin',        {'AP8','H23','P20','P21','N22','M22','R23','P23'}, ...
    'IOPadConstraint',{'IOSTANDARD = LVCMOS18'});

hB.addExternalIOInterface( ...
    'InterfaceID',    'User Push Buttons', ...
    'InterfaceType',  'IN', ...
    'PortName',       'PB', ...
    'PortWidth',      1, ...
    'FPGAPin',        {'AE10'}, ...
    'IOPadConstraint',{'IOSTANDARD = LVCMOS18'});
end
