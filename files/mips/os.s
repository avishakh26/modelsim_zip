.text
main:
    addi $29,$0,400
    li $8, 12
    sw $8, 0($0)
    li $8, 45
    sw $8, 4($0)
    li $8, 7
    sw $8, 8($0)
    li $8, 89
    sw $8, 12($0)
    li $8, 23
    sw $8, 16($0)
    li $8, 56
    sw $8, 20($0)
    li $8, 3
    sw $8, 24($0)
    li $8, 71
    sw $8, 28($0)
    li $8, 34
    sw $8, 32($0)
    li $8, 60
    sw $8, 36($0)
    jal findmax
    sw $2, 40($0)
    jal findmin
    sw $2, 44($0)
    jal findmean
    sw $2, 48($0)
done:
    j done
findmax:
    lw $2, 0($0)
    li $8, 4
    li $9, 40
maxloop:
    beq $8, $9, maxend
    lw $10, 0($8)
    slt $11, $2, $10
    beq $11, $0, maxnext
    add $2, $10, $0
maxnext:
    addi $8, $8, 4
    j maxloop
maxend:
    jr $31
findmin:
    lw $2, 0($0)
    li $8, 4
    li $9, 40
minloop:
    beq $8, $9, minend
    lw $10, 0($8)
    slt $11, $10, $2
    beq $11, $0, minnext
    add $2, $10, $0
minnext:
    addi $8, $8, 4
    j minloop
minend:
    jr $31
findmean:
    addi $29, $29, -4
    sw $31, 0($29)
    li $4, 0
    li $8, 0
    li $9, 40
sumloop:
    beq $8, $9, sumend
    lw $10, 0($8)
    add $4, $4, $10
    addi $8, $8, 4
    j sumloop
sumend:
    jal divide
    lw $31, 0($29)
    addi $29, $29, 4
    jr $31
divide:
    add $8, $4, $0
    li $9, 10
    li $10, 0
dloop:
    sub $8, $8, $9
    bgez $8, increment_quotient
    j end_division
increment_quotient:
    addi $10, $10, 1
    j dloop
end_division:
    add $2, $10, $0
    jr $31
