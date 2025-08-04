import sys

with open(sys.argv[1]) as f:
    lines = filter(lambda x: x.startswith("-") or x.startswith("1"), f.readlines())
    lines = [[int(y) for y in x.strip().split(" ")] for x in lines]

for line in lines:
    print([x for x in line if x > 0 and int(sys.argv[2]) <= x and x <= int(sys.argv[3])])
