x = linspace(0,500,100000);
y = linspace(308,399,100000);
z = 0;
tic;
for i=1:100000
    z = z + x(i)*y(i);
end
toc;
display(z);
tic;
z = x*y';
toc;
display(z);