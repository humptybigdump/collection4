#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <math.h>
#include <string.h>

#ifndef M_PI
#    define M_PI 3.14159265358979323846
#endif

double f1(double x) {
//#  return /* Here f_1(x) */;
}

double df1(double x) {
} 

double f2(double x) {
} 

double df2(double x) { 
}
 
 
double Bisection(double (*f)(double), double xa, double xb) {
  double m;

  //Output header
  printf("  n:  l                 r                 f(l)          f(r)\n"); 
  return m; //Return of the found root
}

double Secants(double (*f)(double), double x0, double x1) {
    
}

double Newton(double (*f)(double), double (*dfdx)(double), double x0) {
}

int main() {
  double result;

  printf("\n\nbisection\n–––––––––\n");
  result = Bisection(f1, -3.0, -0.5);
  printf("Root bisection: %.14lf\n", result);

  printf("\n\nsecants\n––––––––\n");
  result = Secants(f1, -3.0, -0.5);
  printf("Root secants: %.14lf\n", result);

  printf("\n\nNewton\n––––––\n");
  result = Newton(f1, df1, -0.5);
  printf("Root: %.14lf\n", result);

  return 0;
}
