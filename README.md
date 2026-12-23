# LEGv8 Processor

## Goals

1. basic instructions
2. pipelinning and hazard detections
3. forwarding
4. branch prediction
5. rest of instruction


## Instruction Set

|Instruction|Type|Description                            |opcode        |phase|notes   |operateion             |assembly
|-----------|----|---------------------------------------|--------------|-----|--------|-----------------------|--------------
|ADD        |R   |add 2 regs                             |11 10001011000|1    |        |R[RW]=R[RB]+R[RA]      |ADD RW, RA, RB
|ADDS       |R   |add 2 regs & set flags                 |11 10101011000|2    |        |                       |ADDS RW, RA, RB
|ADDI       |I   |add reg & immediate                    |10 1001000100 |1    |        |R[RW]=R[RA]+I_imm      |ADD RW, RA, #imm
|ADDIS      |I   |add reg & immediate & set flags        |10 1011000100 |2    |        |                       |
|SUB        |R   |subtract 2 regs                        |11 11001011000|1    |        |                       |SUB RW, RA, RB
|SUBS       |R   |subtract 2 regs  & set flags           |11 11101011000|2    |        |                       |
|SUBI       |I   |subtract reg & immediate               |10 1101000100 |1    |        |                       |
|SUBIS      |I   |subtract reg & immediate & set flags   |10 1111000100 |2    |        |                       |
|AND        |R   |bitwise AND 2 regs                     |11 10001010000|1    |        |&                      |AND RW, RA, RB
|ANDS       |R   |bitwise AND 2 regs & set flags         |11 11101010000|2    |        |                       |
|ANDI       |I   |bitwise AND reg & immediate            |10 1001001000 |1    |        |                       |
|ANDIS      |I   |bitwise AND reg & immediate & set flags|10 1111001000 |2    |        |                       |
|ORR        |R   |bitwise OR 2 regs                      |11 10101010000|1    |        | \|                     |ORR RW, RA, RB
|ORRI       |I   |bitwise OR reg & immediate             |10 1011001000 |1    |        |                       |
|EOR        |R   |exclusive OR 2 regs                    |11 11001010000|1    |        |^                      |EOR RW, RA, RB
|EORI       |I   |exclusive OR reg & immediate           |10 1101001000 |1    |        |                       |
|LSL        |R   |logical shift left                     |11 11010011011|1    |        |R[RW]=R[RA]<<shamt     |LSL RW, RA, #shamt
|LSR        |R   |logical shift right                    |11 11010011010|1    |        |R[RW]=R[RA]>>shamt     |LSR RW, RA, #shamt
|LDUR       |D   |load unscaled double word              |11 11111000010|1    |        |R[RW]=M[R[RA]+D_imm]   |LDUR RW, [RA, #D_imm]
|LDURB      |D   |load unscaled byte                     |11 00111000010|     |        |                       |
|LDURH      |D   |load unscaled half word                |11 01111000010|     |        |                       |
|LDURW      |D   |            //Maybe not                |              |     |        |                       |
|LDURSW     |D   |load unscaled signed word              |11 10111000100|     |        |                       |
|LDXR       |D   |load exclusive double word             |11 11001000010|     |        |                       |
|STUR       |D   |store unscaled reg                     |11 11111000000|1    |        |M[R[RA]+D_imm]=R[RB]   |STUR RB, [RA, #D_imm]
|STURB      |D   |store unscaled byte                    |11 00111000000|     |        |                       |
|STURH      |D   |store unscaled half word               |11 01111000000|     |        |                       |
|STURW      |D   |store unscaled word                    |11 10111000000|     |        |                       |
|STXR       |D   |store exclusive double word            |11 11001000000|     |        |                       |
|B          |B   |branch                                 |06 000101     |1    |        |                       |B #B_imm
|BL         |B   |branch with link                       |06 100101     |2    |        |                       |BL #B_imm
|BR         |R   |branch to register                     |11 11010110000|2    |        |                       |BR RA
|B.cond     |CB  |conditional branch                     |08 01010100   |2    |        |                       |B.cond #CB_imm
|CBNZ       |CB  |conditional branch if not zero         |08 10110101   |1    |        |                       |CBNZ RB, #CB_imm
|CBZ        |CB  |conditional branch if zero             |08 10110100   |1    |        |                       |CBZ RB, #CB_imm
|MOVK       |IM  |move wide with keep                    |09 111100101  |2    |        |                       |MOVK RW, #IM_imm, LSL #N
|MOVZ       |IM  |move wide with zero                    |09 110100101  |1    |        |R[RW]={IM_imm<<(hw*16)}|MOVZ RW, #IM_imm, LSR #N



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


alu control table

0000|passB
0001|add
0010|sub
0011|and
0100|orr
0101|eor
0110|lsl
0111|lsr
1000|movk 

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