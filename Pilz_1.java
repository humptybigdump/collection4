import greenfoot.Actor;
import greenfoot.World;
import java.util.List;

/**
 * Write a description of class Pilz here.
 * 
 * @author (Ruben Dupont) 
 * @version (1.0)
 */
public class Pilz  extends Actor{
    
    public Pilz(){
    }
    
    /**
     * wird aufgerufen, wenn ein neuer Pilz in die Wiese plaziert wird
     */
    protected void addedToWorld(World world){
        //Wenn auf der Kachel schon ein Baum steht wird der Pilz entfernt,
        //ist dort ein Blatt steht der Pilz darueber
        if(getWorld().getObjectsAt(getX(), getY(), Baum.class).size()>0){
            getWorld().removeObject(this);
            return;
        }
        
           
    }
    
    public void setLocation(int x, int y){
        List baum = getWorld().getObjectsAt(x,y,Baum.class);
        List pilz = getWorld().getObjectsAt(x,y,Pilz.class);
        if (baum.isEmpty() && pilz.isEmpty()){
            super.setLocation(x,y);
        }
    }
}
