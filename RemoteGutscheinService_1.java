import java.rmi.Remote;
import java.rmi.RemoteException;
public interface RemoteGutscheinService extends Remote {
  public RemoteGutschein liefereGutschein() throws RemoteException;
}
