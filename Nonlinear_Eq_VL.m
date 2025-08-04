clc
clear
close all

%% Equation system
F = @(x) [(x(1)-0.5).^2+x(2)^2-1; % Circle
           x(1)-x(2)];            % Line


s = linspace(0,2*pi,50);
t = -2:0.1:2;

plot(cos(s)+0.5,sin(s));
hold on
grid on
plot(t,t);
axis equal
axis([-3 3 -3 3]);


tol = 1e-3;
x0  = [0.5;-0.3];

%% Fixed point iteration
tic
x = x0;
alpha = 0.3;
i1=0;
while norm(F(x)) >tol
    plot(x(1),x(2),'o','color','black')
    x = x +alpha*F(x);
    
    i1=i1+1;
end
t1=toc;
disp("Result: ["+num2str(x(1))+";"+num2str(x(2))+ "]. Residuum: "+num2str(norm(F(x)))+". Fixed point iterations: "+num2str(i1) + ". Duration: "+num2str(t1)+"s.");

%% Newton Method
tic
x = x0;
i1=0;
while norm(F(x)) > tol
    plot(x(1),x(2),'x','color','red')
    J = Jac(x,F);
    x = x-J\F(x);
    i1 = i1+1;
end
t1=toc;
disp("Result: ["+num2str(x(1))+";"+num2str(x(2))+ "]. Residuum: "+num2str(norm(F(x)))+". Newton iterations: "+num2str(i1) + ". Duration: "+num2str(t1)+"s.");

%% Simplified Newton Method
tic
x = x0;
i1=0;
i2=0;
J = Jac(x,F);
while norm(F(x)) > tol
    plot(x(1),x(2),'*','color','blue')
    if i2>=2
     J = Jac(x,F);
     i2 = 0;
    end
    x = x-J\F(x);
    i1 = i1+1;
    i2 = i2+1;
end
t1=toc;
disp("Result: ["+num2str(x(1))+";"+num2str(x(2))+ "]. Residuum: "+num2str(norm(F(x)))+". Simplified Newton iterations: "+num2str(i1) + ". Duration: "+num2str(t1)+"s.");


function J = Jac(x,F)
 m = numel(F(x));
 n = numel(x);
 J = zeros(m,n);
 h = n*eps;
 for i1=1:n
     x1 = x;
     x1(i1)=x(i1)+h*1i;
     J(:,i1) = imag(F(x1))/h;
 end
end