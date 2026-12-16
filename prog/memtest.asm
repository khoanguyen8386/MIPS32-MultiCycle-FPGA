# memtest.asm - LAB 8a program: addi, R-type, sw and lw
        addi $2, $0, 5        # $2 = 5
        addi $3, $0, 12       # $3 = 12
        sw   $3, 80($0)       # mem[80] = 12
        sw   $2, 76($3)       # mem[12+76 = 88] = 5
        lw   $4, 80($0)       # $4 = mem[80] = 12
        lw   $5, 88($0)       # $5 = mem[88] = 5
        sub  $6, $4, $5       # $6 = 12 - 5 = 7
        sw   $6, 84($0)       # mem[84] = 7
