#include "xfpgaconvnet_ip.h"
#include "xil_io.h"
#include "xil_cache.h"
#include "sleep.h"
#include "xtime_l.h"

#include <iostream>
#include <string>

// -----------------------------------------------------------------------------
// Packing configuration (16-bit fixed values in 64-bit AXI words)
// -----------------------------------------------------------------------------
#define COARSE_IN   1   // number of 16-bit inputs packed per 64-bit word
#define COARSE_OUT  4   // number of 16-bit outputs per 64-bit word

// MobilenetV2-0.5 input: 1 x 3 x 32 x 32
#define INPUT_C     3
#define INPUT_H     32
#define INPUT_W     32
#define INPUT_SHAPE (INPUT_C * INPUT_H * INPUT_W)

// MobilenetV2-0.5 output: 1 x 10
#define OUTPUT_SHAPE 10

#define fixed_t u16

#define FPGACONVNET_PL_RUN_PARTITIONS 0
// IMPORTANT: use RUNS = 1 for host-FPGA round-trip.
// You can increase it later only for local benchmarking.
#define RUNS 1

// Helper: number of 64-bit words needed on the AXI interface
#define FPGA_IN_WORDS  ((INPUT_SHAPE  + COARSE_IN  - 1) / COARSE_IN)
#define FPGA_OUT_WORDS ((OUTPUT_SHAPE + COARSE_OUT - 1) / COARSE_OUT)

int main() {
    // -------------------------------------------------------------------------
    // Allocate input / output buffers in DDR (heap)
    // -------------------------------------------------------------------------
    volatile u64* input  = new u64[FPGA_IN_WORDS];
    volatile u64* output = new u64[FPGA_OUT_WORDS];

    XFpgaconvnet_ip hw;

    // Initialize IP
    if (XFpgaconvnet_ip_Initialize(&hw, XPAR_FPGACONVNET_IP_0_DEVICE_ID) != XST_SUCCESS) {
        std::cerr << "Error: Could not initialize fpgaconvnet IP" << std::endl;
        return -1;
    }

    std::string in;

    while (1) {
        // ---------------------------------------------------------------------
        // 1) Read INPUT_SHAPE 16-bit values from stdin (UART)
        //    Text protocol: "<int0> <int1> ... <intN-1>\n"
        // ---------------------------------------------------------------------
        for (int w = 0; w < FPGA_IN_WORDS; ++w) {
            input[w] = 0;
        }

        for (int elem = 0; elem < INPUT_SHAPE; ++elem) {
            if (!(std::cin >> in)) {
                std::cerr << "Error: unexpected end of input" << std::endl;
                return -1;
            }

            fixed_t val16 = static_cast<fixed_t>(std::stoi(in) & 0xFFFF);

            int word_idx = elem / COARSE_IN;
            int lane     = elem % COARSE_IN;

            // Pack COARSE_IN 16-bit values into one 64-bit word
            input[word_idx] |= (static_cast<u64>(val16) << (16 * lane));
        }

        // small delay (optional)
        usleep(100000);

        // Make sure PL sees fresh input in DDR
        Xil_DCacheFlush();

        // ---------------------------------------------------------------------
        // 2) Configure and run the IP
        // ---------------------------------------------------------------------
        XFpgaconvnet_ip_Set_mode(&hw, FPGACONVNET_PL_RUN_PARTITIONS);

        // Set input and output addresses (PS is 32-bit)
        XFpgaconvnet_ip_Set_fpgaconvnet_in_0_V(&hw,  (u32)input);
        XFpgaconvnet_ip_Set_fpgaconvnet_out_0_V(&hw, (u32)output);

        XTime t_start, t_end;
        XTime_GetTime(&t_start);

        for (int i = 0; i < RUNS; ++i) {
            XFpgaconvnet_ip_Start(&hw);

            // Wait until hardware is done
            while (!XFpgaconvnet_ip_IsDone(&hw)) {
                // busy-wait
            }
        }

        XTime_GetTime(&t_end);

        // ---------------------------------------------------------------------
        // 3) Read back output from DDR and print as 10 integers on one line
        // ---------------------------------------------------------------------
        Xil_DCacheInvalidate();

        for (int elem = 0; elem < OUTPUT_SHAPE; ++elem) {
            int word_idx = elem / COARSE_OUT;
            int lane     = elem % COARSE_OUT;

            u64 word     = output[word_idx];
            fixed_t val16 = static_cast<fixed_t>((word >> (16 * lane)) & 0xFFFF);

            // IMPORTANT: this is the only line the Python host needs
            // (10 space-separated ints)
            std::cout << val16 << " ";
            // Short delay just to keep UART happy, not strictly required
            usleep(50);
        }
        std::cout << std::endl;  // newline + flush  // terminate the line so Python's readline() returns

        // ---------------------------------------------------------------------
        // 4) Timing information (safe: Python closes after the first line)
        // ---------------------------------------------------------------------
        float t_run = ((float)(t_end - t_start) * 1000000.0f) / COUNTS_PER_SECOND;
        float rate  = (t_run > 0.0f) ? (RUNS * 1000000.0f / t_run) : 0.0f;

        std::cout << "Completed " << RUNS
                  << " runs. Time taken (us): " << (int)t_run
                  << "  Rate (img/s): " << rate << "\n";

        Xil_DCacheFlush();
    }

    return 0;
}
