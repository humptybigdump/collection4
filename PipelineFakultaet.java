import java.util.*;
import java.util.function.*;
import java.util.stream.*;
public class PipelineFakultaet {
  public static void main(String[] args) {
    Scanner in = new Scanner(System.in);
    // n einlesen
    System.out.print("n = ");
    int n = in.nextInt();
    
    // IntStream mit Zahlen von 1 bis n 
    long f = LongStream.rangeClosed(1,n)         // anlegen und  
                       .reduce(1, (x,y) -> x*y); // auf Produkt
                                                 // reduzieren                

    // Fakultaet ausgeben
    System.out.println(n + "! = " + f);          
  }
}
