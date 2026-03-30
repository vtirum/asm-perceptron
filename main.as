	beq	0	0	train
dot	sw      0       7       retdot
        lw	0	1	theta0
	lw	0	4	savei
	lw 	4	2	X0
	sw	0	4	savei	// store i in memory, mem[1000] = i (r4)
	lw 	0	6	amult	// r6 = address of mult
	jalr 	6	7		// branch to mult, store result in r1
	add	0	1	3	// x0 * theta0
	lw 	0	1	theta1
	lw 	0	4	savei
	lw	4	2	X1
	sw	0 	3 	tx0	// save partial sum before function call
	lw 	0	6	amult
	jalr	6	7		// mult
	lw 	0	3	tx0	// restore partial sum. r1 = x1 * t1, r3 = x0 * t0
	add	1	3	3	// x0 * theta0 + x1 * theta1 / dot product
	lw 	0	1	b
	add	1	3	3	// s = x dot theta + b 	-> r3 = s
        lw      0       7       retdot
        jalr    7       6               // return to training loop
train	lw	0	1	one
	sw	0	1	change	// change = 1
loop	sw	0	0	change	// change = 0
	add	0	0	4	// int i = 0
whileN	lw	0	1	N 
	beq	4	1	endl
        sw      0       4       savei
        lw      0       5       adot
        jalr    5       7               // call dot, r3 = s
        lw      0       4       savei
	lw 	4	1	Y 	r1 = Y[i]
	add 	3	0	2	r2 = r3 = s
	lw 	0	6	amult	// r1 = Y[i] * s
	jalr 	6	7	
	beq 	1	0	update	// if y*s == 0
	lw	0	6	sign	// if y*s < 0 (sign and y*s = 1)
	nor 	1	1	2	not(y*s)
	nor 	6	6	6	not(sign)
	nor	2	6	2	nor(not(y*s), not(sign))
	beq 	2	0	skip	if sign == 0 -> positive, don't update. else just go to next line (update)
update	lw	0	4	savei	// retrieve i
	lw 	4	1	Y	*theta0;	r1 = Y[i]
	lw 	4	2	X0	r2 = X0[i]
	lw	0	3	one	r3 = 1
	beq	1	3	posY	// if (y == +1)
negY	nor	2	2	2	// if y = -1, X = ~X + 1
	add	3	2	1	// r1 = -X
	beq	0	0	1	
posY	add	0	2	1	// if y = +1, r1 = +X
	lw	0	3	theta0
	add 	3	1	3
	sw 	0	3	theta0	
	lw	0	4	savei
	lw	4	1	Y	*theta1
	lw	4	2	X1
	lw	0	6	amult
	jalr 	6	7	
	lw	0	3	theta1
	add	3	1	3	
	sw	0	3	theta1
	lw 	0	4	savei
	lw	4	1	Y 	*bias b
	lw	0	2	b 
	add	1	2	2
	sw	0	2	b	// update b
	lw	0	1	one	// set changed back to 1
	sw	0	1	change 	// end update
skip	lw	0	1	one
	lw 	0	4	savei
	add	4	1	4
	sw 	0	4	savei
	beq	0	0	whileN
endl	lw	0	1	change
	beq 	1	0	done
	beq	0	0 	loop	
done	halt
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
X0	.fill	0
	.fill 	1
	.fill 	-1
X1	.fill 	2
	.fill 	-2
	.fill 	1
Y	.fill 	-1
	.fill 	1
	.fill 	1
theta0	.fill	0
theta1	.fill	0
b	.fill 	0
one	.fill 	1
neg1 	.fill 	-1
N 	.fill 	3
D	.fill 	2
mask 	.fill	1
max     .fill   32768
savei	.fill	0
sign	.fill 	-2147483648
change 	.fill 	1
retdot  .fill   0
retmul	.fill 	0
adot	.fill 	dot
amult 	.fill 	mult
tx0	.fill 	0
