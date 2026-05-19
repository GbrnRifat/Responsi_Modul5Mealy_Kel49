// =============================================================================
// Proyek  : Vending Machine FSM Mealy
// File    : debouncer.v
// Deskripsi:
//   Modul debouncer untuk membersihkan sinyal tombol fisik dari bouncing.
//   Tombol mekanik biasanya menghasilkan sinyal bouncing selama 1-10 ms.
//
//   Teknik: Sinkronisasi 2-flip-flop + counter stabilisasi ~10ms
//     1. btn_sync_0 / btn_sync_1: Sinkronisasi ke domain clock untuk
//        mencegah metastability
//     2. Counter: Hitung hingga 1.000.000 cycle (10ms pada 100MHz)
//        sebelum mengakui perubahan sinyal
//     3. btn_level: Output sinyal stabil (untuk reset level-triggered)
//     4. btn_pulse: Rising edge detector - aktif 1 siklus clock saja
//        (digunakan untuk clock enable FSM)
//
//   Parameter penting:
//     COUNT_MAX = 1.000.000 ? debounce window ~10ms pada 100MHz
// =============================================================================

module debouncer (
    input  wire clk,       // Clock utama 100 MHz
    input  wire btn_in,    // Input tombol fisik (raw, ada bouncing)
    output reg  btn_pulse, // Output pulsa 1 clock (rising edge terdeteksi)
    output reg  btn_level  // Output sinyal stabil (level, untuk reset)
);

    // =========================================================================
    // Register internal
    // =========================================================================
    reg [19:0] count;         // Counter stabilisasi (20 bit ? 1.000.000)
    reg        btn_stable;    // Nilai tombol yang sudah stabil
    reg        btn_sync_0;    // Sinkronisasi tahap 1 (menghilangkan metastability)
    reg        btn_sync_1;    // Sinkronisasi tahap 2 (nilai bersih)
    reg        btn_prev;      // Nilai stabil siklus sebelumnya (untuk deteksi edge)

    // =========================================================================
    // Logika utama debouncer
    // =========================================================================
    always @(posedge clk) begin
        // ---------------------------------------------------------------------
        // Step 1: Sinkronisasi input asinkron ke domain clock
        // Mencegah metastability pada flip-flop pertama
        // ---------------------------------------------------------------------
        btn_sync_0 <= btn_in;
        btn_sync_1 <= btn_sync_0;

        // ---------------------------------------------------------------------
        // Step 2: Counter stabilisasi
        // Jika sinyal berubah, mulai hitung. Jika stabil selama COUNT_MAX,
        // akui sebagai perubahan valid
        // ---------------------------------------------------------------------
        if (btn_sync_1 == btn_stable) begin
            // Sinyal tidak berubah ? reset counter
            count <= 20'd0;
        end
        else begin
            // Sinyal berbeda dari nilai stabil ? hitung
            count <= count + 1'b1;
            if (count == 20'd1_000_000) begin
                // Sudah stabil >10ms ? update nilai stabil
                btn_stable <= btn_sync_1;
                count      <= 20'd0;
            end
        end

        // ---------------------------------------------------------------------
        // Step 3: Output level (untuk modul yang butuh sinyal terus-menerus)
        // Digunakan oleh reset (asinkron level-triggered)
        // ---------------------------------------------------------------------
        btn_level <= btn_stable;

        // ---------------------------------------------------------------------
        // Step 4: Deteksi rising edge ? pulsa 1 siklus clock
        // Digunakan oleh FSM sebagai clock enable (ce)
        // Aktif HANYA saat transisi 0?1 pada sinyal stabil
        // ---------------------------------------------------------------------
        btn_prev  <= btn_stable;
        btn_pulse <= (btn_stable && !btn_prev); // Rising edge
    end

endmodule