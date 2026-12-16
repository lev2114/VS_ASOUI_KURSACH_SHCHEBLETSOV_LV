; A[0..4], B[5..9], sum at 10
LDI 0
ST 10
loop: LDX 0
MULX 5
ADD 10
ST 10
INCX
CMPX 5
BLT loop
HALT
