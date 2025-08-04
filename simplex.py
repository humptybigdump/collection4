def findPivotColumn():
    minEntry = float('inf')
    pivotColumn = float('inf')
    for i in range(0, noVariables):
        if c[i] < minEntry and c[i] < 0:
            minEntry = c[i]
            pivotColumn = i
    return pivotColumn

def findPivotRow():
    minQuotient = float('inf')
    pivotRow = float('inf')
    for i in range(0, noConstraints):
        if A[i][pivotColumn] > 0 and b[i] / A[i][pivotColumn] < minQuotient:
            minQuotient = b[i] / A[i][pivotColumn]
            pivotRow = i
    return pivotRow

def pivotize():
    aux = basisVariables[pivotRow] 
    basisVariables[pivotRow] = nonBasisVariables[pivotColumn]
    nonBasisVariables[pivotColumn] = aux
    pivotElement = A[pivotRow][pivotColumn]

    A_new = []
    for i in range(0, noConstraints):
        A_new.append([])
        for j in range(0, noVariables):
            A_new[i].append(A[i][j] - A[i][pivotColumn] * A[pivotRow][j] / pivotElement)
    for i in range(0, noConstraints):
        A_new[i][pivotColumn] = -A[i][pivotColumn] / pivotElement
    for j in range(0, noVariables):
        A_new[pivotRow][j] = A[pivotRow][j] / pivotElement
    A_new[pivotRow][pivotColumn] = 1 / A[pivotRow][pivotColumn]
    
    b_new = []
    for i in range(0, noConstraints):
        b_new.append(b[i] - b[pivotRow] * A[i][pivotColumn] / pivotElement)
    b_new[pivotRow] = b[pivotRow] / pivotElement
    
    c_new = []
    for j in range(0, noVariables):
        c_new.append(c[j] - c[pivotColumn] * A[pivotRow][j] / pivotElement)
    c_new[pivotColumn] = -c[pivotColumn] / pivotElement
    
    z_new = z - c[pivotColumn] * b[pivotRow] / pivotElement
    
    return [basisVariables, nonBasisVariables, A_new, b_new, c_new, z_new]

def printTableau():
    print("\nTableau:")
    print("\t\t", end =" ")
    for j in range(0, noVariables):
        print(str(nonBasisVariables[j]) + "\t".expandtabs(5), end =" ")
    print()
    print("----------------------------------")
    print("z" + "\t", end =" ")
    print("|" + "\t", end =" ")
    for j in range(0, noVariables):
        print(str(c[j]) + "\t", end =" ")
    print("|" + "\t", end =" ")
    print(z)
    print("----------------------------------")
    for i in range(0, noConstraints):
        print(str(basisVariables[i]) + "\t", end =" ")
        print("|" + "\t", end =" ")
        for j in range(0, noVariables):
            print(str(A[i][j]) + "\t", end =" ")
        print("|" + "\t", end =" ")
        print(b[i])

#nonBasisVariables = ["x1", "x2"]
#c = [3, 2]
#A = [[1, 0], [1, 3], [2, 1]]
#b = [4, 15, 10]

#Primale Entartung
#nonBasisVariables = ["x1", "x2", "x3", "x4"]
#c = [0.75, -20, 0.5, -6]
#A = [[0.25, -8, -1, 9], [0.5, -12, -0.5, 3], [0, 0, 1, 0]]
#b = [0, 0, 1]

#Duale Entartung
#nonBasisVariables = ["x1", "x2", "x3"]
#c = [6, 9, 16]
#A = [[1, 0, 0], [1, 1, 2], [0, 3, 4]]
#b = [2, 4, 6]

nonBasisVariables = ["x1", "x2", "x3"]
c = [6, 12, 4]
A = [[2, 2, 0], [1, 4, 4]]
b = [5,7]

#Klee-Minty-Würfel
#nonBasisVariables = ["x1", "x2", "x3"]
#c = [4, 2, 1]
#A = [[1, 0, 0], [4, 1, 0], [8, 4, 1]]
#b = [5, 25, 125]
z = 0

noVariables = len(c)
noConstraints = len(b)
basisVariables = []
for i in range(0, noConstraints):
    basisVariables.append("x" + str(i+1+noVariables))
for i in range(0, noVariables):
    c[i] = -c[i]

printTableau()
while min(c) < 0:
    pivotColumn = findPivotColumn()
    pivotRow = findPivotRow()
    [basisVariables, nonBasisVariables, A, b, c, z] = pivotize()
    printTableau()