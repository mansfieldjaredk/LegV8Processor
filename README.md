# LEGv8 Processor


Instruction Set

|Instruction|Type|Description|
|-----------|----|-----------|
|ADD        |R   |           |
|ADDS       |R   |           |
|ADDI       |I   |           |
|ADDIS      |I   |           |
|SUB        |R   |           |
|SUBS       |R   |           |
|SUBI       |I   |           |
|SUBIS      |I   |           |
|AND        |R   |           |
|ANDS       |R   |           |
|ANDI       |I   |           |
|ANDIS      |I   |           |
|ORR        |R   |           |
|ORRI       |I   |           |
|EOR        |R   |           |
|EORI       |I   |           |
|LSL        |R   |           |
|LSR        |R   |           |
|LDUR       |D   |           |
|LDURB      |D   |           |
|LDURH      |D   |           |
|LDURW      |D   |           |//Maybe not
|LDURSW     |D   |           |
|LDXR       |D   |           |
|STUR       |D   |           |
|STURB      |D   |           |
|STURH      |D   |           |
|STURW      |D   |           |
|STXR       |D   |           |
|B          |B   |           |
|BL         |B   |           |
|BR         |B   |           |
|B.cond     |CB  |           |
|CBNZ       |CB  |           |
|CBZ        |CB  |           |
|MOVK       |IM  |           |
|MOVZ       |IM  |           |











Instruction Formats
|--|-----------|-----|------|-----|-----|
|R |opcode     |Rm   |shamt |Rn   |Rd   |
|--|31       21|20 16|15  10|9   5|4   0|
|--|--------------------------------
|I |
|--|
|D |
|--|
|B |
|--|
|CB|
|--|
|IW|
|--|