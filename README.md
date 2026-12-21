# LEGv8 Processor

## Goals

1. basic instructions
2. pipelinning and hazard detections
3. forwarding
4. branch prediction
5. rest of instruction


## Instruction Set

|Instruction|Type|Description                            |opcode        |phase|
|-----------|----|---------------------------------------|--------------|-----|
|ADD        |R   |add 2 regs                             |11 10001011000|1    |
|ADDS       |R   |add 2 regs & set flags                 |11 10101011000|2    |
|ADDI       |I   |add reg & immediate                    |10 1001000100 |1    |
|ADDIS      |I   |add reg & immediate & set flags        |10 1011000100 |2    |
|SUB        |R   |subtract 2 regs                        |11 11001011000|1    |
|SUBS       |R   |subtract 2 regs  & set flags           |11 11101011000|2    |
|SUBI       |I   |subtract reg & immediate               |10 1101000100 |1    |
|SUBIS      |I   |subtract reg & immediate & set flags   |10 1111000100 |2    |
|AND        |R   |bitwise AND 2 regs                     |11 10001010000|1    |
|ANDS       |R   |bitwise AND 2 regs & set flags         |11 11101010000|2    |
|ANDI       |I   |bitwise AND reg & immediate            |10 1001001000 |1    |
|ANDIS      |I   |bitwise AND reg & immediate & set flags|10 1111001000 |2    |
|ORR        |R   |bitwise OR 2 regs                      |11 10101010000|1    |
|ORRI       |I   |bitwise OR reg & immediate             |10 1011001000 |1    |
|EOR        |R   |exclusive OR 2 regs                    |11 11001010000|1    |
|EORI       |I   |exclusive OR reg & immediate           |10 1101001000 |1    |
|LSL        |R   |logical shift left                     |11 11010011011|1    |
|LSR        |R   |logical shift right                    |11 11010011010|1    |
|LDUR       |D   |load unscaled double word              |11 11111000010|1    |
|LDURB      |D   |load unscaled byte                     |11 00111000010|     |
|LDURH      |D   |load unscaled half word                |11 01111000010|     |
|LDURW      |D   |            //Maybe not                |              |     |
|LDURSW     |D   |load unscaled signed word              |11 10111000100|     |
|LDXR       |D   |load exclusive double word             |11 11001000010|     |
|STUR       |D   |store unscaled reg                     |11 11111000000|1    |
|STURB      |D   |store unscaled byte                    |11 00111000000|     |
|STURH      |D   |store unscaled half word               |11 01111000000|     |
|STURW      |D   |store unscaled word                    |11 10111000000|     |
|STXR       |D   |store exclusive double word            |11 11001000000|     |
|B          |B   |branch                                 |06 000101     |1    |
|BL         |B   |branch with link                       |06 100101     |2    |
|BR         |B   |branch to register                     |11 11010110000|2    |
|B.cond     |CB  |conditional branch                     |08 01010100   |2    |
|CBNZ       |CB  |conditional branch if not zero         |08 10110101   |1    |
|CBZ        |CB  |conditional branch if zero             |08 10110100   |1    |
|MOVK       |IM  |move wide with keep                    |09 111100101  |2    |
|MOVZ       |IM  |move wide with zero                    |09 110100101  |1    |



## Instruction Formats

R
|Opcode                          |RB            |shamt            |RA            |RW            |
|--------------------------------|--------------|-----------------|--------------|--------------|
|31                            21|20          16|15             10|09          05|04          00|

I
|Opcode                       |Immediate 12'b zero extend         |RA            |RW            |
|-----------------------------|-----------------------------------|--------------|--------------|
|31                         22|21                               10|09          05|04          00|

D (load)
|Opcode                          |Immediate 9'b sign extend |Op   |RA            |RW            |
|--------------------------------|--------------------------|-----|--------------|--------------|
|31                            21|20                      12|11 10|09          05|04          00|

D (store)
|Opcode                          |Immediate 9'b sign extend |Op   |RA            |RB            |
|--------------------------------|--------------------------|-----|--------------|--------------|
|31                            21|20                      12|11 10|09          05|04          00|

B
|Opcode           |Branch Offset Immediate 26'b sign extend shift left 2                        |
|-----------------|-----------------------------------------------------------------------------|
|31             26|25                                                                         00|

CBZ & CBNZ
|Opcode                 |Branch offset Immediate 19'b sign extend shift left 2   |RB            |
|-----------------------|--------------------------------------------------------|--------------|
|31                   24|23                                                    05|04          00|

B.cond
|Opcode                 |Branch Offset Immediate 19'b sign extend shift left 2   |cond 4'b      |
|-----------------------|--------------------------------------------------------|--------------|
|31                   24|23                                                    05|04          00|

IM
|Opcode                    |hw   |Immediate 16'b zero extend shift 16*hw         |RW            |
|--------------------------|-----|-----------------------------------------------|--------------|
|31                      23|22 21|20                                           05|04          00|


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