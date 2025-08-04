
public class Piece{
	
	private int size;
	private Piece below;
	private String color;

	public Piece(int size, String color) {
		this.size = size;
		this.color = color;
	}
	
	public int get_size() {
		return this.size;
	}
	
	public Piece get_below() {
		return below;
	}
	
	public void set_below(Piece below) {
		this.below = below;
	}

	public String get_color(){
		return color;
	}
	
	
}
