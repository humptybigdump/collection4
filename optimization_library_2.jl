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
# eps: stopping criterion on the norm of the gradient
# maxiters: max numbers of gradient descent steps

function gradient_descent(f, df, x0; eps=0.0001, maxiters = 1000, p = 0.5, ls = true)

    x = copy(x0)
    
    # store initial point and evaluated function at initial point 
    trace = [x; f(x)]
    for _=1:maxiters
        
        # ======================================================
        # 1. evaluate the gradient at the point x
        d = -df(x)
        # 2. check if norm of the gradient is close enough to zero (use precision of eps). If yes break from the
        #    loop.
        if LA.norm(d) < eps
            break
        end
        # 3. Evaluate the next point x by stepping into the direction of the gradient. Use the result of the backtracking linesearch to guarantee
        #    convergence
        if ls
            d = linesearch(f, df, x, d, p = p) * d
        end
        x += p*d
        
        # ======================================================
        
        trace = hcat(trace,[x; f(x)])
        #@assert trace[end,end] <= trace[end,end-1]
    end
    return x,trace
end;



################ Exercise 3 ####################################

# f: Objective function
# df: Gradient of the objective function
# Hf: Hessian of the objective function
# x0: Initial point
# ls: Use linesearch?
# eps: Stopping criterion on the newton decrement
# maxiters: Max number of iterations

function newton_descent(f, df, Hf, x0; ls=true, eps=0.000001, maxiters=1000)
    x = copy(x0)
    trace = [x; f(x)]
    for _=1:maxiters
        Hfx = Hf(x)
        dfx = df(x)

        d = Hfx \ (-dfx)
        # print(d)
        
        nwt_decrement2 = -dfx'*d
        
        if 0.5 * nwt_decrement2 < eps
            break
        end

        if ls
            d = linesearch(f, df, x, d) * d
        end
        x += d
        trace = hcat(trace, [x; f(x)])
    end
    return x,trace
end;


################ Exercise 5 ####################################

# g: Inequality constraint g(x) < 0
# dg: Gradient of the inequality constraint
# Hg: Hessian of the inequality constraint
function log_barrier(g, dg, Hg)
# ===============================================================================
    # Implement the log barrier function b(x) (without 1/t scaling factor) for the constraint function g(x). 
    # We could accidentally cross the barrier during descent steps. Return Inf when the barrier is crossed.
    b(x) = g(x) > 0 ? Inf : -log(-g(x))
    # Implement the gradient db(x) and hessian Hb(x) of the log barrier function.
    db(x) = -dg(x) / g(x)
    # Hb(x) = 1
    Hb(x) = ((dg(x) * dg(x)') / (g(x))^2) - (Hg(x) / g(x))
# ===============================================================================
    return b,db,Hb
end


# Interior Point Method in combination with log barrier and the Newton Method
# f: Objective function
# df: Gradient vector of the objective function
# Hf: Hessian matrix of the objective function
# x0: Initial point. Must be an interior point of the feasible set
# g: Array of inequality constraints g_i(x) < 0
# dg: Array with the gradient of the inequality constraints
# Hg: Array with the Hessian of the inequality constraints
# initial_barrier: initial scaling of barrier function
# barrier_increase: Factor by how much to increase the barrier in every outer iteration
# maxiters: maximum number of outer iterations
# inner_maxiters: maximum number of inner iterations (within descent method)
# ls: Use linesearch?
# eps_barrier: Stopping criterion

function ipm(f, df, Hf, x0; g=[], dg=[], Hg=[],
             initial_barrier = 1.0, barrier_increase = 2.0,
             maxiters=100, inner_maxiters=100,
             ls=true, eps_barrier=0.0001)

    glen = length(g) # number of constraints
    barr = Vector(undef, glen) # vector storing barrier functions of all constraints g_j(x) < 0
    dbarr = Vector(undef, glen) # vector storing gradients of barrier functions of all constraints g_j(x) < 0
    Hbarr = Vector(undef, glen) # vector storing hessian matricies of barrier functions of all constraints g_j(x) < 0
# ===============================================================================
    # 1. Fill barr, dbarr and Hbarr
    
    for i in 1:glen
        barr[i],dbarr[i],Hbarr[i] = log_barrier(g[i], dg[i], Hg[i])
    end

    # 2. Extend f, with the log barrier scaled by 1/t. Implement also the gradient and Hessian of the extended objective
    # function. Use closure functions.
    t = initial_barrier
    ftilde(x)  = f(x)  + sum([bb(x) for bb in barr]) / t
    dftilde(x) = df(x) + sum([dbb(x) for dbb in dbarr]) / t
    Hftilde(x) = Hf(x) + sum([Hbb(x) for Hbb in Hbarr]) / t
    
    # 3. Solve with the Newton Method and increasingly tighten the barrier using barrier_increase.
    # Break the outer iteration if the solution does not change any more within the required precision ε
    x = copy(x0)
    #trace = [x; ftilde(x);0] # or trace = [x; f(x)]
    trace = [x; f(x);0]
    for _ = 1:maxiters # Outer Iteration
        x, t_nwt = newton_descent(ftilde, dftilde, Hftilde, x;
                             ls=ls, eps=eps_barrier, maxiters=inner_maxiters) # Inner Iteration
        #trace = hcat(trace, [x; ftilde(x);size(t_nwt,2)]) 
        trace = hcat(trace, [x; f(x);size(t_nwt,2)]) 
        # or trace = hcat(trace, [x; f(x)])
        if LA.norm(trace[1:end-2,end-1] - x) < eps_barrier
            break
        end
        t *= barrier_increase
    end
# ===============================================================================
    return x,trace
end




################ Exercise 6 ####################################

# Find a valid admissible solution for the Interior Point Method
# x0: Initial point.
# g: Array of inequality constraints g_i(x) < 0
# dg: Array with the gradient of the inequality constraints
# maxiters: Maximum number of iterations
# eps_barrier: Minimum distance of the solution from the barrier

function ipm_admissible(x0; g=[], dg=[], initial_barrier = 1.0, barrier_increase = 2.0, maxiters = 100, 
        inner_maxiters = 100, eps_barrier=0.0001)
    
    glen = length(g)
    xlen = length(x0)

# ===============================================================================
    # 1. Find the initial s
    #    Add 10% of |max_i(g_i(x0))| to ensure that we start with an interior point
    s = maximum([g[i](x0) for i=1:glen])
    println(s)
    s += abs(s) * 0.1

    # 2. The optimization problem to be solved is "min_y s" for y = (x,s).
    f(y) = y[end]
    df(y) = [zeros(xlen); 1]

    # 3. Define the constraints with the slack variable s as follows: g_i(x) - s < 0
    gg = Vector(undef, glen)
    dgg = Vector(undef, glen)
    for i in 1:glen
        gg[i] = y -> g[i](y[1:end-1]) - y[end]
        dgg[i] = y -> [dg[i](y[1:end-1]); -1]
    end

    # 4. Use the interior point method to solve the optimization problem
    #    Stop the outer iterations as soon as an admissible solution has been found.
    #    Use gradient descent for the inner iterations in order to avoid very large hessians (due to small gradients)
    #    that cannot be inverted. Stop the outer loop if the solution x_k of the inner iteration is already an admissible
    #    point.

    barr = Vector(undef, glen)
    dbarr = Vector(undef, glen)
    for i in 1:glen
        barr[i],dbarr[i],_ = log_barrier(gg[i], dgg[i],nothing) # ignore the hessian
    end

    t = initial_barrier
    # Construct ftilde
    ftilde(x)  = f(x)  + sum([bb(x) for bb in barr]) / t
    dftilde(x) = df(x) + sum([dbb(x) for dbb in dbarr]) / t

    # Minimize ftilde
    # Stop when an admissible solution has been found.
    y = [x0; s]
    counter = 0
    for i=1:maxiters
        # Have an admissible solution
        if y[end] < -eps_barrier
            break
        end

        # Tighten the barrier
        t = t * barrier_increase
        y,trace = gradient_descent(ftilde, dftilde, y; eps=0.0001, maxiters = inner_maxiters, p = 0.5)
        if(size(trace,2) == inner_maxiters)
            println("Maximum number of inner iterations reached!")
        end
        counter = counter + 1
    end

    if(counter == maxiters)
        println("Maximum number of outer iterations reached!")
    end
    
    # 5. Notify the user if no admissible point could be found
    #    Note that the case s = 0 will in practice not hold due to numerical imprecisions. Use abs(s) <= eps_barrier instead!

    if abs(y[end]) <= eps_barrier
        error("Problem has an admissible solution, but no interior point")
    end

    # No admissible solution
    if y[end] > 0
        error("Problem has no admissible interior point")
    end

    # 6. Return the interior point
    return y[1:end-1]
# ===============================================================================
end;


