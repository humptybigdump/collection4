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
    # implement the while loop where α is reduced by p using the Armijo Condition as stopping criterion
    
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
        # 1. evaluate the gradient at the point x
        d = -∇f(x)
        
        # 2. check if norm of the gradient is close enough to zero (use precision of ϵ). If yes break from the
        #    loop.
        if LA.norm(d) < ϵ
            break
        end
        # 3. Evaluate the next point x by stepping into the direction of the gradient. Use the result of the backtracking linesearch to guarantee
        #    convergence
        d = linesearch(f, ∇f, x, d, p = p) * d
        x += d
        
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
        Hfx = Hf(x)
        dfx = df(x)
        
        d = Hfx \ (-dfx)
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
# eps: Stopping criterion
# newton: use newton or gradient descent?
function ipm(f, df, Hf, x0; g=[], dg=[], Hg=[],
             initial_barrier = 1.0, barrier_increase = 2.0,
             maxiters=100, inner_maxiters=100,
             ls=true, eps=0.0001, newton = true)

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
    gap_trace = glen/t
    trace = [x; ftilde(x);0] # or trace = [x; f(x)]
    for _ = 1:maxiters # Outer Iteration
        if(newton)
            x, t_nwt = newton_descent(ftilde, dftilde, Hftilde, x;
                             ls=ls, eps=eps, maxiters=inner_maxiters) # Inner Iteration
        else
            x, t_nwt = gradient_descent(ftilde, dftilde, x; ϵ=eps, maxiters = inner_maxiters, p = 0.5) # Inner Iteration
        end
        trace = hcat(trace, [x; ftilde(x);size(t_nwt,2)]) # or trace = hcat(trace, [x; f(x)])
        gap_trace = [gap_trace; glen/t]
        
        #if LA.norm(trace[1:end-2,end-1] - x) < eps
        if glen/t < eps
            break
        end
        t *= barrier_increase
    end
# ===============================================================================
    return x,trace, gap_trace
end



################ Exercise 6 ####################################

# Find a valid admissible solution for the Interior Point Method
# x0: Initial point.
# g: Array of inequality constraints g_i(x) < 0
# dg: Array with the gradient of the inequality constraints
# maxiters: Maximum number of iterations
# eps: Minimum distance of the solution from the barrier

function ipm_admissible(x0; g=[], dg=[], initial_barrier = 1.0, barrier_increase = 2.0, maxiters = 100, 
        inner_maxiters = 100, eps=0.0001)
    
    glen = length(g)
    xlen = length(x0)

# ===============================================================================
    # 1. Find the initial s
    #    Add 10% of |max_i(g_i(x0))| to ensure that we start with an interior point
    s = maximum([g[i](x0) for i=1:glen])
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
        if y[end] < -eps
            break
        end

        # Tighten the barrier
        t = t * barrier_increase
        y,trace = gradient_descent(ftilde, dftilde, y; ϵ=0.0001, maxiters = inner_maxiters, p = 0.5)
        if(size(trace,2) == inner_maxiters)
            println("Maximum number of inner iterations reached!")
        end
        counter = counter + 1
    end

    if(counter == maxiters)
        println("Maximum number of outer iterations reached!")
    end
    
    # 5. Notify the user if no admissible point could be found
    #    Note that the case s = 0 will in practice not hold due to numerical imprecisions. Use abs(s) <= eps instead!

    if abs(y[end]) <= eps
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


################ Exercise 7 ####################################


# Solving a problem with equality constraints Ax = b using constraint elimination and interior point method

# f: Objective function
# df: Gradient vector of the objective function
# Hf: Hessian matrix of the objective function
# g: Array of inequality constraints g_i(x) < 0
# dg: Array with the gradient of the inequality constraints
# Hg: Array with the Hessian of the inequality constraints
# A: matrix for equality constraints Ax = b
# b: vector for equality constraints Ax = b
# barrier_increase: Factor by how much to increase the barrier in every outer iteration
# maxiters: maximum number of outer iterations
# inner_maxiters: maximum number of inner iterations (within descent method)
# eps: Stopping criterion

function ConstraintElimination_ipm(f,df,Hf,A,b;g=[],dg=[],Hg=[],eps = 0.0001, barrier_increase = 2.0,
                                    maxiters = 100, inner_maxiters = 100)

    nx = size(A,2) # dimensions of the original problem
    nz = nx - LA.rank(A) # dimensions of the unconstrained problem
    
    # vectors for transformed positivity constraints --> entry gg[i] is a function depending on z (variable of the
    # problem where equality constraints are removed)
    
    ng = size(g,1)
    gg = Vector(undef, ng)
    dgg = Vector(undef, ng)
    Hgg = Vector(undef, ng)
    
    # trace of interior point method -> to be modified
    trace = 1
    
# ===============================================================================
    
    # 1. Find initial admissible solution for, the equality constraints
    x0 = A \ b
    F = LA.nullspace(A)
    
    # 3. Construct new objective functions, its gradient and Hessian 
    # Concerning the gradient and Hessian: Beware that you now derive for z and have to respect the chain rule!
    obj(z) = f(F * z + x0)
    dobj(z) = (df(F * z + x0)' * F)'
    Hobj(z) = (Hf(F * z + x0)' * F)' * F
    
    # 4. Transform the inequality constraints, their gradients and Hessians to be functions of Fz + x0
    for i in 1:ng
        gg[i] = z -> g[i](F * z .+ x0)
        dgg[i] = z -> (dg[i](F * z .+ x0)' * F)'
        Hgg[i] = z -> (Hg[i](F * z .+ x0) * F)' * F
    end

    # 5. Randomly initialize z and find an admissible interior point for the transformed problem
    z0 = rand(nz)
    z_adm = ipm_admissible(z0; g=gg, dg=dgg, maxiters = 1000, eps=eps, inner_maxiters = 100,
                               barrier_increase = barrier_increase)
    
    # 6. use the admissible interior point to solve the transformed problem
    zstar, trace = ipm(obj, dobj, Hobj, z_adm, g = gg, dg = dgg, Hg = Hgg, barrier_increase = barrier_increase)
    
    # 7. reconstruct the solution of the original problem
    xstar = F * zstar + x0
    
# ===============================================================================
    return xstar, trace
    
end