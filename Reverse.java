import java.net.*;
import java.io.*;

public class Reverse {
  public static void main(String[] args) throws Exception {
    if (args.length != 1) {
      System.err.println("Aufruf: java Reverse <String>");
      System.exit(1);
    }
    
    String stringToReverse = args[0];
    
    URL url = new URL("http://127.0.0.1:4001/cgi-bin/reverse.pl");
    URLConnection connection = url.openConnection();
    connection.setDoOutput(true);
    
    PrintWriter out = new PrintWriter(connection.getOutputStream());
    out.println("string=" + stringToReverse);
    out.close();
    
    BufferedReader in = new BufferedReader(new InputStreamReader(connection.getInputStream()));
    String inputLine;
    
    while ((inputLine = in.readLine()) != null)
      System.out.println(inputLine);
    in.close();    
  }
}
