# memfile.asm - test program (same as Lecture 9): writes 7 to address 84
main:   addi $2, $0, 5        # $2 = 5
        addi $3, $0, 12       # $3 = 12
        addi $7, $3, -9       # $7 = 3
        or   $4, $7, $2       # $4 = 3 | 5 = 7
        and  $5, $3, $4       # $5 = 12 & 7 = 4
        add  $5, $5, $4       # $5 = 4 + 7 = 11
        beq  $5, $7, end      # not taken
        slt  $4, $3, $4       # $4 = (12 < 7) = 0
        beq  $4, $0, around   # taken
        addi $5, $0, 0        # skipped
around: slt  $4, $7, $2       # $4 = (3 < 5) = 1
        add  $7, $4, $5       # $7 = 1 + 11 = 12
        sub  $7, $7, $2       # $7 = 12 - 5 = 7
        sw   $7, 68($3)       # mem[80] = 7
        lw   $2, 80($0)       # $2 = mem[80] = 7
        j    end              # jump to end
        addi $2, $0, 1        # skipped
end:    sw   $2, 84($0)       # mem[84] = 7
halt:   j    halt         # LAB 11: stop here (the FPGA keeps running)
