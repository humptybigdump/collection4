import java.rmi.*;
import java.util.Date;

public interface RemoteTimeService extends Remote {

  // Festlegen der Remote-Methoden
  public Date getCurrentTime() throws RemoteException;

}
