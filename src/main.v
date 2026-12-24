(* top *) module main #(
    parameter ENTRY_ACTIVE_LOW = 0,   // set to 1 if entry button reads 0 when pressed
    parameter EXIT_ACTIVE_LOW  = 0,   // set to 1 if exit button reads 0 when pressed
    parameter RESET_ACTIVE_LOW = 0,   // set to 1 if reset button reads 0 when pressed
    parameter DEBOUNCE_BITS    = 16   // debounce window = 2^N clock cycles
)(
    (* iopad_external_pin, clkbuf_inhibit *) input wire clk,
    (* iopad_external_pin *) output wire clk_en,

    (* iopad_external_pin *) input wire reset,
    (* iopad_external_pin *) input wire entry_btn,
    (* iopad_external_pin *) input wire exit_btn,

    (* iopad_external_pin *) output wire [3:0] slot_led,
    (* iopad_external_pin *) output wire available_led,
    (* iopad_external_pin *) output wire full_led,

    (* iopad_external_pin *) output wire [3:0] slot_led_en,
    (* iopad_external_pin *) output wire available_led_en,
    (* iopad_external_pin *) output wire full_led_en
);

    assign clk_en            = 1'b1;
    assign slot_led_en       = 4'b1111;
    assign available_led_en  = 1'b1;
    assign full_led_en       = 1'b1;

    // ---------- Normalize polarity so "1" always means pressed ----------
    wire entry_raw = ENTRY_ACTIVE_LOW ? ~entry_btn : entry_btn;
    wire exit_raw  = EXIT_ACTIVE_LOW  ? ~exit_btn  : exit_btn;
    wire reset_raw = RESET_ACTIVE_LOW ? ~reset     : reset;

    // ---------- Debounce modules (inline) ----------
    // Each input: 2-FF synchronizer, then a counter that only accepts a
    // new level after it has been stable for 2^DEBOUNCE_BITS cycles.
    reg [1:0] entry_sync = 2'b00, exit_sync = 2'b00, reset_sync = 2'b00;
    reg entry_db = 1'b0, exit_db = 1'b0, reset_db = 1'b0;
    reg [DEBOUNCE_BITS-1:0] entry_cnt = 0, exit_cnt = 0, reset_cnt = 0;

    always @(posedge clk) begin
        entry_sync <= {entry_sync[0], entry_raw};
        exit_sync  <= {exit_sync[0],  exit_raw};
        reset_sync <= {reset_sync[0], reset_raw};

        // entry debounce
        if (entry_sync[1] == entry_db)
            entry_cnt <= 0;
        else begin
            entry_cnt <= entry_cnt + 1'b1;
            if (&entry_cnt) entry_db <= entry_sync[1];
        end

        // exit debounce
        if (exit_sync[1] == exit_db)
            exit_cnt <= 0;
        else begin
            exit_cnt <= exit_cnt + 1'b1;
            if (&exit_cnt) exit_db <= exit_sync[1];
        end

        // reset debounce
        if (reset_sync[1] == reset_db)
            reset_cnt <= 0;
        else begin
            reset_cnt <= reset_cnt + 1'b1;
            if (&reset_cnt) reset_db <= reset_sync[1];
        end
    end

    // ---------- Edge detection on debounced signals ----------
    reg entry_prev = 1'b0, exit_prev = 1'b0;
    always @(posedge clk) begin
        entry_prev <= entry_db;
        exit_prev  <= exit_db;
    end

    wire entry_rise = entry_db & ~entry_prev;
    wire exit_rise  = exit_db  & ~exit_prev;

    // ---------- Occupancy counter ----------
    reg [2:0] occupied = 3'd0;

    always @(posedge clk) begin
        if (reset_db) begin
            occupied <= 3'd0;
        end else if (entry_rise && !exit_rise) begin
            if (occupied < 3'd4)
                occupied <= occupied + 3'd1;
        end else if (exit_rise && !entry_rise) begin
            if (occupied > 3'd0)
                occupied <= occupied - 3'd1;
        end
    end

    // ---------- Outputs ----------
    assign slot_led[0] = (occupied >= 3'd1);
    assign slot_led[1] = (occupied >= 3'd2);
    assign slot_led[2] = (occupied >= 3'd3);
    assign slot_led[3] = (occupied >= 3'd4);

    assign available_led = (occupied < 3'd4);
    assign full_led      = (occupied == 3'd4);

endmodule