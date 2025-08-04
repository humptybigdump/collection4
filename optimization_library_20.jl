import LinearAlgebra
LA = LinearAlgebra


################### Exercise 2 ####################

# f: objective function
# ∇f: gradient of the objective function
# x: current point
# d: step direction
# p: step size reduction p∈(0,1)
# β: minimum downward slope is -β∇f(x)


function linesearch(f, ∇f, x, d; p=0.5, β = 1.0*10^-4)
    # initialize step length factor
    α = 1.0   
    
    # ======================================================   
    # update step length until Armijo Condition is fulfilled
    while f(x + α*d) >  f(x) + β * ∇f(x)' * (α*d)
        α = α*p
    end
    # ======================================================
    
    return α
end;


# f: objective function
# ∇f: gradient of the objective function
# x0: initial point
# ε: stopping criterion on the norm of the gradient
# maxiters: max numbers of gradient descent steps

function gradient_descent(f, ∇f, x0; ϵ=0.0001, maxiters = 1000, p = 0.5)

    x = copy(x0)
    
    # store initial point and evaluated function at initial point 
    trace = [x; f(x)]
    for _=1:maxiters
        
        # ======================================================
        # 1. evaluate the descent step direction at the point x
        d = -∇f(x)
        # 2. check if norm of the gradient is close enough to zero (use precision of ϵ). If yes break from the
        #    loop.
        if LA.norm(d) < ϵ
            break
        end
        # 3. Evaluate the next point x by stepping into the descent direction.
        # Use the result of the backtracking linesearch to guarantee convergence.
        x += linesearch(f, ∇f, x, d, p = p) * d
        
        # ======================================================
        
        trace = hcat(trace,[x; f(x)])
        @assert trace[end,end] <= trace[end,end-1]
    end
    return x,trace
end;



################ Exercise 3 ####################################

# f: Objective function
# df: Gradient of the objective function
# Hf: Hessian of the objective function
# x0: Initial point
# ls: Use linesearch?
# ε: Stopping criterion on the newton decrement
# maxiters: Max number of iterations

function newton_descent(f, df, Hf, x0; ls=true, eps=0.000001, maxiters=1000)
    x = copy(x0)
    trace = [x; f(x)]
    
    for _=1:maxiters
        # hint for divison operator in Julia: inverse divide
        # inv(A)*x equivalent to A \ x
        d = Hf(x) \ (-df(x))
        if ls
            d = linesearch(f, df, x, d) * d
        end

        nwt_decrement2 = -df(x)'*d
        if 0.5*nwt_decrement2 < eps
            break
        end
        
        x += d
        trace = hcat(trace, [x; f(x)])
    end
    return x,trace
end;