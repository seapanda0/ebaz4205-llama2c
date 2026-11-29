module test_ebaz(
    input clk_33,
    input rst,
    output led0,
    output led1,
    output led2,
    output led3
);
    wire [31:0] a;
    wire [31:0] b;
    wire [31:0] out;
    
    (* keep_hierarchy = "yes" *)
    test_adder M0(
        .a(a),
        .b(b),
        .out(out)
    );

    // PS
    design_1 design_1_i(
        .gpio_a(a),
        .gpio_b(b),
        .gpio_sum(out),
        .s00_reg0_0(reg0_all),
        .s00_reg1_0(),
        .s00_reg2_0(),
        .s00_reg3_0()
      );
    
    wire [31:0] reg0_all;

    assign led0 = reg0_all[0];
    assign led1 = reg0_all[1];
    assign led2 = reg0_all[2];
    assign led3 = reg0_all[3];

    /**************************************/
    // LED BLINKLING WITH RESET

    // reg [25:0] cnt;
    // reg led;

    // always @(posedge clk_33) begin
    //     if (!rst) begin
    //         cnt <= 26'd0;
    //         led <= 1'b0;
    //     end else if (cnt == 26'd49_999_999) begin
    //         cnt <= 26'd0;
    //         led <= ~led;
    //     end else begin
    //         cnt <= cnt + 1'b1;
    //     end
    // end

    // assign led0 = led;
    // assign led1 = led;
    // assign led2 = led;
    // assign led3 = led;
    /**************************************/


    /**************************************/
    // LED BLINKLING WITHOUT RESET
    // always @(posedge clk_33) begin
    //     if (cnt == 26'd49_999_999) begin
    //         cnt <= 26'd0;
    //         led <= ~led;
    //     end else begin
    //         cnt <= cnt + 1'b1;
    //     end
    // end
    /**************************************/


endmodule
