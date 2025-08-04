#!/usr/bin/env python3
import sys
from math import sqrt


if len(sys.argv) != 2:
    print(f"Usage: {sys.argv[0]} filename")
    sys.exit(1)

dim = None

def var(x, y, v):
    assert 0 <= x and x <= dim-1
    assert 0 <= y and y <= dim-1
    assert 0 <= v and v <= dim-1
    return x*dim+y*dim*dim+v+1

def back(val):
    y = (val-1) // (dim*dim)
    x = (val-1-y*dim*dim) // dim
    v = val-1-y*dim*dim-x*dim
    return (x,y,v)


def verify(data):
    for x in range(dim):
        for y in range(dim):
            if data[x][y] < 1 or data[x][y] > dim:
                print(f"[V] Invalid value at {(x,y)}: is {data[x][y]}")
    for x in range(dim):
        for y in range(dim-1):
            if data[x][y] == data[x][y+1]:
                print(f"[R] Repeating value at {(x,y)}, {x,y+1}")
    for x in range(dim-1):
        for y in range(dim):
            if data[x][y] == data[x+1][y]:
                print(f"[C] Repeating value at {(x,y)}, {x+1,y}")
    n = int(sqrt(dim))
    for bx in range(n):
        for by in range(n):
            for x1 in range(n):
                for y1 in range(n):
                    for x2 in range(n):
                        for y2 in range(n):
                            if x1 == x2 and y1 == y2:
                                continue
                            if data[bx*n+x1][by*n+y1] == data[bx*n+x2][by*n+y2]:
                                print(f"[B] Repeating value at {(bx*n+x1,by*n+y1)}, {(bx*n+x2,by*n+y2)}")


def show(data):
    output = ""
    for row in data:
        output += " ".join([str(x) for x in row])
        output += "\n"
    print(output)




with open(sys.argv[1]) as f:
    while True:
        line = f.readline()
        if line.startswith("v"):
            break
    vals = [int(x) for x in line.split(" ")[1:] if int(x)>0]
    dim = int(sqrt(len(vals)))
    data = [[0 for _ in range(dim)] for _ in range(dim)]
    for val in vals:
        (x,y,v) = back(val)
        data[x][y] = v+1
    verify(data)
    if dim < 5:
        show(data)
