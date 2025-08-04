import java.rmi.*;
public class RMIGutscheinClient {
  public static void main(String[] args) {
    try {
      Object nlu = Naming.lookup("rmi://localhost:1099/GutscheinLieferant");
      RemoteGutscheinService rgs = (RemoteGutscheinService) nlu;

      
      RemoteGutschein g = rgs.liefereGutschein();

      System.out.println(g.getString());
      System.out.println(g.getKdNr());
      
    } catch (Exception e) {
      e.printStackTrace();
    }
  }
}
