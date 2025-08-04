import random

def getBestQSuccessor(Q, n, s_prime):
    best_Q_successor = -1
    for key, value in Q.items():
        if key[0] == n and key[1] == s_prime and value > best_Q_successor:
            best_Q_successor = value
    return best_Q_successor

def getRandomSuccessorState(): # den zufälligen Zustand könnte man auch simulativ / real erfahren OHNE Wahrscheinlichkeiten zu kennen
    rnd = random.random()
    if rnd < 0.2:
        s = 300
    elif rnd < 0.5:
        s = 350
    elif rnd < 0.9:
        s = 400
    else:
        s = 450  
    return s

def experienceReward(s, a): # den Reward könnte man auch simulativ / real erfahren und v.a. könnte er auch schwanken
    if a == 0 or s == "accepted":
        r = 0
    else:
        r = s
    return r

alpha = 0.2
N = 10
S = {}
for n in range(0, N+1):   
    S[n] = [300, 350, 400, 450, "accepted"]
A = {}
for n in range(0, N+1):
    for s in S[n]:
        A[n, s] = [0, 1]
Q = {}
for n in range(0, N + 1):
    for s in S[n]:
        for a in A[n, s]:
            Q[n, s, a] = 0
a_opt = {}
random.seed(1)

for i in range(0, 100000):
    s = getRandomSuccessorState()
    for n in range(0, N):
        a = random.choice(A[n, s])
        r = experienceReward(s, a)
        if a == 1 or s == "accepted":
            s_prime = "accepted"
        else:
            s_prime = getRandomSuccessorState() 
        Q[n, s, a] = (1 - alpha) * Q[n, s, a] + alpha * (r + 1 * getBestQSuccessor(Q, n+1, s_prime))
        s = s_prime
        
for n in range(0, N + 1):
    for s in S[n]:
        for a in A[n, s]:
            if Q[n, s, a] != 0:
                #print(f"{n}, {s}, {a}: {round(Q[n, s, a])}")
                print("Q_" + str(n) + "(" + str(s) + "," + str(a) + ") = " + str(round(Q[n, s, a], 2)))
    print()