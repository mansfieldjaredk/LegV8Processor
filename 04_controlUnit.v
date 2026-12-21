



module controlUnit (
    output [ :0]    aluOp,
    output [ :0]    signOp,
    output          reg2Loc,
    output          aluSrc,
    output          setFlags,
    output          memRead,
    output          memWrite,
    output          memToReg,
    output [ :0]    condBranch,
    output          uncondBranch,
    output          regWrite,

    output          blmux
    output          brmux
    output


    input   [31:0]  instruction
    );





endmodule