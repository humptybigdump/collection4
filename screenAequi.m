minVal = 5
maxVal = 150
Samples = 200
v1 = minVal:(maxVal - minVal)/(Samples-1):maxVal
v2 = linspace(minVal,maxVal,Samples)
v3 = logspace(minVal,maxVal,Samples)
