#include <stdbool.h>
#include <stdlib.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

int mult(int, int);
int dot(int*, int*);
void train();

#define D 2
#define N 3

int X[N][D] = {{0,2}, {1,-2}, {-1,1}};
int Y[N]    = {-1, 1, 1};

int theta[D] = {0, 0};
int b = 0;

int main() { 
    train();
    printf("theta: ");
    for (int i = 0; i < D; i++) {
        printf("%d ", theta[i]);
    }
    printf("\nb: %d\n", b);
}

int mult(int m1, int m2) {
    int sum = 0;
    int mask = 1;
    int bit = 0;
    int neg = 0;

    int signMask = 0x80000000; 
    int limit = 0x4000; 

    if (signMask & m2) {
        neg = 1;
        m2 = ~m2 + 1;
    }
    if (signMask & m1) {
        neg = !neg;
        m1 = ~m1 + 1;
    }
    
    m2 = ~m2;
    
    while (mask != limit) {
        int nmask = ~mask;
        bit = ~(m2 | nmask);
        if (bit == mask) {
            sum = sum + m1;
        }
        m1 = m1 + m1;
        mask = mask + mask;
    }

    if (neg) {
        sum = ~sum + 1;
    }
    return sum;
}

int dot(int* yi, int* xij) {
    int s = 0;
    int i = 0;
    while (i != D) {
        s = s + mult(yi[i], xij[i]);
        i++;
    }
    return s;
}

void train() {
    int changed = 1;
    while (changed) {
        changed = 0;
        int i = 0;
        while (i != N) {
            int s = dot(theta, X[i]) + b;
            //s = mult(Y[i], s);
            if (mult(Y[i], s) <= 0) {
                int j = 0;
                while (j != D) {
                    theta[j] += mult(Y[i], X[i][j]);
                    j++;
                }
                b = b + Y[i];
                changed = 1;
            }
            i++;
        }
    }
}


/*
r0  = 0 (constant, never touch)
r1  = scratch / return value
r2  = scratch
r3  = scratch
r4  = loop index i
r5  = loop index j
r6  = base address pointer
r7  = function return address (jalr)
*/
