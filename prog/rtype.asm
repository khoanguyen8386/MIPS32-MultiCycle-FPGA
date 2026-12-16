# rtype.asm - LAB 7 program: only addi and R-type instructions
        addi $2, $0, 5        # $2 = 5
        addi $3, $0, 12       # $3 = 12
        addi $7, $3, -9       # $7 = 3
        or   $4, $7, $2       # $4 = 3 | 5 = 7
        and  $5, $3, $4       # $5 = 12 & 7 = 4
        add  $5, $5, $4       # $5 = 4 + 7 = 11
        slt  $6, $3, $4       # $6 = (12 < 7) = 0
        sub  $7, $7, $2       # $7 = 3 - 5 = -2
