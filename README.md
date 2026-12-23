# LEGv8 Processor

## Goals

1. basic instructions
2. pipelinning and hazard detections
3. forwarding
4. branch prediction
5. rest of instruction


## Instruction Set

|Instruction|Type|operation                   |assembly                 |notes   |
|-----------|----|----------------------------|-------------------------|--------|
|ADD        |R   |R[RW]=R[RA]+R[RB]           |ADD RW, RA, RB           |1       |
|ADDI       |I   |R[RW]=R[RA]+I_imm           |ADDI RW, RA, #I_imm      |1,2     |
|SUB        |R   |R[RW]=R[RA]-R[RB]           |SUB RW, RA, RB           |1       |
|SUBI       |I   |R[RW]=R[RA]-I_imm           |SUBI RW, RA, #I_imm      |1,2     |
|AND        |R   |R[RW]=R[RA]&R[RB]           |AND RW, RA, RB           |1       |
|ANDI       |I   |R[RW]=R[RA]&I_imm           |ANDI RW, RA, #I_imm      |1,2     |
|ORR        |R   |R[RW]=R[RA]\|R[RB]          |ORR RW, RA, RB           |        |
|ORRI       |I   |R[RW]=R[RA]\|I_imm          |ORRI RW, RA, #I_imm      |2       |
|EOR        |R   |R[RW]=R[RA]^R[RB]           |EOR RW, RA, RB           |        |
|EORI       |I   |R[RW]=R[RA]^I_imm           |EORI RW, RA, #I_imm      |2       |
|LSL        |R   |R[RW]=R[RA]<<shamt          |LSL RW, RA, #shamt       |        |
|LSR        |R   |R[RW]=R[RA]>>shamt          |LSR RW, RA, #shamt       |        |
|LDUR       |D   |R[RW]=M[R[RA]+D_imm]        |LDUR RW, [RA, #D_imm]    |3       |
|STUR       |D   |M[R[RA]+D_imm]=R[RB]        |STUR RB, [RA, #D_imm]    |3       |
|B          |B   |PC=PC+B_imm                 |B #B_imm                 |4       |
|BL         |B   |R[30]=PC+4,PC=PC+B_imm      |BL #B_imm                |4       |
|BR         |R   |PC=R[RA]                    |BR RA                    |        |
|B.cond     |CB  |IF(cond==True),PC=PC+CB_imm |B.cond #CB_imm           |5       |
|CBZ        |CB  |IF(RB==0),PC=PC+CB_imm      |CBZ RB, #CB_imm          |5       |
|CBNZ       |CB  |IF(RB!=0),PC=PC+CB_imm      |CBNZ RB, #CB_imm         |5       |
|MOVK       |IM  |R[RW][N+15:N]=IM_imm        |MOVK RW, #IM_imm, LSL #N |6,7     |
|MOVZ       |IM  |R[RW]=IM_imm<<(hw*16)       |MOVZ RW, #IM_imm, LSL #N |6,7     |

1. has a set flags variant
2. I_imm = instruction[21:10] zero extended
3. D_imm = instruction[20:12] sign extended
4. B_imm = instruction[25:00] << 2 sign extended
5. CB_imm = instruction[23:05] << 2 sign extended
6. IM_imm = instruction[20:05] zero extended
7. N = 0,16,32,48, is hw*16



## Opcode table

|Instruction|Type|opcode        |
|-----------|----|--------------|
|ADD        |R   |11 10001011000|
|ADDS       |R   |11 10101011000|
|ADDI       |I   |10 1001000100 |
|ADDIS      |I   |10 1011000100 |
|SUB        |R   |11 11001011000|
|SUBS       |R   |11 11101011000|
|SUBI       |I   |10 1101000100 |
|SUBIS      |I   |10 1111000100 |
|AND        |R   |11 10001010000|
|ANDS       |R   |11 11101010000|
|ANDI       |I   |10 1001001000 |
|ANDIS      |I   |10 1111001000 |
|ORR        |R   |11 10101010000|
|ORRI       |I   |10 1011001000 |
|EOR        |R   |11 11001010000|
|EORI       |I   |10 1101001000 |
|LSL        |R   |11 11010011011|
|LSR        |R   |11 11010011010|
|LDUR       |D   |11 11111000010|
|STUR       |D   |11 11111000000|
|B          |B   |06 000101     |
|BL         |B   |06 100101     |
|BR         |R   |11 11010110000|
|B.cond     |CB  |08 01010100   |
|CBZ        |CB  |08 10110100   |
|CBNZ       |CB  |08 10110101   |
|MOVK       |IM  |09 111100101  |
|MOVZ       |IM  |09 110100101  |



## Instruction Formats

### R 
|Opcode |RB     |shamt  |RA     |RW     |
|-------|-------|-------|-------|-------|
|[31:21]|[20:16]|[15:10]|[09:05]|[04:00]|


### I 
|Opcode |I_imm  |RA     |RW     |
|-------|-------|-------|-------|
|[31:22]|[21:10]|[09:05]|[04:00]|


### D load
|Opcode |D_imm  |Op     |RA     |RW     |
|-------|-------|-------|-------|-------|
|[31:21]|[20:12]|[11:10]|[09:05]|[04:00]|


### D store 
|Opcode |D_imm  |Op     |RA     |RB     |
|-------|-------|-------|-------|-------|
|[31:21]|[20:12]|[11:10]|[09:05]|[04:00]|


### B 
|Opcode |B_imm  |
|-------|-------|
|[31:26]|[25:00]|


### CBZ & CBNZ
|Opcode |CB_imm |RB     |
|-------|-------|-------|
|[31:24]|[23:05]|[04:00]|


### B.cond
|Opcode |CB_imm |0      |cond   |
|-------|-------|-------|-------|
|[31:24]|[23:05]|[04]   |[03:00]|


### IM
|Opcode |hw     |IM_imm |RW     |
|-------|-------|-------|-------|
|[31:23]|[22:21]|[20:05]|[04:00]|



## Modules

### Single Cycle

01. instructionMem
02. registerFile
03. immediateExtend
04. controlUnit
05. alu
06. dataMem
07. flagRegister
08. branchLogic 
09. nextPC
10. singleCycleProc

### Pipelined


11. IF_ID
12. ID_EX
13. EX_MEM
14. MEM_WB
15. fetchStage
16. decodeStage
17. executeStage
18. memStage
19. writebackStage
20. branchPredict
21. hazardDetect
22. forward
23. pipelinedProc


## Contol bit tables

alu control table

|----|-----|
|0000|passB|
|0001|add  |
|0010|sub  |
|0011|and  |
|0100|orr  |
|0101|eor  |
|0110|lsl  |
|0111|lsr  |
|1000|movk | 

signExtend table

000|12'b zero extend          |I    |[21:10]
001| 9'b sign extend          |D    |[20:12]
010|26'b << 2 sign extend     |B    |[25:0]
011|19'b << 2 sign extend     |CB   |[23:5]
100|16'b << 16*hw zero extend |IM   |[20:5]

register file routing




## control signal table
|instruction|aluOp|signOp|branchOp|reg2loc|aluSrc|setFlags|memWrite|memRead|memToReg|regWrite|
|-----------|-----|------|--------|-------|------|--------|--------|-------|--------|--------|
|           |     |      |        |       |      |        |        |       |        |        |
|           |     |      |        |       |      |        |        |       |        |        |
|           |     |      |        |       |      |        |        |       |        |        |
|           |     |      |        |       |      |        |        |       |        |        |