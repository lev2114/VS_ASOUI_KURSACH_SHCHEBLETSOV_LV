; Input in 0.1 V units. LED is a pseudo-instruction.
poll: LD 254
CMP 32
BLT one
CMP 34
BLT two
CMP 36
BLT three
CMP 38
BLT four
LED 31
JMP poll
one: LED 1
JMP poll
two: LED 3
JMP poll
three: LED 7
JMP poll
four: LED 15
JMP poll
