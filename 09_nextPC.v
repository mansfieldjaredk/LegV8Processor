



module nextPC (
    output  [63:0]  newPC
    input   [63:0]  PC
    input   [1:0]   branch      //dont branch, branch by offset, branch to register
    input   [63:0]  branchOffset
    );


endmodule  