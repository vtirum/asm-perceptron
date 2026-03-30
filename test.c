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
    int mcand = -3785;
    int mplier = 12374; 
    printf("product: %d\n", mcand * mplier);

    int sum = mult(mplier, mcand);

    printf("result:  %d\n", sum);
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

int dot(int* a, int* b) {
    int s = 0;
    int i = 0;
    while (i != D) {
        s = s + mult(a[i], b[i]);
    }
    return s;
}

void train() {
    int changed = 1;
    while (changed) {
        for (int i = 0; i < N; i++) {
            int s = dot(theta, X[i]);
            s += b;
            s = mult(Y[i], s);
            if (s <= 0) {
                for (int j = 0; j < D; j++) {
                    int r = mult(Y[i], X[i][j]);
                    theta[j] = theta[j] + r;
                }
                b = b + Y[i];
                changed = 1;
            }
        }
    }
}
