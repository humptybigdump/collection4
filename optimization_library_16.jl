import LinearAlgebra
LA = LinearAlgebra

################### Exercise 2 ####################

# f: objective function
# df: gradient of the objective function
# x: current point
# d: step direction
# p: step size reduction p∈(0,1)
# beta: minimum downward slope is -beta*df(x)


function linesearch(f, df, x, d; p=0.5, beta = 1.0*10^-4)
    # initialize step length factor
    alpha = 1.0
    
    # ======================================================   
    # update step length until Armijo Condition is fulfilled
    while f(x + alpha*d) >  f(x) + beta * df(x)' * (alpha*d)
        alpha = alpha*p
    end
    # ======================================================
    
    return alpha
end;


# f: objective function
# df: gradient of the objective function
# x0: initial point
# ε: stopping criterion on the norm of the gradient
# maxiters: max numbers of gradient descent steps

function gradient_descent(f, df, x0; eps=0.0001, maxiters = 1000, p = 0.5, ls=true)

    x = copy(x0)
    
    # store initial point and evaluated function at initial point 
    trace = [x; f(x)]
    for _=1:maxiters
        
        # ======================================================
        # 1. evaluate the descent step direction at the point x
        d = -df(x)
        # 2. check if norm of the gradient is close enough to zero (use precision of eps). If yes break from the
        #    loop.
        if LA.norm(d) < eps
            break
        end
        # 3. Evaluate the next point x by stepping into the descent direction.
        # Use the result of the backtracking linesearch to guarantee convergence.
        if ls
            d = linesearch(f, df, x, d, p = p) * d
        end
        x += d
        
        # ======================================================
        
        trace = hcat(trace,[x; f(x)])
        @assert trace[end,end] <= trace[end,end-1]
    end
    return x,trace
end;