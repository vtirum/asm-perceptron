        lw      0       1       mcand
        lw      0       2       mplier
        lw      0       6       amult
        jalr    6       7
        halt
mult    sw      0       7       retmul      save return address
        add     0       0       3           sum = 0
        add     0       0       5           neg = 0
        lw      0       6       sign        if (m2 < 0)
        nor     2       2       7           r7 = ~m2
        nor     6       6       4           r4 = ~sign
        nor     7       4       7           r7 = m2 & sign
        beq     7       0       chkm1
        lw      0       5       one         neg = 1
        nor     2       2       2           m2 = ~m2
        lw      0       6       one
        add     2       6       2           m2 = -m2
chkm1   lw      0       6       sign        if (m1 < 0)
        nor     1       1       7           r7 = ~m1
        nor     6       6       4           r4 = ~sign
        nor     7       4       7           r7 = m1 & sign
        beq     7       0       prep
        beq     5       0       sneg1     neg = !neg
        add     0       0       5           neg = 0
        beq     0       0       negm1
sneg1 	lw      0       5       one         neg = 1
negm1   nor     1       1       1           m1 = ~m1
        lw      0       6       one
        add     1       6       1           m1 = -m1
prep    nor     2       2       2           m2 = ~m2
        lw      0       4       mask        mask = 1
mloop   lw      0       6       max
        beq     4       6       mend
        nor     4       4       6           nmask = ~mask
        nor     2       6       7           bit = ~(m2 | nmask)
        beq     7       4       madd
        beq     0       0       mshift
madd    add     3       1       3           sum += m1
mshift  add     1       1       1           m1 <<= 1
        add     4       4       4           mask <<= 1
        beq     0       0       mloop
mend    beq     5       0       mret        if (neg) sum = -sum
        nor     3       3       3
        lw      0       6       one
        add     3       6       3
mret    add     0       3       1           return value in r1
        lw      0       7       retmul
        jalr    7       6
mcand	.fill	-3785
mplier	.fill	12374
mask 	.fill	1
max     .fill   32768
amult   .fill   mult
retmul  .fill   0
one     .fill   1
sign    .fill   -2147483648
