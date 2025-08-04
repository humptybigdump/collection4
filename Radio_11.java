package brickcontroller;

public class Radio {
	private int frequency = 1;

	public int getFrequency() {
		return frequency;
	}

	public void setFrequency(int f) {
		if (f > 0 && f < 11)
			frequency = f;
	}
}
