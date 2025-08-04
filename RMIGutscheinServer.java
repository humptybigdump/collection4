import java.rmi.Naming;
import java.rmi.registry.LocateRegistry;
public class RMIGutscheinServer {
  public static void main(String[] args) {
    try {
      LocateRegistry.createRegistry(1099);
      
      GutscheinLieferant g = new GutscheinLieferant();
      
      Naming.rebind("rmi://localhost:1099/GutscheinLieferant", g);
      // Statusmeldung ausgeben
      System.out.println("Server ist aktiv.");
    } catch (Exception e) {
      e.printStackTrace();
    }
  }
}
