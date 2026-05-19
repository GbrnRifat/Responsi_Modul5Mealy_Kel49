    module top(
        input wire clk_100MHz,
        input wire rst,
        input wire sw0,
        input wire sw1,
        input wire btnc,
        input wire btnd,
        output wire led_y,     
        output wire led_ch,     
        output wire led_hb,   
        output wire [6:0] seg,
        output wire [7:0] an 
    );
    
        wire  rst_level;
        wire  enter_pulse;
        wire  y_out;
            wire        ch_out;         // Output kembalian dari FSM
        wire [1:0]  state_disp;     // Kode state untuk ditampilkan di 7-seg
        wire [11:0] saldo_bcd;      // Saldo dalam BCD (ratusan, puluhan, satuan x 100)
     
        // -------------------------------------------------------------------------
        // 1. Debouncer untuk tombol BTND (Reset) ? sinyal level stabil
        // -------------------------------------------------------------------------
        debouncer db_reset (
            .clk       (clk_100MHz),
            .btn_in    (btnd),
            .btn_pulse (),          // Tidak digunakan untuk reset
            .btn_level (rst_level)
        );
     
        // -------------------------------------------------------------------------
        // 2. Debouncer untuk tombol BTNC (Enter) ? sinyal pulsa 1 clock
        // -------------------------------------------------------------------------
        debouncer db_enter (
            .clk       (clk_100MHz),
            .btn_in    (btnc),
            .btn_pulse (enter_pulse), // Digunakan sebagai clock enable FSM
            .btn_level ()
        );
     
        // -------------------------------------------------------------------------
        // 3. Clock divider ? LED heartbeat (berkedip 1Hz)
        // -------------------------------------------------------------------------
        clock_divider clk_div (
            .clk_100MHz (clk_100MHz),
            .reset      (rst_level),
            .led_hb     (led_hb)
        );
     
        // -------------------------------------------------------------------------
        // 4. FSM Mealy - Inti logika vending machine
        // -------------------------------------------------------------------------
        fsm_mealy fsm (
            .clk           (clk_100MHz),
            .reset         (rst_level),
            .ce            (enter_pulse),  // State pindah saat BTNC ditekan
            .c1            (sw0),          // Input koin Rp500
            .c2            (sw1),          // Input koin Rp1000
            .y             (y_out),        // Output: dispense minuman
            .ch            (ch_out),       // Output: kembalian Rp500
            .state_display (state_disp)    // Kode state 2-bit
        );
     
        // -------------------------------------------------------------------------
        // 5. Modul display - tampilan 7-segment multiplex
        // -------------------------------------------------------------------------
        display disp (
            .clk     (clk_100MHz),
            .c1_in   (sw0),
            .c2_in   (sw1),
            .y_out   (y_out),
            .ch_out  (ch_out),
            .state   (state_disp),
            .seg     (seg),
            .an      (an)
        );
     
        // -------------------------------------------------------------------------
        // 6. Hubungkan output ke LED fisik
        // -------------------------------------------------------------------------
        assign led_y  = y_out;
        assign led_ch = ch_out;
     
    endmodule
    
