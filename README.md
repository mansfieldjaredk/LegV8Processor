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
|SUB        |R   |R[RW]=R[RA]-R[RB]           |SUB RW, RA, RB           |1       |
|AND        |R   |R[RW]=R[RA]&R[RB]           |AND RW, RA, RB           |1       |
|ORR        |R   |R[RW]=R[RA]\|R[RB]          |ORR RW, RA, RB           |        |
|EOR        |R   |R[RW]=R[RA]^R[RB]           |EOR RW, RA, RB           |        |
|ADDI       |I   |R[RW]=R[RA]+I_imm           |ADDI RW, RA, #I_imm      |1,2     |
|SUBI       |I   |R[RW]=R[RA]-I_imm           |SUBI RW, RA, #I_imm      |1,2     |
|ANDI       |I   |R[RW]=R[RA]&I_imm           |ANDI RW, RA, #I_imm      |1,2     |
|ORRI       |I   |R[RW]=R[RA]\|I_imm          |ORRI RW, RA, #I_imm      |2       |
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
|MOVZ       |IM  |R[RW]=IM_imm<<N             |MOVZ RW, #IM_imm, LSL #N |6,7     |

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
|B          |B   |06 000101     |
|B.cond     |CB  |08 01010100   |
|AND        |R   |11 10001010000|
|ADD        |R   |11 10001011000|
|ADDI       |I   |10 1001000100 |
|ANDI       |I   |10 1001001000 |
|BL         |B   |06 100101     |
|ORR        |R   |11 10101010000|
|ADDS       |R   |11 10101011000|
|ADDIS      |I   |10 1011000100 |
|ORRI       |I   |10 1011001000 |
|CBZ        |CB  |08 10110100   |
|CBNZ       |CB  |08 10110101   |
|EOR        |R   |11 11001010000|
|SUB        |R   |11 11001011000|
|SUBI       |I   |10 1101000100 |
|EORI       |I   |10 1101001000 |
|MOVZ       |IM  |09 110100101  |
|LSR        |R   |11 11010011010|
|LSL        |R   |11 11010011011|
|BR         |R   |11 11010110000|
|ANDS       |R   |11 11101010000|
|SUBS       |R   |11 11101011000|
|SUBIS      |I   |10 1111000100 |
|ANDIS      |I   |10 1111001000 |
|MOVK       |IM  |09 111100101  |
|STUR       |D   |11 11111000000|
|LDUR       |D   |11 11111000010|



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

shift
regRoute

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


## Control bit tables


### register Routing Op Table

|routeOp|RA      |RB      |RW      |instructions             |
|-------|--------|--------|--------|-------------------------|
|     00|[09:05]A|[20:16]B|[04:00]W|R,I,Load,B,B.cond,BR,MOVZ|
|     01|[09:05]A|[09:05]A|[04:00]W|LSL,LSR                  |
|     10|[04:00]W|x       |[04:00]W|MOVK                     |
|     11|[09:05]A|[04:00]W|X30     |STUR,BL,CBZ,CBNZ         |


### ALU OP Table

|aluOP|operation     |
|-----|--------------|
|0000 |passB         |
|0001 |add           |
|0010 |sub           |
|0011 |and           |
|0100 |orr           |
|0101 |eor           |
|0110 |movk          |
|0111 |              |
|1000 |              | 

### extend Op Table

|extendOp|extension method          |immediate type  |immediate bits|
|--------|--------------------------|----------------|--------------|
|000     |12'b zero extend          |I               |[21:10]       |
|001     | 9'b sign extend          |D               |[20:12]       |
|010     |26'b << 2 sign extend     |B               |[25:0]        |
|011     |19'b << 2 sign extend     |CB              |[23:5]        |
|100     |16'b << 16*hw zero extend |IM              |[20:5]        |


### shiftOp

|shiftOp|type|
|-------|----|
|00     |none|
|01     |LSL |
|10     |LSR |
|11     |ASR |


### memOp

|memOp  |write|read|
|-------|-----|----|
|00     |0    |0   |
|01     |0    |1   |
|10     |1    |0   |
|defualt|0    |0   |


### control unit table
|instruction|routeOp|extendOp|shiftOp|aluOp|memOp|branchOp|targetSel|aluSrc|setFlags|regDataSel|regWrite|
|-----------|-------|--------|-------|-----|-----|--------|---------|------|--------|----------|--------|
|length     |[1:0]  |[2:0]   |[1:0]  |[2:0]|[1:0]|[ :0]   |[0]      |[0]   |[0]     |[1:0]     |[0]     |
|default    |00     |000     |00     |000  |00   |0       |0        |0     |0       |0         |0       |
|ADD       R|00     |x       |00     |001  |0x   |        |         |      |        |          |        |
|SUB       R|00     |x       |00     |010  |0x   |        |         |      |        |          |        |
|AND       R|00     |x       |00     |011  |0x   |        |         |      |        |          |        |
|ORR       R|00     |x       |00     |100  |0x   |        |         |      |        |          |        |
|EOR       R|00     |x       |00     |101  |0x   |        |         |      |        |          |        |
|ADDS      R|00     |x       |00     |001  |0x   |        |         |      |        |          |        |
|SUBS      R|00     |x       |00     |010  |0x   |        |         |      |        |          |        |
|ANDS      R|00     |x       |00     |011  |0x   |        |         |      |        |          |        |
|ADDI      I|00     |000     |x      |001  |0x   |        |         |      |        |          |        |
|SUBI      I|00     |000     |x      |010  |0x   |        |         |      |        |          |        |
|ANDI      I|00     |000     |x      |011  |0x   |        |         |      |        |          |        |
|ORRI      I|00     |000     |x      |100  |0x   |        |         |      |        |          |        |
|EORI      I|00     |000     |x      |101  |0x   |        |         |      |        |          |        |
|ADDIS     I|00     |000     |x      |001  |0x   |        |         |      |        |          |        |
|SUBIS     I|00     |000     |x      |010  |0x   |        |         |      |        |          |        |
|ANDIS     I|00     |000     |x      |011  |0x   |        |         |      |        |          |        |
|LSL       R|01     |x       |01     |000  |0x   |        |         |      |        |          |        |
|LST       R|01     |x       |10     |000  |0x   |        |         |      |        |          |        |
|LDUR      D|00     |001     |x      |001  |01   |        |         |      |        |          |        |
|STUR      D|11     |001     |x      |001  |10   |        |         |      |        |          |        |
|B         B|00     |010     |x      |000  |0x   |        |         |      |        |          |        |
|BL        B|11     |010     |x      |000  |0x   |        |         |      |        |          |        |
|BR        R|00     |x       |x      |000  |0x   |        |         |      |        |          |        |
|B.cond   CB|00     |011     |x      |000  |0x   |        |         |      |        |          |        |
|CBZ      CB|11     |011     |00     |000  |0x   |        |         |      |        |          |        |
|CBNZ     CB|11     |011     |00     |000  |0x   |        |         |      |        |          |        |
|MOVK     IM|10     |100     |x      |110  |0x   |        |         |      |        |          |        |
|MOVZ     IM|00     |100     |x      |000  |0x   |        |         |      |        |          |        |










