classdef Quaternion
    properties
        Re
        i
        j
        k
    end
    methods
        function obj = Quaternion(Re, i ,j, k)
            obj.Re = Re;
            obj.i = i;
            obj.j = j;
            obj.k = k;           
        end
        function r = plus(obj1,obj2)
            Re1 = obj1.Re + obj2.Re;
            i1 = obj1.i + obj2.i;
            j1 = obj1.j + obj2.j;
            k1 = obj1.k + obj2.k;
            r = Quaternion(Re1, i1, j1, k1);
        end
        function r = mtimes(obj1,obj2)
            Re1 = obj1.Re * obj2.Re - obj1.i * obj2.i - obj1.j * obj2.j - obj1.k * obj2.k;
            i1 = obj1.Re * obj2.i + obj1.i * obj2.Re - obj1.k * obj2.j + obj1.j * obj2.k;
            j1 = obj1.Re * obj2.j + obj1.j * obj2.Re - obj1.i * obj2.k + obj1.k * obj2.i;
            k1 = obj1.Re * obj2.k + obj1.k * obj2.Re - obj1.j * obj2.i + obj1.i * obj2.j ;
            r = Quaternion(Re1, i1, j1, k1);
        end
        
        function r = mrdivide(obj1,obj2)
            betrag2= obj2.Re^2 + obj2.i^2 + obj2.j^2 + obj2.k^2;
            r = mtimes(obj1, Quaternion(obj2.Re /betrag2, - obj2.i/betrag2, - obj2.j/betrag2, - obj2.k/betrag2));            
        end
        
    end
end