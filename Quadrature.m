classdef Quadrature
    % Class collecting all kinds of methods concerning quadrature.

    methods (Static)

        function [x_n, w_n] = gauss_points_weights(alpha_n, beta_n, int_w)
            %
            % Compute Gaussian quadrature points and weights using the method
            % of Golub/Welsh (Math. Comp. 23, 1969).
            %
            % The method uses the three term recurrence relation for the
            % orthogonal polynomials q_n underlying the quadrature rule
            %
            % q_{n+1}(x) = ( x - alpha_n ) q_n(x) - beta_n^2 q_{n-1}(x)
            % 
            % with inital values q_{-1}(x) = 0, q_0(x) = 1.
            %
            % The final parameter is int_w = \int_a^b \omega(x) dx for the weight function \omega.
            %
            % The function returns a row vector x_n of quadrature points and a row vector w_n of
            % quadrature weights, both of length N+1.
            
            J = diag(alpha_n) + diag(beta_n,1) + diag(beta_n,-1);
            
            [V,D] = eig(J);
            
            x_n = diag(D).';
            w_n = abs(V(1,:)).^2 * int_w;        
        end


        function [x, w] = gauss_legendre(N, a, b)
            %
            % Computes an N+1 point Gauss-Legendre rule on the interval (a, b).
            %
            % The recurrence relation for Legendre polynomials on (-1, 1) is
            % 
            % q_{n+1}(x) = x q_n(x) - n^2 / (2n-1) / (2n+1) q_{n-1}(x)
            %
            % Thus we have alpha_n = 0, beta_n = n / ((2n-1)*(2n+1))^{1/2}.
            %
            % For standard Gauss-Legendre quadrature, the integration interval is (-1, 1), the 
            % weight function is omega = 1, thus int_w = 2.
            %
            % Finally the points need to be translated and the weights to be scaled for the interval
            % (a, b).
            %
            
            % Compute coefficients of 3 term recurrence relation
            n = 1:N;
            alpha_n = zeros(1, N+1);
            beta_n = n ./ sqrt((2*n-1) .* (2*n+1));
            
            % Compute points/weights for interval (-1, 1)
            [x, w] = Quadrature.gauss_points_weights(alpha_n, beta_n, 2);
            
            % Scale for (a, b)
            x = a + (b-a) / 2 * (1 + x);
            w = (b-a)/2 * w;
        end


        function [x, w] = gauss_laguerre(N)
            %
            % Computes the N+1 point Gauss-Laguerre rule on the interval (0, infty).
            %
            % The recurrence relation for Laguerre polynomials is
            % 
            % -1/(n+1) x q_n(x) = q_{n+1}(x) - (2n+1)/(n+1) q_n(x) + n/(n+1) q_{n-1}(x)
            %        - x q_0(x) = q_1(x) - q_0(x)
            %
            % Thus we have alpha_n = 2n-1, beta_n = ((n-1)*(n+1))^{1/2}.
            % 
            % The weight function is omega(x) = e^{-x}, thus int_w = 1.
            %
            
            % Compute coefficients of 3 term recurrence relation
            n = 1:N+1;
            alpha_n = (2*n-1);
            beta_n = n;
            beta_n = beta_n(1:end-1);
            
            % Compute points/weights 
            [x, w] = Quadrature.gauss_points_weights(alpha_n, beta_n, 1);
        end


        function [alpha_n, beta_n] = mod_cheb_alg(a_n, b_n, nu_n)
            %
            % Compute the coefficients alpha_n, beta_n used in the three term recurrence relation for a family
            % of orthogonal polynomials
            % 
            % q_{n+1}(x) = ( x - alpha_n ) q_n(x) - beta_n^2 q_{n-1}(x)
            % 
            % with inital values q_{-1}(x) = 0, q_0(x) = 1.
            %
            % The algorithm uses the recurrence coefficients a_n, b_n for a different sequence of polynomials 
            % and the moments nu_n of these polynomials according to the modified Chebychev algorithm
            % (See Gautschi SIAM J. SCI. STAT. COMPUT. 3, 1982, for an exposition).
            %
            % The vectors a_n, b_n and nu_n should all have length 2*N (n = 0,...,2*N-1) if the 
            % first N coefficients (n = 0,...,N-1) are to be computed.

            n = length(nu_n)/2;

            sigma_k_min_1 = zeros(1, 2*n);
            sigma_k = nu_n;
            sigma_k_plus_1 = zeros(1, 2*n);
            alpha_n = zeros(1, n);
            beta_n = zeros(1, n);

            alpha_n(1) = a_n(1) + nu_n(2) / nu_n(1);
            beta_n(1) = nu_n(1);

            for k=1:n-1
                l_range = k+1:2*n-k;
                sigma_k_plus_1(l_range) = ...
                    sigma_k(l_range+1) ...
                    - (alpha_n(k) - a_n(l_range)) .* sigma_k(l_range) ...
                    + b_n(l_range) .* sigma_k(l_range-1) ...
                    - beta_n(k) * sigma_k_min_1(l_range);

                alpha_n(k+1) = a_n(k+1) + sigma_k_plus_1(k+2) / sigma_k_plus_1(k+1) - sigma_k(k+1) / sigma_k(k);
                beta_n(k+1) = sigma_k_plus_1(k+1) / sigma_k(k);

                sigma_k_min_1 = sigma_k;
                sigma_k = sigma_k_plus_1;
            end

            beta_n = sqrt(beta_n(2:end));
        end


        function [x, w] = gauss_log(N)
            %
            % Compute the quadrature points and weights for an (N+1)-point Gaussian quadrature rule
            % on (0, 1) with the weight function log(1/x).
            %
            % There is no explicit formula known for the coefficients in the three term recurrence
            % relation for the corresponding orthogonal polynomials. These are obtained from the
            % modified Chebychev algorithm using Legendre polynomials shifted to (0, 1) as basis.
            % The moments for these polynomials with the weight function log(1/x) are known
            % explicitely (Blue, Math. Comp. 33, 1976, pp. 739-741).
            %

            % Coefficients for the recurrence relation for the shifted Legendre polynomials with
            % leading coefficent 1.
            n = 0:2*N+1;
            a_n = 0.5 * ones(1, 2*N+2);
            b_n = 0.25 * n.^2 ./ (2*n-1) ./ (2*n+1);

            % Moments of log(1/x) on (0, 1) for the shifted Legendre polynomials.
            nu_n = ones(1, 2*N+2);
            nu_n(2) = -0.25;
            for j=3:2*N+2
                nu_n(j) = -0.5 * (j-2) * (j-1) / j / (2*j - 3) * nu_n(j-1);
            end

            % Compute the rule
            [alpha_n, beta_n] = Quadrature.mod_cheb_alg(a_n, b_n, nu_n);
            [x, w] = Quadrature.gauss_points_weights(alpha_n, beta_n, nu_n(1));
        end

    end
end