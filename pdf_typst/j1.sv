module j1 (
    input logic clk_i,
    input logic rst_i,

    // Rstack
    input  logic            [15:0] rstack_rdata_i,
    output logic [$clog2(256)-1:0] rstack_raddr_o,
    output logic                   rstack_we_o,
    output logic [$clog2(256)-1:0] rstack_waddr_o,
    output logic            [15:0] rstack_wdata_o,

    // Dstack
    input  logic            [15:0] dstack_rdata_i,
    output logic [$clog2(256)-1:0] dstack_raddr_o,
    output logic                   dstack_we_o,
    output logic [$clog2(256)-1:0] dstack_waddr_o,
    output logic            [15:0] dstack_wdata_o,

    // instr memory
    input  logic             [15:0] imem_rdata_i,
    output logic [$clog2(8192)-1:0] imem_raddr_o,

    // data memory
    input  logic             [15:0] dmem_rdata_i,
    output logic [$clog2(8192)-1:0] dmem_raddr_o,
    output logic                    dmem_we_o,
    output logic [$clog2(8192)-1:0] dmem_waddr_o,
    output logic             [15:0] dmem_wdata_o

);
    logic [15:0] T, N, R, T_pr, N_pr, R_pr, T_ram, instr;
    logic [7:0] rstack_p, dstack_p, rstack_p_pr, dstack_p_pr;
    logic [$clog2(8192)-1:0] PC, PC_pr;
    logic N_to_RAM, T_to_N, T_to_R, R_to_PC;

    assign R = rstack_rdata_i;
    assign rstack_raddr_o = rstack_p;
    assign rstack_we_o    = 1'b1;
    assign rstack_waddr_o = rstack_p_pr;
    assign rstack_wdata_o = R_pr;

    assign N = dstack_rdata_i;
    assign dstack_raddr_o = dstack_p;
    assign dstack_we_o    = T_to_N;
    assign dstack_waddr_o = dstack_p_pr;
    assign dstack_wdata_o = T;

    assign instr = imem_rdata_i;
    assign imem_raddr_o = PC_pr;

    assign T_ram = dmem_rdata_i;
    assign dmem_raddr_o = T_pr[12:0];
    assign dmem_we_o    = N_to_RAM;
    assign dmem_waddr_o = T[12:0];
    assign dmem_wdata_o = N;

    always_ff @(posedge clk_i) begin
        if (rst_i) begin
            T <= 0;
            PC <= 0;
            rstack_p <= 0;
            dstack_p <= 0;
        end else begin
            T <= T_pr;
            PC <= PC_pr;
            rstack_p <= rstack_p_pr;
            dstack_p <= dstack_p_pr;
        end
    end

    always_comb begin
        T_pr = T;
        N_pr = N;
        R_pr = R;
        PC_pr = PC + 1'b1;
        T_to_N = 0;
        N_to_RAM = 0;
        R_to_PC = 0;
        T_to_R = 0;
        dstack_p_pr = dstack_p;
        rstack_p_pr = rstack_p;
        if (instr[15]) begin
            dstack_p_pr = dstack_p + 1'b1;
            T_to_N = 1;
            T_pr = {instr[14], instr[14:0]};
        end else if (instr[15:13] == 3'b000) begin
            PC_pr = instr[12:0];
        end else if (instr[15:13] == 3'b001) begin
            PC_pr = T ? PC + 1 : instr[12:0];
        end else if (instr[15:13] == 3'b010) begin
            R_pr = PC + 1;
            rstack_p_pr = rstack_p + 1;
            PC_pr = instr[12:0];
        end else begin
            R_to_PC = instr[12];
            if (R_to_PC) PC_pr = R;
            T_to_N = instr[7];
            T_to_R = instr[6];
            if (T_to_R) R_pr = T;
            N_to_RAM = instr[5];
            rstack_p_pr = rstack_p + {{6{instr[3]}}, instr[3:2]};
            dstack_p_pr = dstack_p + {{6{instr[1]}}, instr[1:0]};
            case (instr[11:8])
                4'd0:    T_pr = T;
                4'd1:    T_pr = N;
                4'd2:    T_pr = T + N;
                4'd3:    T_pr = T & N;
                4'd4:    T_pr = T | N;
                4'd5:    T_pr = T ^ N;
                4'd6:    T_pr = ~T;
                4'd7:    T_pr = T == N;
                4'd8:    T_pr = T < N;
                4'd9:    T_pr = N >> T;
                4'd10:   T_pr = T - 1;
                4'd11:   T_pr = R;
                4'd12:   T_pr = T_ram;
                4'd13:   T_pr = N << T;
                4'd14:   T_pr = 0;
                4'd15:   T_pr = T < N;
                default: T_pr = T;
            endcase
        end
    end

endmodule
