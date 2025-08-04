import java.rmi.Remote;
import java.rmi.RemoteException;
public interface RemoteGutschein extends Remote {
  public long getKdNr () throws RemoteException;
  public String getString() throws RemoteException;
}
